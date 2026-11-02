import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { createRequire } from "node:module";
import { join } from "node:path";
import { assertLocalSupabaseTarget, configuredLocalApiUrl } from "./supabase-local.mjs";
import { createAdminListAccessHandler } from "../supabase/functions/admin-list-access/handler.mjs";

const root = process.cwd();
const cliPath = join(root, "node_modules", "supabase", "dist", "supabase.js");
const requireFromWeb = createRequire(join(root, "apps", "web", "package.json"));
const { createClient } = requireFromWeb("@supabase/supabase-js");
const requireFromRoot = createRequire(join(root, "package.json"));
const { chromium } = requireFromRoot("@playwright/test");
const apiUrl = configuredLocalApiUrl();
const reason = "RQ023 local synthetic verification";
const project = "individualidades-site";
const suffix = `${Date.now()}-${crypto.randomUUID().slice(0, 8)}`;
const emails = {
  admin: `rq023-admin-${suffix}@example.test`,
  target: `rq023-target-${suffix}@example.test`,
  invitee: `rq023-invitee-${suffix}@example.test`,
  disabledAdmin: `rq023-disabled-admin-${suffix}@example.test`,
  revokedAdmin: `rq023-revoked-admin-${suffix}@example.test`,
  unlisted: `rq023-unlisted-${suffix}@example.test`,
};
let credentials;
let serviceClient;
let adminClient;
let targetClient;
const authClients = [];
let browser;
let revokedLoginPath;
let createdUserIds = [];
let failures = [];

async function verifyAuthAdminFailureIsClosed() {
  const authorizedRows = [{ email: "allowed@example.test", authorization_active: true, has_active_account: true, has_disabled_account: false, authorized_at: "2026-11-02T00:00:00Z" }];
  const caller = {
    auth: { getUser: async () => ({ data: { user: { id: "synthetic-admin" } }, error: null }) },
    rpc: async name => name === "current_user_is_system_admin"
      ? { data: true, error: null }
      : { data: authorizedRows, error: null },
  };
  const admin = { auth: { admin: { listUsers: async () => { throw new Error("Synthetic Auth Admin API failure"); } } } };
  const handler = createAdminListAccessHandler({
    siteUrl: "http://127.0.0.1:5173",
    getEnv: name => ({ SUPABASE_URL: "http://127.0.0.1:55341", SUPABASE_ANON_KEY: "anon", SUPABASE_SERVICE_ROLE_KEY: "service" })[name],
    createClient: (_url, key) => key === "service" ? admin : caller,
  });
  const response = await handler(new Request("http://local/functions/v1/admin-list-access", {
    method: "POST",
    headers: { authorization: "Bearer synthetic-jwt", origin: "http://127.0.0.1:5173", "content-type": "application/json" },
    body: "{}",
  }));
  assert.equal(response.status, 500, "Auth Admin API failure fails closed with a server error");
  assert.equal(response.headers.get("cache-control"), "no-store", "failure response is not cached");
  const body = await response.json();
  assert.deepEqual(body, { error: "Não foi possível carregar os acessos." }, "Auth Admin details are not exposed to the client");
}

function runCli(args) {
  const result = spawnSync(process.execPath, [cliPath, ...args], { cwd: root, encoding: "utf8", windowsHide: true });
  if (result.error || result.status !== 0) throw new Error("LOCAL Supabase CLI operation failed.");
  return result.stdout;
}

function sql(value) {
  return `'${String(value).replaceAll("'", "''")}'`;
}

function query(statement) {
  return runCli(["db", "query", "--local", "--output-format", "json", statement]);
}

function rows(statement) {
  const output = query(statement);
  const start = output.indexOf("{");
  if (start < 0) throw new Error("LOCAL SQL result was not JSON.");
  return JSON.parse(output.slice(start)).rows;
}

function localCredentials() {
  const output = runCli(["status", "--output", "env"]);
  const values = Object.fromEntries([...output.matchAll(/^([A-Z_]+)="?([^"\r\n]*)"?$/gm)].map(match => [match[1], match[2]]));
  if (values.API_URL !== apiUrl || !values.ANON_KEY || !values.SERVICE_ROLE_KEY) throw new Error("LOCAL credentials unavailable or outside loopback.");
  return { anonKey: values.ANON_KEY, serviceKey: values.SERVICE_ROLE_KEY };
}

async function authorize(email) {
  query(`select app_private.operator_authorize_email(${sql(email)}, true, ${sql(reason)}, ${sql(project)}, ${sql(`AUTHORIZE ${email}`)})`);
}

async function createAdmin(email) {
  await authorize(email);
  const user = await createConfirmedUser(email);
  query(`select app_private.operator_set_system_admin(${sql(user.id)}::uuid, true, ${sql(reason)}, ${sql(project)}, ${sql(`GRANT SYSTEM ADMIN TO ${user.id}`)})`);
  return user;
}

async function createConfirmedUser(email) {
  const password = `RQ023-local-${crypto.randomUUID()}-Aa9!`;
  const { data, error } = await serviceClient.auth.admin.createUser({ email, password, email_confirm: true });
  if (error || !data.user) throw new Error("Could not create synthetic LOCAL user.");
  createdUserIds.push(data.user.id);
  return { id: data.user.id, password };
}

async function signIn(email, password) {
  const client = createClient(apiUrl, credentials.anonKey, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } });
  const { data, error } = await client.auth.signInWithPassword({ email, password });
  if (error || !data.session) throw new Error("Synthetic LOCAL sign-in failed.");
  authClients.push(client);
  return client;
}

async function cleanup() {
  if (!serviceClient) return;
  for (const userId of createdUserIds) {
    const { error } = await serviceClient.auth.admin.deleteUser(userId);
    if (error) failures.push("Synthetic Auth user cleanup failed.");
  }
  for (let page = 1; page <= 100; page += 1) {
    const { data, error } = await serviceClient.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) {
      failures.push("Synthetic invite Auth user lookup failed.");
      break;
    }
    const invitee = data.users.find(user => user.email?.trim().toLowerCase() === emails.invitee);
    if (invitee) {
      const { error: deleteError } = await serviceClient.auth.admin.deleteUser(invitee.id);
      if (deleteError) failures.push("Synthetic invite Auth user cleanup failed.");
      break;
    }
    if (data.users.length < 1000) break;
    if (page === 100) failures.push("Synthetic invite Auth user lookup exceeded the supported page limit.");
  }
  try {
    const targets = `array[${Object.values(emails).map(sql).join(",")}]::text[]`;
    query(`delete from app_private.access_audit_events where reason=${sql(reason)} or target_ref in (select id from app_private.authorized_emails where normalized_email=any(${targets}))`);
    query(`delete from app_private.authorized_emails where normalized_email=any(${targets})`);
    const remaining = rows(`select
      (select count(*)::integer from auth.users where lower(email)=any(${targets})) as auth_users,
      (select count(*)::integer from app_private.authorized_emails where normalized_email=any(${targets})) as allowlist_rows,
      (select count(*)::integer from app_private.access_audit_events where reason=${sql(reason)}) as audit_events`);
    assert.deepEqual(remaining[0], { auth_users: 0, allowlist_rows: 0, audit_events: 0 }, "synthetic LOCAL fixture was fully cleaned");
  } catch {
    failures.push("Synthetic allowlist/audit cleanup failed.");
  }
  for (const client of authClients) await client.auth.signOut({ scope: "local" });
}

try {
  await verifyAuthAdminFailureIsClosed();
  assertLocalSupabaseTarget();
  credentials = localCredentials();
  serviceClient = createClient(apiUrl, credentials.serviceKey, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } });

  const edgeProbe = await fetch(`${apiUrl}/functions/v1/admin-list-access`, { method: "POST", headers: { apikey: credentials.anonKey, "content-type": "application/json" }, body: "{}" });
  assert.equal(edgeProbe.status, 401, "admin-list-access is served and rejects missing authentication");

  await authorize(emails.admin);
  const admin = await createConfirmedUser(emails.admin);
  query(`select app_private.operator_set_system_admin(${sql(admin.id)}::uuid, true, ${sql(reason)}, ${sql(project)}, ${sql(`GRANT SYSTEM ADMIN TO ${admin.id}`)})`);
  adminClient = await signIn(emails.admin, admin.password);

  const disabledAdmin = await createAdmin(emails.disabledAdmin);
  const disabledAdminClient = await signIn(emails.disabledAdmin, disabledAdmin.password);
  const revokedAdmin = await createAdmin(emails.revokedAdmin);
  const revokedAdminClient = await signIn(emails.revokedAdmin, revokedAdmin.password);

  await authorize(emails.target);
  const target = await createConfirmedUser(emails.target);
  targetClient = await signIn(emails.target, target.password);

  await authorize(emails.unlisted);
  await createConfirmedUser(emails.unlisted);
  query(`delete from app_private.authorized_emails where normalized_email=${sql(emails.unlisted)}`);

  const { data: before, error: beforeError } = await adminClient.functions.invoke("admin-list-access", { body: {} });
  assert.equal(beforeError, null, "System Admin can load the authorized people directory");
  assert.ok(before.entries.some(entry => entry.email === emails.target && entry.accessStatus === "ACTIVE" && entry.invitationStatus === "CONFIRMED"), "directory lists the active synthetic account");
  assert.ok(!before.entries.some(entry => entry.email === emails.unlisted), "directory excludes an Auth identity outside the allowlist");
  assert.ok(before.entries.some(entry => entry.email === emails.disabledAdmin && entry.accessStatus === "ACTIVE"), "directory includes authorized active admins");

  const { data: initialTargetAccess, error: initialTargetAccessError } = await targetClient.rpc("current_user_access");
  assert.equal(initialTargetAccessError, null);
  assert.equal(initialTargetAccess, true, "target is active before revocation");
  const { error: nonAdminListError } = await targetClient.functions.invoke("admin-list-access", { body: {} });
  assert.ok(nonAdminListError, "non-admin cannot load the authorized people directory");
  const { error: nonAdminRevokeError } = await targetClient.rpc("admin_set_email_authorization", { email: emails.target, allowed: false, reason });
  assert.ok(nonAdminRevokeError, "non-admin cannot revoke an authorization through the RPC");
  const { data: accessAfterDeniedAttempt } = await targetClient.rpc("current_user_access");
  assert.equal(accessAfterDeniedAttempt, true, "denied non-admin mutation leaves access unchanged");

  browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  await page.goto("http://127.0.0.1:5173/login");
  await page.getByLabel("Email").fill(emails.admin);
  await page.getByLabel("Senha").fill(admin.password);
  await page.getByRole("button", { name: "Entrar" }).click();
  await page.waitForURL(url => url.pathname === "/", { timeout: 15_000 });
  await page.goto("http://127.0.0.1:5173/admin/users/invitations");
  await page.getByRole("heading", { name: "Pessoas autorizadas" }).waitFor({ timeout: 15_000 });
  const ownRow = page.getByRole("row").filter({ hasText: emails.admin });
  await ownRow.getByText("Sua conta", { exact: true }).waitFor();
  assert.equal(await ownRow.getByRole("button", { name: "Remover acesso" }).count(), 0, "admin cannot accidentally revoke their own access through the UI");
  await page.getByLabel("Email da pessoa").fill(emails.invitee);
  await page.getByLabel("Motivo do convite").fill(reason);
  await page.getByRole("button", { name: "Enviar convite" }).click();
  await page.getByText("Acesso autorizado. O convite foi capturado no Mailpit local", { exact: false }).waitFor({ timeout: 15_000 });
  const inviteeRow = page.getByRole("row").filter({ hasText: emails.invitee });
  await inviteeRow.waitFor({ timeout: 15_000 });
  await inviteeRow.getByText("Convite enviado", { exact: true }).waitFor({ timeout: 15_000 });
  const targetRow = page.getByRole("row").filter({ hasText: emails.target });
  await targetRow.getByRole("button", { name: "Remover acesso" }).click();
  const dialog = page.getByRole("dialog", { name: "Remover acesso à plataforma?" });
  await dialog.waitFor({ state: "visible" });
  await dialog.getByLabel("Motivo").fill(reason);
  await dialog.getByRole("button", { name: "Remover acesso" }).click();
  await page.getByText(`Acesso removido de ${emails.target}.`, { exact: false }).waitFor({ timeout: 10_000 });
  await targetRow.getByText("Revogado", { exact: true }).waitFor({ timeout: 10_000 });

  const targetPage = await browser.newPage();
  await targetPage.goto("http://127.0.0.1:5173/login");
  await targetPage.getByLabel("Email").fill(emails.target);
  await targetPage.getByLabel("Senha").fill(target.password);
  await targetPage.getByRole("button", { name: "Entrar" }).click();
  await targetPage.waitForFunction(() => ["/auth/access-denied", "/auth/login-failed"].includes(window.location.pathname), { timeout: 15_000 });
  revokedLoginPath = await targetPage.evaluate(() => window.location.pathname);
  assert.ok(["/auth/access-denied", "/auth/login-failed"].includes(revokedLoginPath), "revoked user remains outside the platform after a new login attempt");

  const { data: targetAccess, error: targetAccessError } = await targetClient.rpc("current_user_access");
  assert.equal(targetAccessError, null, "existing target session can recheck platform access");
  assert.equal(targetAccess, false, "revoked authorization blocks platform access for an existing session");

  const { data: after, error: afterError } = await adminClient.functions.invoke("admin-list-access", { body: {} });
  assert.equal(afterError, null, "System Admin can refresh directory after revocation");
  assert.ok(after.entries.some(entry => entry.email === emails.target && entry.accessStatus === "REVOKED"), "directory retains and labels the revoked target");

  const audit = rows(`select e.operation,e.actor_ref,e.reason from app_private.access_audit_events e join app_private.authorized_emails a on a.id=e.target_ref where a.normalized_email=${sql(emails.target)} and e.reason=${sql(reason)} and e.operation='allowlist_revoked'`);
  assert.equal(audit.length, 1, "revocation has exactly one atomic audit record");
  assert.equal(audit[0].actor_ref, admin.id, "audit identifies the authenticated System Admin actor");

  const { error: disableAdminError } = await adminClient.rpc("admin_set_account_state", { target_user_id: disabledAdmin.id, state: "DISABLED", reason });
  assert.equal(disableAdminError, null, "active System Admin can disable another admin account");
  const { error: disabledAdminListError } = await disabledAdminClient.functions.invoke("admin-list-access", { body: {} });
  assert.ok(disabledAdminListError, "disabled System Admin cannot load the directory");
  const { data: disabledAdminAccess } = await disabledAdminClient.rpc("current_user_access");
  assert.equal(disabledAdminAccess, false, "disabled admin session loses platform access");

  const { error: revokeAdminError } = await adminClient.rpc("admin_set_email_authorization", { email: emails.revokedAdmin, allowed: false, reason });
  assert.equal(revokeAdminError, null, "active System Admin can revoke another admin's allowlist");
  const { error: revokedAdminListError } = await revokedAdminClient.functions.invoke("admin-list-access", { body: {} });
  assert.ok(revokedAdminListError, "admin with revoked allowlist cannot load the directory");
  const { data: revokedAdminAccess } = await revokedAdminClient.rpc("current_user_access");
  assert.equal(revokedAdminAccess, false, "revoked admin session loses platform access");

  const { data: finalDirectory, error: finalDirectoryError } = await adminClient.functions.invoke("admin-list-access", { body: {} });
  assert.equal(finalDirectoryError, null, "remaining System Admin can still load the directory");
  const disabledEntry = finalDirectory.entries.find(entry => entry.email === emails.disabledAdmin);
  const revokedAdminEntry = finalDirectory.entries.find(entry => entry.email === emails.revokedAdmin);
  assert.equal(disabledEntry?.accessStatus, "DISABLED", "directory reports disabled account state");
  assert.equal(revokedAdminEntry?.accessStatus, "REVOKED", "directory reports revoked admin authorization");

  console.log(`RQ-023 local verification passed: Edge auth, UI invite and directory refresh, non-admin denial, allowlist filtering, UI revoke, disabled/revoked admin denial, existing-session denial, login denial (${revokedLoginPath}), status reporting, audit actor/reason, and fixture cleanup.`);
} catch (error) {
  failures.push(error instanceof Error ? error.message : "RQ-023 local verification failed.");
} finally {
  await browser?.close().catch(() => undefined);
  await cleanup();
}

if (failures.length) {
  for (const failure of failures) console.error(failure);
  process.exitCode = 1;
}
