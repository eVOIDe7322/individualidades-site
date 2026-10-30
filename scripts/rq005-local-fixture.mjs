import { spawnSync } from "node:child_process";
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

export const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
export const fixture = path.join(root, "tmp", "rq005-sheet-test");
export const fixtureApi = "http://127.0.0.1:55321";
export const fixtureProject = "rq005-sheet-test";
const cli = path.join(root, "node_modules/supabase/dist/supabase.js");
const database = "supabase_db_" + fixtureProject;

export function guardFixture() {
  const config = readFileSync(path.join(fixture, "supabase/config.toml"), "utf8");
  if (!config.includes(`project_id = "${fixtureProject}"`) || !config.includes("port = 55321")
    || existsSync(path.join(fixture, "supabase/.temp/project-ref"))) throw new Error("Refusing an unverified fixture target.");
  if (process.env.DOCKER_HOST && !/^(npipe|unix):/.test(process.env.DOCKER_HOST)) throw new Error("Only local Docker is allowed.");
}

export function fixtureCli(args) {
  guardFixture();
  const result = spawnSync(process.execPath, [cli, ...args, "--workdir", fixture], { cwd: root, encoding: "utf8", windowsHide: true, maxBuffer: 8 * 1024 * 1024 });
  if (result.error || result.status !== 0) {
    const diagnostic = ((result.stderr || result.error?.message || "") + "\n" + (result.stdout || "")).replace(/eyJ[A-Za-z0-9_.-]+/g, "[redacted]").replace(/sb_secret_[A-Za-z0-9_-]+/g, "[redacted]");
    throw new Error("Fixture CLI failed: " + diagnostic.slice(-2500));
  }
  return result.stdout;
}

export function prepareFixture() {
  mkdirSync(path.join(fixture, "supabase/migrations"), { recursive: true });
  mkdirSync(path.join(fixture, "supabase/tests"), { recursive: true });
  let config = readFileSync(path.join(root, "supabase/config.toml"), "utf8");
  config = config.replace('project_id = "individualidades-site"', `project_id = "${fixtureProject}"`);
  for (const [from, to] of [[55341,55321],[55342,55322],[55340,55320],[55343,55323],[55344,55324],[55347,55327],[54321,55321],[54322,55322],[54320,55320],[54323,55323],[54324,55324],[54327,55327],[6543,6553]]) config = config.replaceAll(String(from), String(to));
  config = config.replace(/(\[auth\.external\.google\][\s\S]*?enabled\s*=\s*)true/, "$1false");
  config = config.replace(/(\[analytics\][\s\S]*?enabled\s*=\s*)true/, "$1false");
  writeFileSync(path.join(fixture, "supabase/config.toml"), config);
  copyFileSync(path.join(root, "supabase/roles.sql"), path.join(fixture, "supabase/roles.sql"));
  writeFileSync(path.join(fixture, "supabase/seed.sql"), "-- Synthetic fixtures are created by the test runner.\n");
  for (const file of readdirSync(path.join(root, "supabase/migrations")).filter(f => f.endsWith(".sql"))) copyFileSync(path.join(root, "supabase/migrations", file), path.join(fixture, "supabase/migrations", file));
  for (const file of readdirSync(path.join(root, "supabase/tests")).filter(f => f.endsWith(".sql"))) copyFileSync(path.join(root, "supabase/tests", file), path.join(fixture, "supabase/tests", file));
  guardFixture();
}

export function fixtureCredentials() {
  const output = fixtureCli(["status", "--output", "env"]);
  const values = Object.fromEntries([...output.matchAll(/^([A-Z_]+)="?([^"\r\n]*)"?$/gm)].map(m => [m[1], m[2]]));
  if (values.API_URL !== fixtureApi || !values.ANON_KEY || !values.SERVICE_ROLE_KEY) throw new Error("Fixture credentials unavailable or nonlocal.");
  return { apiUrl: fixtureApi, anonKey: values.ANON_KEY, serviceKey: values.SERVICE_ROLE_KEY };
}

export function fixtureSql(sql) {
  guardFixture();
  const r = spawnSync("docker", ["exec", "-i", database, "psql", "-X", "-U", "postgres", "-d", "postgres", "-v", "ON_ERROR_STOP=1", "-At"], { cwd: root, input: sql, encoding: "utf8", windowsHide: true, maxBuffer: 4 * 1024 * 1024 });
  if (r.error || r.status !== 0) throw new Error("Fixture SQL failed: " + (r.stderr || r.error?.message || "").slice(-1500));
  return r.stdout.trim();
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const action = process.argv[2];
    if (action === "start") { prepareFixture(); fixtureCli(["start", "--exclude", "realtime,storage-api,imgproxy,mailpit,postgres-meta,studio,edge-runtime,logflare,vector,supavisor"]); console.log("Isolated Sheet test stack started at " + fixtureApi); }
    else if (action === "reset") { prepareFixture(); fixtureCli(["db", "reset", "--local"]); console.log("Isolated Sheet test database reset and migrations replayed."); }
    else if (action === "stop") { guardFixture(); fixtureCli(["stop", "--no-backup"]); console.log("Isolated Sheet test stack and volumes removed."); }
    else if (action === "status") { fixtureCredentials(); console.log("Isolated Sheet stack is available; credentials withheld."); }
    else throw new Error("Expected start, reset, status or stop.");
  } catch (error) { console.error(error.message); process.exitCode = 1; }
}
