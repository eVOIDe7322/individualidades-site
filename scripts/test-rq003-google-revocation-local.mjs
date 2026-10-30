import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { createServer } from "node:http";
import { join } from "node:path";
import { assertLocalSupabaseTarget, configuredLocalApiUrl } from "./supabase-local.mjs";

const root = process.cwd();
const cliPath = join(root, "node_modules", "supabase", "dist", "supabase.js");
const apiBase = configuredLocalApiUrl();
const tableName = `rq003_google_probe_${crypto.randomUUID().replaceAll("-", "")}`;
const syntheticReason = `RQ-003 local Google revocation probe ${crypto.randomUUID()}`;
let localKeys;
let originalAuthorization;
let normalizedEmail;
let userId;
let tableCreated = false;
let authorizationRevoked = false;

function runCli(args) {
  const result = spawnSync(process.execPath, [cliPath, ...args], { cwd: root, encoding: "utf8", windowsHide: true });
  if (result.error || result.status !== 0) throw new Error("LOCAL Supabase CLI operation failed.");
  return result.stdout;
}

function query(sql, label) {
  const result = spawnSync("docker", [
    "exec", "supabase_db_individualidades-site", "psql", "-U", "postgres", "-d", "postgres",
    "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1", "-c", sql,
  ], { cwd: root, encoding: "utf8", windowsHide: true });
  if (result.error || result.status !== 0) {
    const detail = `${result.error?.message ?? ""} ${result.stderr ?? ""}`
      .replace(/https:\/\/discord\.com\/api\/webhooks\/\S+/gi, "[WEBHOOK REDACTED]")
      .replace(/eyJ[A-Za-z0-9._-]{20,}/g, "[JWT REDACTED]")
      .slice(-500);
    throw new Error(`LOCAL operation failed (${label}). ${detail}`);
  }
  return result.stdout.trim();
}

function localCredentials() {
  const output = runCli(["status", "--output", "env"]);
  const values = Object.fromEntries([...output.matchAll(/^([A-Z_]+)="?([^"\r\n]*)"?$/gm)].map((match) => [match[1], match[2]]));
  if (values.API_URL !== apiBase || !values.ANON_KEY) throw new Error("LOCAL publishable credentials are unavailable or not loopback.");
  return { anonKey: values.ANON_KEY };
}

function sqlLiteral(value) {
  return `'${String(value).replaceAll("'", "''")}'`;
}

function jsonRow(sql, label) {
  const value = query(sql, label);
  return value ? JSON.parse(value) : null;
}

async function request(method, path, accessToken, body) {
  const response = await fetch(`${apiBase}/rest/v1/${path}`, {
    method,
    headers: {
      apikey: localKeys.anonKey,
      authorization: `Bearer ${accessToken}`,
      "content-type": "application/json",
      prefer: "return=representation",
    },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(10_000),
  });
  const text = await response.text();
  let data;
  try { data = text ? JSON.parse(text) : null; } catch { data = null; }
  return { status: response.status, ok: response.ok, data };
}

async function runDataApiProbe(accessToken) {
  const userResponse = await fetch(`${apiBase}/auth/v1/user`, {
    headers: { apikey: localKeys.anonKey, authorization: `Bearer ${accessToken}` },
    signal: AbortSignal.timeout(10_000),
  });
  if (!userResponse.ok) throw new Error("Google session was not accepted by local Auth.");
  const user = await userResponse.json();
  userId = user.id;
  if (!/^[0-9a-f-]{36}$/i.test(userId ?? "") || !user.app_metadata?.providers?.includes("google")) {
    throw new Error("The current session is not a provider-issued Google session.");
  }

  const account = jsonRow(`
    select row_to_json(a)::text from (
      select aa.normalized_email, e.is_active, aa.account_state, aa.can_access_app
      from auth.users u
      join app_private.account_access aa on aa.user_id=u.id
      join app_private.authorized_emails e on e.normalized_email=aa.normalized_email
      where u.id=${sqlLiteral(userId)}::uuid
    ) a
  `, "inspect local Google account");
  if (!account?.is_active || account.account_state !== "ACTIVE" || !account.can_access_app) {
    throw new Error("The Google test account is not currently authorized and active in LOCAL.");
  }
  normalizedEmail = account.normalized_email;
  originalAuthorization = true;

  const rowId = crypto.randomUUID();
  query(`
    create table public.${tableName} (id uuid primary key, owner_id uuid not null, marker text not null);
    alter table public.${tableName} enable row level security;
    alter table public.${tableName} force row level security;
    grant select,insert,update,delete on public.${tableName} to authenticated;
    create policy ${tableName}_select on public.${tableName} for select to authenticated
      using ((select public.current_user_access()) and owner_id=(select auth.uid()));
    create policy ${tableName}_insert on public.${tableName} for insert to authenticated
      with check ((select public.current_user_access()) and owner_id=(select auth.uid()));
    create policy ${tableName}_update on public.${tableName} for update to authenticated
      using ((select public.current_user_access()) and owner_id=(select auth.uid()))
      with check ((select public.current_user_access()) and owner_id=(select auth.uid()));
    create policy ${tableName}_delete on public.${tableName} for delete to authenticated
      using ((select public.current_user_access()) and owner_id=(select auth.uid()));
    insert into public.${tableName}(id,owner_id,marker) values(${sqlLiteral(rowId)}::uuid,${sqlLiteral(userId)}::uuid,'before-revocation');
    notify pgrst, 'reload schema';
  `, "create ephemeral RLS fixture");
  tableCreated = true;
  await new Promise((resolve) => setTimeout(resolve, 1_000));

  const tablePath = `${tableName}?select=id,marker&id=eq.${rowId}`;
  const before = await request("GET", tablePath, accessToken);
  assert.equal(before.status, 200, "Google JWT can read its fixture row before revocation");
  assert.equal(before.data?.length, 1, "pre-revocation positive control returned one owned row");

  query(`select app_private.operator_authorize_email(${sqlLiteral(normalizedEmail)},false,${sqlLiteral(syntheticReason)},'individualidades-site',${sqlLiteral(`REVOKE ${normalizedEmail}`)})`, "revoke local test account");
  authorizationRevoked = true;

  const afterSelect = await request("GET", tablePath, accessToken);
  assert.equal(afterSelect.status, 200, "revoked JWT SELECT returns a filtered result, not an authorization bypass");
  assert.equal(afterSelect.data?.length, 0, "revoked JWT cannot SELECT the previously visible row");

  const afterInsert = await request("POST", tableName, accessToken, {
    id: crypto.randomUUID(), owner_id: userId, marker: "after-revocation-insert",
  });
  assert.ok(!afterInsert.ok, "revoked JWT INSERT is denied by RLS");

  const afterUpdate = await request("PATCH", `${tableName}?id=eq.${rowId}`, accessToken, { marker: "after-revocation-update" });
  assert.ok(!afterUpdate.ok || afterUpdate.data?.length === 0, "revoked JWT UPDATE changes no rows");

  const afterDelete = await request("DELETE", `${tableName}?id=eq.${rowId}`, accessToken);
  assert.ok(!afterDelete.ok || afterDelete.data?.length === 0, "revoked JWT DELETE removes no rows");

  const remaining = Number(query(`select count(*) from public.${tableName} where id=${sqlLiteral(rowId)}::uuid and marker='before-revocation'`, "verify fixture row remains unchanged"));
  assert.equal(remaining, 1, "revoked JWT did not insert, update, or delete data");
  return ["google-session-verified", "positive-control-before-revocation", "select-filtered-after-revocation", "insert-denied-after-revocation", "update-no-op-after-revocation", "delete-no-op-after-revocation"];
}

async function cleanup() {
  if (!userId) return;
  if (authorizationRevoked && originalAuthorization) {
    query(`select app_private.operator_authorize_email(${sqlLiteral(normalizedEmail)},true,${sqlLiteral(syntheticReason)},'individualidades-site',${sqlLiteral(`AUTHORIZE ${normalizedEmail}`)})`, "restore local test account access");
    authorizationRevoked = false;
  }
  if (tableCreated) {
    query(`drop table if exists public.${tableName}; notify pgrst, 'reload schema'`, "drop ephemeral RLS fixture");
    tableCreated = false;
  }
  query(`delete from app_private.access_audit_events where reason=${sqlLiteral(syntheticReason)}`, "remove synthetic audit events");
  const cleanupState = JSON.parse(query(`select json_build_object(
    'authorized',(select count(*)=1 from app_private.authorized_emails where normalized_email=${sqlLiteral(normalizedEmail)} and is_active),
    'fixture_table',(select to_regclass(${sqlLiteral(`public.${tableName}`)}) is not null),
    'audit_events',(select count(*) from app_private.access_audit_events where reason=${sqlLiteral(syntheticReason)})
  )::text`, "verify local cleanup"));
  if (!cleanupState.authorized || cleanupState.fixture_table || Number(cleanupState.audit_events) !== 0) {
    throw new Error("Local Google test cleanup did not restore access and remove every fixture.");
  }
}

const server = createServer(async (request, response) => {
  const origin = request.headers.origin ?? "";
  if (origin === "http://127.0.0.1:5173") {
    response.setHeader("access-control-allow-origin", origin);
    response.setHeader("access-control-allow-headers", "content-type");
    response.setHeader("access-control-allow-methods", "POST, OPTIONS");
    response.setHeader("vary", "Origin");
  }
  response.setHeader("cache-control", "no-store");
  if (request.method === "OPTIONS") {
    response.writeHead(204).end();
    return;
  }
  if (request.method !== "POST" || request.url !== "/session" || origin !== "http://127.0.0.1:5173") {
    response.writeHead(404).end();
    return;
  }
  try {
    let body = "";
    for await (const chunk of request) {
      body += chunk;
      if (body.length > 8_192) throw new Error("Local test request is too large.");
    }
    const { accessToken } = JSON.parse(body);
    if (typeof accessToken !== "string" || accessToken.length < 100) throw new Error("An active local session is required.");
    const checks = await runDataApiProbe(accessToken);
    await cleanup();
    response.writeHead(200, { "content-type": "application/json" }).end(JSON.stringify({ result: "PASS", checks }));
    console.log(JSON.stringify({ result: "PASS", checks, target: "local" }));
  } catch (error) {
    try { await cleanup(); } catch { console.error("LOCAL account/fixture cleanup failed; check the local allowlist and test table."); }
    response.writeHead(400, { "content-type": "application/json" }).end(JSON.stringify({ error: "O teste local não pôde ser concluído. Acesse o console local para detalhes sem credenciais." }));
    console.error(`RQ-003 Google revocation probe failed: ${error instanceof Error ? error.message : "unknown error"}`);
    process.exitCode = 1;
  } finally {
    server.close();
  }
});

try {
  assertLocalSupabaseTarget();
  localKeys = localCredentials();
  server.requestTimeout = 180_000;
  server.headersTimeout = 10_000;
  server.listen(3211, "127.0.0.1", () => {
    console.log("LOCAL test server ready. Sign in with Google, then open http://127.0.0.1:5173/__local-rq003-google-revocation and press the test button.");
  });
  const timeout = setTimeout(() => {
    console.error("Timed out waiting for the local browser session; no account data was changed.");
    process.exitCode = 1;
    server.close();
  }, 300_000);
  server.once("close", () => clearTimeout(timeout));
} catch (error) {
  try { await cleanup(); } catch { console.error("LOCAL account/fixture cleanup failed; check the local allowlist and test table."); }
  console.error(`RQ-003 Google revocation probe could not start: ${error instanceof Error ? error.message : "unknown error"}`);
  process.exitCode = 1;
}
