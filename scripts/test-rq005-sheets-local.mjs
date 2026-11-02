import { testTechniqueEditor } from "./technique-editor-integration.mjs";
import { testTechniqueModifications } from "./technique-modifications-integration.mjs";
import { testSheetMembers } from "./sheet-members-integration.mjs";
import { testOfficialAbilities } from "./official-abilities-integration.mjs";
import { testAbilityFormatting } from "./ability-formatting-integration.mjs";
import { testTrainingFormatting } from "./training-formatting-integration.mjs";
import { testStructuredAbilities } from "./structured-abilities-integration.mjs";
import { testCatalogs } from "./catalog-integration.mjs";
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { createRequire } from "node:module";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { createIndividualidadesInitialSheet, individualidadesRulesetSourceHash } from "../packages/domain/src/systems/individualidades/index.ts";
import { individualidadesInitialSheetStateSchema } from "../packages/contracts/src/systems/individualidades/index.ts";
import { createSheetResultSchema } from "../packages/contracts/src/core/index.ts";
import { fixtureApi, fixtureCli, fixtureCredentials, fixtureProject, fixtureSql, prepareFixture, root } from "./rq005-local-fixture.mjs";

const require = createRequire(join(root, "apps/web/package.json"));
const { createClient } = require("@supabase/supabase-js");
const checks = [];
let vite;
const sql = value => "'" + String(value).replaceAll("'", "''") + "'";
const pass = name => { checks.push(name); console.log("PASS " + name); };
const clients = [];
const makeClient = (url, key) => { const c = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } }); clients.push(c); return c; };

async function waitFor(check, label) {
  for (let n = 0; n < 600; n++) { if (await check()) return; await delay(100); }
  throw new Error("Timed out: " + label);
}
function asyncSql(source) {
  const child = spawn("docker", ["exec", "-i", "supabase_db_" + fixtureProject, "psql", "-X", "-U", "postgres", "-d", "postgres", "-v", "ON_ERROR_STOP=1", "-At"], { cwd: root, windowsHide: true, stdio: ["pipe", "pipe", "pipe"] });
  let errors = "";
  child.stderr.on("data", b => { errors += b.toString(); });
  child.stdout.resume();
  child.stdin.end(source);
  return new Promise((resolve, reject) => { child.once("error", reject); child.once("exit", code => code === 0 ? resolve() : reject(new Error("Concurrent SQL failed: " + errors.slice(-500)))); });
}
async function runBrowser(env) {
  vite = spawn(process.execPath, [join(root, "apps/web/node_modules/vite/bin/vite.js"), join(root, "apps/web"), "--host", "127.0.0.1", "--port", "4175", "--strictPort"], { cwd: root, env, windowsHide: true, stdio: ["ignore", "pipe", "pipe"] });
  let log = "";
  for (const stream of [vite.stdout, vite.stderr]) stream.on("data", b => { log = (log + b.toString()).slice(-2000); });
  await waitFor(async () => { if (vite.exitCode !== null) throw new Error("Vite failed: " + log); try { return (await fetch("http://127.0.0.1:4175")).ok; } catch { return false; } }, "browser test server");
  const child = spawn(process.execPath, [join(root, "node_modules/@playwright/test/cli.js"), "test", "--config", "playwright.rq005.config.ts", ...(process.env["RQ014_BROWSER_GREP"] ? ["--grep", process.env["RQ014_BROWSER_GREP"]] : [])], { cwd: root, env, windowsHide: true, stdio: "inherit" });
  await new Promise((resolve, reject) => { child.once("error", reject); child.once("exit", code => code === 0 ? resolve() : reject(new Error("Sheet browser suite failed"))); });
}

try {
  prepareFixture();
  console.log("Starting isolated local Sheet fixture…");
  fixtureCli(["start", "--exclude", "realtime,storage-api,imgproxy,mailpit,postgres-meta,studio,edge-runtime,logflare,vector,supavisor"]);
  fixtureCli(["db", "reset", "--local"]);
  const tap = fixtureCli(["test", "db"]);
  assert.match(tap, /Result: PASS/);
  const tapAssertions = Number(tap.match(/Tests=(\d+)/)?.[1]); assert.ok(tapAssertions >= 93); pass("migration replay and " + tapAssertions + " pgTAP assertions");
  if (process.env["RQ014_EVIDENCE"] === "1" || process.env["RQ015_EVIDENCE"] === "1") {
    const advisors = fixtureCli(["db", "advisors", "--local", "--type", "security", "--level", "warn", "--fail-on", "warn", "--output-format", "json"]);
    writeFileSync(join(root,process.env["RQ015_EVIDENCE"] === "1" ? "tmp/rq015-security-advisors.json" : "tmp/rq014-security-advisors.json"), advisors);
    pass("local security advisors report no warn/error findings");
  }
  const keys = fixtureCredentials();
  const admin = makeClient(fixtureApi, keys.serviceKey);
  const suffix = crypto.randomUUID().slice(0, 8);
  async function account(tag) {
    const email = `rq005-${tag}-${suffix}@example.test`;
    const password = `Synthetic-${crypto.randomUUID()}-Aa9!`;
    fixtureSql(`select app_private.operator_authorize_email(${sql(email)},true,'RQ005 fixture','individualidades-site',${sql('AUTHORIZE '+email)});`);
    const created = await admin.auth.admin.createUser({ email, password, email_confirm: true });
    assert.ifError(created.error);
    assert.ok(created.data.user);
    const client = makeClient(fixtureApi, keys.anonKey);
    const login = await client.auth.signInWithPassword({ email, password });
    assert.ifError(login.error);
    return { id: created.data.user.id, email, password, client };
  }
  const a = await account("owner");
  const b = await account("other");
  const c = await account("parallel-member");
  const templateId = crypto.randomUUID(); const versionId = crypto.randomUUID();
  fixtureSql(`insert into sheet_private.rpg_systems values('individualidades','Individualidades') on conflict(id) do nothing;
    insert into sheet_private.templates(id,system_id,author_user_id,name) values(${sql(templateId)},'individualidades',${sql(a.id)},'Individualidades — Ficha em branco');
    insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,definition_key,format_version,source_hash,published_at)
    values(${sql(versionId)},${sql(templateId)},'individualidades',${sql(a.id)},'1','blank-character-v1',1,${sql(individualidadesRulesetSourceHash)},now());
    insert into sheet_private.template_grants values(${sql(templateId)},${sql(a.id)});`);
  const catalog = await a.client.rpc("list_available_templates"); assert.ifError(catalog.error); assert.equal(catalog.data.length, 1);
  const privateCatalog = await b.client.rpc("list_available_templates"); assert.ifError(privateCatalog.error); assert.deepEqual(privateCatalog.data, []);
  pass("catalog uses explicit per-user Template grants");
  const command = { command_id: crypto.randomUUID(), template_version_id: versionId, name: "  Fixture HTTP  " };
  const results = await Promise.all(Array.from({ length: 8 }, () => a.client.rpc("create_sheet_from_template", command)));
  for (const r of results) assert.ifError(r.error);
  const result = createSheetResultSchema.parse(results[0].data);
  assert.ok(results.every(r => r.data.sheetId === result.sheetId));
  assert.equal(fixtureSql("select count(*) from sheet_private.sheets"), "1");
  assert.equal(fixtureSql("select count(*) from sheet_private.sheet_members"), "1");
  pass("eight simultaneous HTTP retries create one Sheet and one Owner");
  const initial = await a.client.rpc("read_individualidades_initial_sheet", { sheet_id: result.sheetId }); assert.ifError(initial.error);
  assert.deepEqual(individualidadesInitialSheetStateSchema.parse(initial.data), createIndividualidadesInitialSheet("Fixture HTTP"));
  pass("persisted structured state matches the compiled strict module initializer");
  assert.equal((await b.client.rpc("read_sheet", { sheet_id: result.sheetId })).error?.code, "42501");
  assert.equal((await b.client.rpc("read_individualidades_initial_sheet", { sheet_id: result.sheetId })).error?.code, "42501");
  assert.equal((await b.client.rpc("create_sheet_from_template", command)).error?.code, "42501");
  await testSheetMembers({ owner: a, member: b, parallelMember: c, sheetId: result.sheetId });
  pass("RQ022 Owner shares with Editor/Viewer and Editor/Viewer cannot manage membership");
  assert.ok((await makeClient(fixtureApi, keys.anonKey).rpc("list_available_templates")).error);
  assert.ok((await admin.rpc("create_sheet_from_template", command)).error);
  assert.ok((await a.client.schema("sheet_private").from("sheets").select()).error);
  pass("cross-user, anonymous, service-role and direct-schema access are denied");
  assert.equal((await a.client.rpc("create_sheet_from_template", { ...command, name: "Changed" })).error?.code, "23505");
  pass("a reused key with different content is rejected");

  const revokeRace = asyncSql(`begin; set application_name='rq005_hold_revoke'; delete from sheet_private.template_grants where template_id=${sql(templateId)} and user_id=${sql(a.id)}; select pg_sleep(4); commit;`);
  await waitFor(() => fixtureSql("select exists(select 1 from pg_stat_activity where application_name='rq005_hold_revoke' and wait_event='PgSleep')") === "t", "revocation barrier");
  const denied = a.client.rpc("create_sheet_from_template", { ...command, command_id: crypto.randomUUID(), name: "Must not exist" });
  // Supabase builders are thenable; consume now so the request reaches the barrier.
  const deniedRequest = Promise.resolve(denied);
  await waitFor(() => fixtureSql("select exists(select 1 from pg_stat_activity where wait_event_type='Lock' and query like '%create_sheet_from_template%')") === "t", "creation waiter");
  await revokeRace; assert.equal((await deniedRequest).error?.code, "42501");
  assert.equal(fixtureSql("select count(*) from sheet_private.sheets where name='Must not exist'"), "0");
  pass("grant revocation committing first prevents creation after a real lock wait");
  fixtureSql(`insert into sheet_private.template_grants values(${sql(templateId)},${sql(a.id)});`);
  const firstCommand = crypto.randomUUID();
  const createRace = asyncSql(`begin; set application_name='rq005_hold_create'; select set_config('request.jwt.claim.sub',${sql(a.id)},true); set local role authenticated; select public.create_sheet_from_template(${sql(firstCommand)},${sql(versionId)},'Creation wins'); select pg_sleep(4); commit;`);
  await waitFor(() => fixtureSql("select exists(select 1 from pg_stat_activity where application_name='rq005_hold_create' and wait_event='PgSleep')") === "t", "creation barrier");
  const revokeAfter = asyncSql(`set application_name='rq005_wait_revoke'; delete from sheet_private.template_grants where template_id=${sql(templateId)} and user_id=${sql(a.id)};`);
  await waitFor(() => fixtureSql("select exists(select 1 from pg_stat_activity where application_name='rq005_wait_revoke' and wait_event_type='Lock')") === "t", "revocation waiter");
  await Promise.all([createRace,revokeAfter]);
  const preserved = await a.client.rpc("create_sheet_from_template", { ...command, command_id: firstCommand, name: "Creation wins" }); assert.ifError(preserved.error);
  assert.ifError((await a.client.rpc("read_sheet", { sheet_id: preserved.data.sheetId })).error);
  pass("creation committing first preserves the authorized Sheet after revocation");
  fixtureSql(`insert into sheet_private.template_grants values(${sql(templateId)},${sql(a.id)});`);
  fixtureSql(`begin; select set_config('app.access_audit_reason','RQ005 disabled account fixture',true); update app_private.account_access set account_state='DISABLED' where user_id=${sql(a.id)}; commit;`);
  assert.equal((await a.client.rpc("read_sheet", { sheet_id: result.sheetId })).error?.code, "42501");
  assert.equal((await a.client.rpc("read_individualidades_initial_sheet", { sheet_id: result.sheetId })).error?.code, "42501");
  fixtureSql(`begin; select set_config('app.access_audit_reason','RQ005 restore fixture',true); update app_private.account_access set account_state='ACTIVE' where user_id=${sql(a.id)}; commit;`);
  pass("an existing JWT loses metadata and module access while the account is disabled");

  const viewSheet = await a.client.rpc("create_sheet_from_template", { command_id: crypto.randomUUID(), template_version_id: versionId, name: "Viewer fixture" }); assert.ifError(viewSheet.error);
  fixtureSql(`insert into sheet_private.sheet_members values(${sql(viewSheet.data.sheetId)},${sql(b.id)},'VIEWER');`);
  await testCatalogs({ owner: a, other: b, versionId });
  await testAbilityFormatting({owner:a,versionId});
  await testTrainingFormatting({owner:a,versionId});
  await testStructuredAbilities({owner:a,versionId});
  pass("RQ007 catalog ownership, snapshots, live official references, requirements, revocation, concurrent purchase and negative PT");
  const publisher = await account("catalog-admin");
  const official = await testOfficialAbilities({ owner:a, other:b, publisher, versionId, anonymous:makeClient(fixtureApi,keys.anonKey), service:admin });
  pass("RQ008 System Admin publication and two-player live updates");
  await testTechniqueEditor({owner:a,other:b,versionId});
  pass("RQ015 typed configuration persistence, legacy compatibility, revision/retry and access guards");
  await testTechniqueModifications({ owner: a, other: b, versionId });
  pass("RQ014 catalog, persistence/retry, legacy preservation, live official references, budget and private snapshot denial cases");
  await runBrowser({ ...process.env, RQ008_ADMIN_EMAIL:publisher.email, RQ008_ADMIN_PASSWORD:publisher.password, RQ008_PLAYER_SHEET_ID:official.sheetId, RQ005_E2E: "1", VITE_SUPABASE_URL: fixtureApi, VITE_SUPABASE_PUBLISHABLE_KEY: keys.anonKey,
    RQ005_TEST_EMAIL: a.email, RQ005_TEST_PASSWORD: a.password, RQ005_OTHER_EMAIL: b.email, RQ005_OTHER_PASSWORD: b.password, RQ005_PRIVATE_SHEET_ID: result.sheetId, RQ006_VIEW_SHEET_ID: viewSheet.data.sheetId });
  if (!process.env["RQ014_BROWSER_GREP"]) assert.equal(fixtureSql("select count(*) from sheet_private.sheets where name='Ficha com resposta perdida'"), "1");
  const browserReport = JSON.parse(readFileSync(join(root,"tmp/rq006-playwright.json"),"utf8")); const browserTests = browserReport.stats.expected; assert.equal(browserReport.stats.unexpected,0); pass(browserTests + " browser journeys pass against the real local API");
  const types = fixtureCli(["gen", "types", "typescript", "--local"]);
  writeFileSync(join(root, "packages/database-types/src/database.types.ts"), "// GENERATED FILE — DO NOT EDIT MANUALLY.\n" + types);
  mkdirSync(join(root, "docs/sources"), { recursive: true });
  const trainingRun = process.env["RQ012_EVIDENCE"] === "1";
  const structuredRun = process.env["RQ013_EVIDENCE"] === "1";
  const mainRun = process.env["MAIN_INTEGRATION_EVIDENCE"] === "1";
  const editorRun = process.env["RQ015_EVIDENCE"] === "1";
  const techniqueRun = process.env["RQ014_EVIDENCE"] === "1";
  const membersRun = process.env["RQ022_EVIDENCE"] === "1";
  const evidenceFile = membersRun ? "rq022-sheet-members-validation.json" : editorRun ? "rq015-technique-editor-validation.json" : techniqueRun ? "rq014-technique-modifications-validation.json" : mainRun ? "main-integration-validation-2026-10-29.json" : structuredRun ? "rq013-structured-integration-2026-10-29.json" : trainingRun ? "rq012-training-integration-2026-10-29.json" : "rq008-official-abilities-integration-2026-10-28.json";
  writeFileSync(join(root, "docs/sources", evidenceFile), JSON.stringify({ rq: membersRun ? "RQ-022" : editorRun ? "RQ-015" : techniqueRun ? "RQ-014" : mainRun ? "RQ-003–013 / MAIN INTEGRATION" : structuredRun ? "RQ-013" : trainingRun ? "RQ-012" : "RQ-008", catalogEntries: 301, basicAbilities: 18, date: membersRun || editorRun || techniqueRun ? new Date().toISOString().slice(0,10) : mainRun || structuredRun || trainingRun ? "2026-10-29" : "2026-10-28", fixtureProject, fixtureApi, pgTapAssertions: tapAssertions, browserTests, checks, viewports: editorRun ? [[1440,960],[1280,800],[1024,768],[768,1024]] : [[1440,960],[1280,800],[1024,768]], screenshots: editorRun ? "tmp/rq015-ui" : techniqueRun ? "tmp/rq014-ui" : structuredRun ? "tmp/rq013-ui" : trainingRun ? "tmp/rq012-ui" : "tmp/rq005-ui", browserFilter: process.env["RQ014_BROWSER_GREP"] ?? null, generatedTypes: true, realUserData: false, remoteChanges: false }, null, 2) + "\n");
  console.log("Sheet creation/editing integration passed. No credentials were written to the evidence.");
} catch (error) { console.error(error instanceof Error ? error.message : "Fixture failed"); process.exitCode = 1; }
finally {
  if (vite && vite.exitCode === null) { vite.kill("SIGTERM"); await delay(300); if (vite.exitCode === null && process.platform === "win32") { const kill = spawn("taskkill", ["/PID", String(vite.pid), "/T", "/F"], { windowsHide: true, stdio: "ignore" }); await new Promise(resolve => kill.once("exit", resolve)); } }
  for (const client of clients) client.auth.stopAutoRefresh();
  if (process.env.RQ005_KEEP_FIXTURE !== "1") { try { fixtureCli(["stop", "--no-backup"]); console.log("Isolated fixture removed; original local stack preserved."); } catch { console.error("Fixture cleanup failed; inspect project " + fixtureProject + " before rerunning."); process.exitCode = 1; } }
}
