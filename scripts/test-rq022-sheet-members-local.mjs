import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createRequire } from "node:module";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { individualidadesRulesetSourceHash } from "../packages/domain/src/systems/individualidades/index.ts";
import { createSheetResultSchema } from "../packages/contracts/src/core/index.ts";
import { fixtureApi, fixtureCli, fixtureCredentials, fixtureProject, fixtureSql, prepareFixture, root } from "./rq005-local-fixture.mjs";
import { testSheetMembers } from "./sheet-members-integration.mjs";

const require = createRequire(join(root, "apps/web/package.json"));
const { createClient } = require("@supabase/supabase-js");
const sql = value => `'${String(value).replaceAll("'", "''")}'`;
let vite;
let fixtureStarted = false;
const clients = [];

function client(url, key) {
  const instance = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } });
  clients.push(instance);
  return instance;
}

async function waitFor(check, label) {
  for (let attempt = 0; attempt < 300; attempt++) {
    if (await check()) return;
    await delay(100);
  }
  throw new Error(`Timed out: ${label}`);
}

async function runBrowser(env) {
  vite = spawn(process.execPath, [join(root, "apps/web/node_modules/vite/bin/vite.js"), join(root, "apps/web"), "--host", "127.0.0.1", "--port", "4175", "--strictPort"], { cwd: root, env, windowsHide: true, stdio: ["ignore", "pipe", "pipe"] });
  let log = "";
  for (const stream of [vite.stdout, vite.stderr]) stream.on("data", chunk => { log = (log + chunk.toString()).slice(-2000); });
  await waitFor(async () => {
    if (vite.exitCode !== null) throw new Error(`Vite failed: ${log}`);
    try { return (await fetch("http://127.0.0.1:4175")).ok; } catch { return false; }
  }, "Vite test server");
  const cli = join(root, "node_modules/@playwright/test/cli.js");
  const child = spawn(process.execPath, [cli, "test", "--config", "playwright.rq005.config.ts", "tests/e2e/sheet-sharing.spec.ts"], { cwd: root, env, windowsHide: true, stdio: "inherit" });
  await new Promise((resolve, reject) => { child.once("error", reject); child.once("exit", code => code === 0 ? resolve() : reject(new Error(`RQ-022 browser test exited (${code})`))); });
}

async function findInviteToken(email) {
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    try {
      const response = await fetch("http://127.0.0.1:55324/api/v1/messages");
      if (response.ok) {
        const list = await response.json();
        const message = (list.messages ?? []).find(item => {
          const recipients = Array.isArray(item.To) ? item.To : [item.To];
          return recipients.some(recipient => recipient?.Address?.toLowerCase() === email.toLowerCase());
        });
        if (message?.ID) {
          const detailResponse = await fetch(`http://127.0.0.1:55324/api/v1/message/${encodeURIComponent(message.ID)}`);
          if (detailResponse.ok) {
            const detail = await detailResponse.json();
            const body = `${detail.Text ?? ""}\n${detail.HTML ?? ""}`.replaceAll("&amp;", "&");
            for (const match of body.matchAll(/https?:\/\/[^\s<>"']+/g)) {
              try {
                const link = new URL(match[0]);
                const token = link.searchParams.get("token");
                if (link.hostname === "127.0.0.1" && link.port === "55321" && link.pathname === "/auth/v1/verify"
                  && link.searchParams.get("type") === "invite" && token) return token;
              } catch { /* Ignore non-URL text. */ }
            }
          }
        }
      }
    } catch { /* Wait briefly for the local SMTP capture. */ }
    await delay(250);
  }
  throw new Error("Fixture invitation email was not available for confirmation.");
}

try {
  prepareFixture();
  fixtureCli(["start", "--exclude", "realtime,storage-api,imgproxy,postgres-meta,edge-runtime,logflare,vector,supavisor"]);
  fixtureStarted = true;
  fixtureCli(["db", "reset", "--local"]);
  const keys = fixtureCredentials();
  const admin = client(fixtureApi, keys.serviceKey);
  const suffix = crypto.randomUUID().slice(0, 8);

  async function account(tag) {
    const email = `rq022-${tag}-${suffix}@example.test`;
    const password = `Synthetic-${crypto.randomUUID()}-Aa9!`;
    fixtureSql(`select app_private.operator_authorize_email(${sql(email)},true,'RQ022 local fixture','individualidades-site',${sql(`AUTHORIZE ${email}`)});`);
    const created = await admin.auth.admin.createUser({ email, password, email_confirm: true });
    assert.ifError(created.error);
    assert.ok(created.data.user);
    const signedIn = client(fixtureApi, keys.anonKey);
    const login = await signedIn.auth.signInWithPassword({ email, password });
    assert.ifError(login.error);
    return { id: created.data.user.id, email, password, client: signedIn };
  }

  const owner = await account("owner");
  const systemAdmin = await account("system-admin");
  fixtureSql(`select app_private.operator_set_system_admin(${sql(systemAdmin.id)},true,'RQ022 local fixture','individualidades-site',${sql(`GRANT SYSTEM ADMIN TO ${systemAdmin.id}`)});`);
  const memberEmail = `rq022-invitee-${suffix}@example.test`;
  const memberPassword = `Synthetic-${crypto.randomUUID()}-Aa9!`;
  fixtureSql(`select app_private.operator_authorize_email(${sql(memberEmail)},true,'RQ022 local fixture','individualidades-site',${sql(`AUTHORIZE ${memberEmail}`)});`);
  const invitation = await admin.auth.admin.inviteUserByEmail(memberEmail, { redirectTo: "http://127.0.0.1:5173/auth/callback" });
  assert.ifError(invitation.error);
  assert.ok(invitation.data.user);
  const inviteeClient = client(fixtureApi, keys.anonKey);
  const confirmation = await inviteeClient.auth.verifyOtp({ token_hash: await findInviteToken(memberEmail), type: "invite" });
  assert.ifError(confirmation.error);
  assert.ok(confirmation.data.session);
  assert.ok(confirmation.data.user?.email_confirmed_at);
  const access = await inviteeClient.rpc("current_user_access");
  assert.ifError(access.error);
  assert.equal(access.data, true);
  const setPassword = await inviteeClient.auth.updateUser({ password: memberPassword });
  assert.ifError(setPassword.error);
  const memberClient = client(fixtureApi, keys.anonKey);
  const memberLogin = await memberClient.auth.signInWithPassword({ email: memberEmail, password: memberPassword });
  assert.ifError(memberLogin.error);
  const member = { id: invitation.data.user.id, email: memberEmail, password: memberPassword, client: memberClient };
  const parallelMember = await account("parallel");
  const templateId = crypto.randomUUID();
  const versionId = crypto.randomUUID();
  fixtureSql(`insert into sheet_private.rpg_systems values('individualidades','Individualidades') on conflict(id) do nothing;
    insert into sheet_private.templates(id,system_id,author_user_id,name) values(${sql(templateId)},'individualidades',${sql(owner.id)},'Ficha local');
    insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,definition_key,format_version,source_hash,published_at)
    values(${sql(versionId)},${sql(templateId)},'individualidades',${sql(owner.id)},'1','blank-character-v1',1,${sql(individualidadesRulesetSourceHash)},now());
    insert into sheet_private.template_grants values(${sql(templateId)},${sql(owner.id)});`);
  const created = await owner.client.rpc("create_sheet_from_template", { command_id: crypto.randomUUID(), template_version_id: versionId, name: "Fixture HTTP" });
  assert.ifError(created.error);
  const sheet = createSheetResultSchema.parse(created.data);

  await testSheetMembers({ owner, member, parallelMember, sheetId: sheet.sheetId, systemAdmin });
  const env = {
    ...process.env,
    RQ005_E2E: "1",
    VITE_SUPABASE_URL: fixtureApi,
    VITE_SUPABASE_PUBLISHABLE_KEY: keys.anonKey,
    RQ005_TEST_EMAIL: owner.email,
    RQ005_TEST_PASSWORD: owner.password,
    RQ005_OTHER_EMAIL: member.email,
    RQ005_OTHER_PASSWORD: member.password,
    RQ005_PRIVATE_SHEET_ID: sheet.sheetId,
    RQ022_ADMIN_EMAIL: systemAdmin.email,
    RQ022_ADMIN_PASSWORD: systemAdmin.password,
  };
  await runBrowser(env);
  console.log(JSON.stringify({ result: "PASS", scope: "RQ-003/RQ-022", checks: ["admin-invitation-confirmed-by-invitee", "confirmed-invitee-receives-allowlisted-session", "owner-add-editor-change-viewer-remove", "editor-denied-membership-management", "viewer-denied-membership-management", "editor-viewer-have-no-share-control", "removed-member-loses-sheet-access", "revoked-allowlist-denies-old-session-and-owner-readd", "owner-membership-protected", "concurrent-membership-upserts-and-removals"], target: "isolated-local-fixture" }));
} catch (error) {
  console.error(`RQ-022 local membership integration failed: ${error instanceof Error ? error.message : "unknown error"}`);
  process.exitCode = 1;
} finally {
  if (vite && vite.exitCode === null) {
    vite.kill("SIGTERM");
    await delay(300);
    if (vite.exitCode === null && process.platform === "win32") {
      const kill = spawn("taskkill", ["/PID", String(vite.pid), "/T", "/F"], { windowsHide: true, stdio: "ignore" });
      await new Promise(resolve => kill.once("exit", resolve));
    }
  }
  for (const item of clients) item.auth.stopAutoRefresh();
  if (fixtureStarted) {
    try { fixtureCli(["stop", "--no-backup"]); console.log("Isolated RQ-022 fixture removed; local user data preserved."); }
    catch { console.error(`Fixture cleanup failed; inspect project ${fixtureProject}.`); process.exitCode = 1; }
  }
}
