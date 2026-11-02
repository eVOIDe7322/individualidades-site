import assert from "node:assert/strict";
import { spawn, spawnSync } from "node:child_process";
import { createRequire } from "node:module";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { assertLocalSupabaseTarget, configuredLocalApiUrl } from "./supabase-local.mjs";

const root = process.cwd();
const cliPath = join(root, "node_modules", "supabase", "dist", "supabase.js");
const requireFromWeb = createRequire(join(root, "apps", "web", "package.json"));
const { createClient } = requireFromWeb("@supabase/supabase-js");
const apiBase = configuredLocalApiUrl();
const functionUrl = `${apiBase}/functions/v1/admin-invite`;
const reason = "RQ003 local integration synthetic";
const project = "individualidades-site";
const suffix = `${Date.now()}-${crypto.randomUUID().slice(0, 8)}`;
const emails = {
  admin: `rq003-admin-${suffix}@example.test`,
  member: `rq003-member-${suffix}@example.test`,
  invited: `rq003-invited-${suffix}@example.test`,
  existing: `rq003-existing-${suffix}@example.test`,
  rejected: `rq003-rejected-${suffix}@example.test`,
  signupHookTimeout: `rq003-hook-signup-${suffix}@example.test`,
  tokenHookTimeout: `rq003-hook-token-${suffix}@example.test`,
};
let edgeProcess;
let edgeLog = "";
let adminClient;
let localKeys;
let cleanupFailed = false;

function runCli(args) {
  const result = spawnSync(process.execPath, [cliPath, ...args], { cwd: root, encoding: "utf8", windowsHide: true });
  if (result.error || result.status !== 0) throw new Error("LOCAL Supabase CLI operation failed.");
  return result.stdout;
}

function sqlString(value) {
  return `'${String(value).replaceAll("'", "''")}'`;
}

function query(sql) {
  return runCli(["db", "query", "--local", "--output-format", "json", sql]);
}

function queryRows(sql) {
  const output = query(sql);
  const start = output.indexOf("{");
  if (start < 0) throw new Error("LOCAL SQL result was not JSON.");
  return JSON.parse(output.slice(start)).rows;
}

function localCredentials() {
  const output = runCli(["status", "--output", "env"]);
  const values = Object.fromEntries([...output.matchAll(/^([A-Z_]+)="?([^"\r\n]*)"?$/gm)].map((match) => [match[1], match[2]]));
  const apiUrl = values.API_URL;
  const anonKey = values.ANON_KEY;
  const serviceKey = values.SERVICE_ROLE_KEY;
  if (apiUrl !== apiBase || !anonKey || !serviceKey) throw new Error("LOCAL credentials are unavailable or point outside loopback.");
  return { apiUrl, anonKey, serviceKey };
}

function launchEdge() {
  if (process.env.RQ003_EDGE_ALREADY_SERVING === "1") return;
  // The local Supabase CLI injects reserved SUPABASE_* values into its Edge Runtime.
  // Supplying them through --env-file makes the CLI skip them and leaves the
  // gateway pointing at an unavailable function upstream.
  edgeProcess = spawn(process.execPath, [cliPath, "functions", "serve", "admin-invite"], {
    cwd: root,
    stdio: ["ignore", "pipe", "pipe"],
    windowsHide: true,
  });
  for (const stream of [edgeProcess.stdout, edgeProcess.stderr]) {
    stream?.on("data", (chunk) => { edgeLog = (edgeLog + chunk.toString()).slice(-5000); });
  }
}

async function waitForEdge(session) {
  const deadline = Date.now() + 30_000;
  while (Date.now() < deadline) {
    if (edgeProcess && edgeProcess.exitCode !== null) throw new Error("LOCAL Edge Runtime stopped during startup.");
    try {
      const response = await fetch(functionUrl, {
        method: "POST",
        headers: { authorization: `Bearer ${session.access_token}`, apikey: localKeys.anonKey, "content-type": "application/json" },
        body: "{}",
      });
      if (response.status === 400) return;
    } catch {
      // Retry while the local function container starts and loads its npm dependency.
    }
    await delay(300);
  }
  throw new Error("LOCAL Edge Runtime did not become ready.");
}

async function authorize(email) {
  query(`select app_private.operator_authorize_email(${sqlString(email)}, true, ${sqlString(reason)}, ${sqlString(project)}, ${sqlString(`AUTHORIZE ${email}`)})`);
}

async function createConfirmedUser(email) {
  const password = `Local-test-${crypto.randomUUID()}-Aa9!`;
  const { data, error } = await adminClient.auth.admin.createUser({ email, password, email_confirm: true });
  if (error || !data.user) throw new Error("Could not create a synthetic LOCAL user.");
  return { id: data.user.id, password };
}

async function signIn(email, password) {
  const client = createClient(localKeys.apiUrl, localKeys.anonKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
  const { data, error } = await client.auth.signInWithPassword({ email, password });
  if (error || !data.session) throw new Error("LOCAL password sign-in or current access hook failed.");
  return { client, session: data.session };
}

async function invite(session, email) {
  return fetch(functionUrl, {
    method: "POST",
    headers: {
      authorization: `Bearer ${session.access_token}`,
      apikey: localKeys.anonKey,
      "content-type": "application/json",
      origin: "http://127.0.0.1:5173",
    },
    body: JSON.stringify({ email, reason }),
  });
}

async function findInviteToken(email) {
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    try {
      const listResponse = await fetch("http://127.0.0.1:55344/api/v1/messages");
      if (listResponse.ok) {
        const list = await listResponse.json();
        const message = (list.messages ?? []).find(item => {
          const recipients = Array.isArray(item.To) ? item.To : [item.To];
          return recipients.some(recipient => recipient?.Address?.toLowerCase() === email.toLowerCase());
        });
        if (message?.ID) {
          const detailResponse = await fetch(`http://127.0.0.1:55344/api/v1/message/${encodeURIComponent(message.ID)}`);
          if (detailResponse.ok) {
            const detail = await detailResponse.json();
            const body = `${detail.Text ?? ""}\n${detail.HTML ?? ""}`.replaceAll("&amp;", "&");
            for (const match of body.matchAll(/https?:\/\/[^\s<>"']+/g)) {
              try {
                const link = new URL(match[0]);
                const token = link.searchParams.get("token");
                if (link.hostname === "127.0.0.1" && link.port === "55341" && link.pathname === "/auth/v1/verify"
                  && link.searchParams.get("type") === "invite" && token) return token;
              } catch { /* Ignore non-URL text in the email. */ }
            }
          }
        }
      }
    } catch { /* Mailpit may need a moment to receive the local message. */ }
    await delay(250);
  }
  throw new Error("LOCAL invitation email was not available for synthetic confirmation.");
}

async function withEmailAdvisoryLock(email, operation) {
  const lockProcess = spawn("docker", [
    "exec", "-i", "supabase_db_individualidades-site",
    "psql", "-U", "postgres", "-d", "postgres", "-X", "-A", "-t", "-v", "ON_ERROR_STOP=1",
  ], { stdio: ["pipe", "pipe", "pipe"], windowsHide: true });
  let output = "";
  let errorOutput = "";
  const appendOutput = (chunk) => { output = (output + chunk.toString()).slice(-2000); };
  lockProcess.stdout.on("data", appendOutput);
  lockProcess.stderr.on("data", (chunk) => { errorOutput = (errorOutput + chunk.toString()).slice(-2000); });
  const acquired = new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error("LOCAL Postgres advisory lock was not acquired.")), 10_000);
    const onOutput = () => {
      if (output.includes("RQ003_LOCKED")) {
        clearTimeout(timer);
        resolve();
      }
    };
    lockProcess.stdout.on("data", onOutput);
    lockProcess.once("error", (error) => {
      clearTimeout(timer);
      reject(error);
    });
    lockProcess.once("exit", (code) => {
      if (code !== 0) {
        clearTimeout(timer);
        reject(new Error(`LOCAL Postgres lock process exited (${code}): ${errorOutput.slice(0, 300)}`));
      }
    });
  });
  lockProcess.stdin.write(`begin;\nselect pg_advisory_xact_lock(hashtextextended(${sqlString(email)}, 913));\nselect 'RQ003_LOCKED';\n`);
  try {
    await acquired;
    await operation();
  } finally {
    if (!lockProcess.killed && lockProcess.exitCode === null) {
      lockProcess.stdin.end("rollback;\n\\q\n");
      await Promise.race([
        new Promise((resolve) => lockProcess.once("exit", resolve)),
        delay(3_000),
      ]);
      if (lockProcess.exitCode === null) lockProcess.kill("SIGKILL");
    }
  }
}

async function userByEmail(email) {
  const { data, error } = await adminClient.auth.admin.listUsers({ page: 1, perPage: 1000 });
  if (error) throw new Error("Could not inspect synthetic LOCAL users.");
  return data.users.filter((user) => user.email?.toLowerCase() === email.toLowerCase());
}

async function cleanup() {
  try {
    if (adminClient) {
      const { data } = await adminClient.auth.admin.listUsers({ page: 1, perPage: 1000 });
      for (const user of data?.users ?? []) {
        if (Object.values(emails).includes(user.email?.toLowerCase())) {
          await adminClient.auth.admin.deleteUser(user.id);
        }
      }
    }
    const emailArray = `array[${Object.values(emails).map(sqlString).join(",")}]::text[]`;
    query(`delete from app_private.access_audit_events where reason=${sqlString(reason)}`);
    query(`delete from app_private.authorized_emails where normalized_email = any(${emailArray})`);
  } catch {
    cleanupFailed = true;
  }
  if (edgeProcess && edgeProcess.exitCode === null) {
    edgeProcess.kill("SIGTERM");
    await Promise.race([new Promise((resolve) => edgeProcess.once("exit", resolve)), delay(5_000)]);
    if (edgeProcess.exitCode === null) edgeProcess.kill("SIGKILL");
  }
}

try {
  assertLocalSupabaseTarget();
  localKeys = localCredentials();
  adminClient = createClient(localKeys.apiUrl, localKeys.serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });

  await authorize(emails.admin);
  const adminUser = await createConfirmedUser(emails.admin);
  query(`select app_private.operator_set_system_admin(${sqlString(adminUser.id)}::uuid, true, ${sqlString(reason)}, ${sqlString(project)}, ${sqlString(`GRANT SYSTEM ADMIN TO ${adminUser.id}`)})`);
  const adminSession = await signIn(emails.admin, adminUser.password);

  const unauthorizedSignup = createClient(localKeys.apiUrl, localKeys.anonKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
  const { data: signupData, error: signupError } = await unauthorizedSignup.auth.signUp({
    email: emails.rejected,
    password: `Rejected-${crypto.randomUUID()}-Aa9!`,
  });
  assert.ok(signupError || !signupData.user, "public signup must not create an account");
  assert.equal((await userByEmail(emails.rejected)).length, 0, "public signup leaves no Auth user");

  launchEdge();
  await waitForEdge(adminSession.session);
  const missingToken = await fetch(functionUrl, { method: "POST", headers: { apikey: localKeys.anonKey } });
  assert.equal(missingToken.status, 401, "missing session is rejected");

  await authorize(emails.member);
  const member = await createConfirmedUser(emails.member);
  const memberSession = await signIn(emails.member, member.password);
  const memberResponse = await invite(memberSession.session, emails.invited);
  const memberResponseBody = await memberResponse.text();
  assert.equal(memberResponse.status, 403, `non-admin cannot invite (response: ${memberResponseBody.slice(0, 200)})`);

  const inviteResponse = await invite(adminSession.session, emails.invited);
  assert.equal(inviteResponse.status, 202, "persisted admin can invite an allowlisted email");
  assert.equal((await userByEmail(emails.invited)).length, 1, "successful invite creates one Auth user");
  const invitedClient = createClient(localKeys.apiUrl, localKeys.anonKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
  const inviteToken = await findInviteToken(emails.invited);
  const confirmation = await invitedClient.auth.verifyOtp({ token_hash: inviteToken, type: "invite" });
  assert.ifError(confirmation.error);
  assert.ok(confirmation.data.session, "the invitee confirms the local invitation and receives a session");
  assert.ok(confirmation.data.user?.email_confirmed_at, "the invitee email is confirmed");
  const invitedAccess = await invitedClient.rpc("current_user_access");
  assert.ifError(invitedAccess.error);
  assert.equal(invitedAccess.data, true, "the confirmed invitee passes current allowlist access");
  const repeatedInvite = await invite(adminSession.session, emails.invited);
  assert.ok([202, 409].includes(repeatedInvite.status), "repeated invite is safely accepted or rejected");
  assert.equal((await userByEmail(emails.invited)).length, 1, "repeated invite never creates a duplicate account");

  await authorize(emails.existing);
  await createConfirmedUser(emails.existing);
  const existingInvite = await invite(adminSession.session, emails.existing);
  assert.equal(existingInvite.status, 409, "confirmed existing account is not invited as a second account");
  assert.equal((await userByEmail(emails.existing)).length, 1, "existing account count remains one");

  const { data: disableResult, error: disableError } = await adminSession.client.rpc("admin_set_account_state", {
    target_user_id: member.id,
    state: "DISABLED",
    reason,
  });
  assert.equal(disableError, null, "current admin can disable an account");
  assert.equal(disableResult, null, "account state mutation has no data payload");
  const staleAccessResult = await memberSession.client.rpc("current_user_access");
  assert.equal(staleAccessResult.error, null, "stale authenticated JWT can still call the public access check");
  assert.equal(staleAccessResult.data, false, "current access check rejects a DISABLED account");
  const refreshResult = await memberSession.client.auth.refreshSession({ refresh_token: memberSession.session.refresh_token });
  assert.ok(refreshResult.error || !refreshResult.data.session, "refresh cannot issue a new session for a DISABLED account");

  query(`select app_private.operator_set_system_admin(${sqlString(adminUser.id)}::uuid, false, ${sqlString(reason)}, ${sqlString(project)}, ${sqlString(`REVOKE SYSTEM ADMIN FROM ${adminUser.id}`)})`);
  const revokedAdminResponse = await invite(adminSession.session, emails.invited);
  assert.equal(revokedAdminResponse.status, 403, "existing JWT cannot perform admin operation after role revocation");

  const auditRows = queryRows(`select count(*)::integer as count from app_private.access_audit_events where operation='invitation_sent' and reason=${sqlString(reason)}`);
  assert.ok(Number(auditRows[0]?.count) >= 1, "confirmed invitation operation is audited");

  await authorize(emails.signupHookTimeout);
  await withEmailAdvisoryLock(emails.signupHookTimeout, async () => {
    const timeoutSignup = await unauthorizedSignup.auth.signUp({
      email: emails.signupHookTimeout,
      password: `Timeout-${crypto.randomUUID()}-Aa9!`,
    });
    assert.ok(timeoutSignup.error || !timeoutSignup.data.session, "before-user-created hook timeout fails closed without a session");
  });
  assert.equal((await userByEmail(emails.signupHookTimeout)).length, 0, "before-user-created hook timeout creates no Auth user");

  await authorize(emails.tokenHookTimeout);
  const tokenHookUser = await createConfirmedUser(emails.tokenHookTimeout);
  await withEmailAdvisoryLock(emails.tokenHookTimeout, async () => {
    const timeoutSignIn = await createClient(localKeys.apiUrl, localKeys.anonKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    }).auth.signInWithPassword({ email: emails.tokenHookTimeout, password: tokenHookUser.password });
    assert.ok(timeoutSignIn.error || !timeoutSignIn.data.session, "custom access-token hook timeout fails closed without a session");
  });
  console.log(JSON.stringify({
    result: "PASS",
    checks: ["public-signup-denied", "before-user-created-hook-timeout-fail-closed", "custom-access-token-hook-timeout-fail-closed", "admin-and-non-admin-boundary", "invitation-email-confirmation-and-access", "invite-idempotency", "existing-account-not-duplicated", "stale-admin-jwt-rejected", "disabled-account-stale-jwt-and-refresh-denied", "invitation-audit"],
    target: "local",
  }));
} catch (error) {
  const sanitizedLog = edgeLog
    .replace(/Bearer\s+\S+/gi, "Bearer [REDACTED]")
    .replace(/eyJ[A-Za-z0-9._-]{20,}/g, "[JWT REDACTED]")
    .replace(/sb_secret_[A-Za-z0-9_-]+/g, "[SECRET REDACTED]")
    .replace(/rq003-[^@\s]+@example\.test/gi, "[SYNTHETIC EMAIL]");
  console.error(`RQ-003 local Auth integration failed: ${error instanceof Error ? error.message : "unknown error"}`);
  if (sanitizedLog.trim()) console.error(`LOCAL Edge Runtime (sanitized):\n${sanitizedLog}`);
  process.exitCode = 1;
} finally {
  await cleanup();
  if (cleanupFailed) {
    console.error("RQ-003 cleanup failed; inspect and remove the synthetic LOCAL fixture before continuing.");
    process.exitCode = 1;
  }
}
