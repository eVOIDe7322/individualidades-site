import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const root = process.cwd();
const supabaseDirectory = join(root, "supabase");
const cliPath = join(root, "node_modules", "supabase", "dist", "supabase.js");

export function runSupabase(args, { capture = false } = {}) {
  if (!existsSync(cliPath)) {
    throw new Error("Supabase CLI ausente. Execute pnpm install primeiro.");
  }

  const result = spawnSync(process.execPath, [cliPath, ...args], {
    cwd: root,
    encoding: "utf8",
    stdio: capture ? ["ignore", "pipe", "pipe"] : "inherit",
  });

  if (result.error) throw result.error;
  if (result.status !== 0) {
    if (capture && result.stderr) process.stderr.write(result.stderr);
    process.exit(result.status ?? 1);
  }

  return capture ? result.stdout : "";
}

export function assertLocalProjectIdentity(config, hasLinkedProject) {
  if (!/^project_id\s*=\s*"individualidades-site"\s*$/m.test(config)) {
    throw new Error("Recusado: project_id local não corresponde a individualidades-site.");
  }

  if (hasLinkedProject) {
    throw new Error("Recusado: há um project-ref vinculado. Remova o vínculo antes da operação local.");
  }
}

export function assertLocalApiUrl(apiUrlValue) {
  const apiUrl = new URL(apiUrlValue);
  const isLoopback = apiUrl.hostname === "127.0.0.1" || apiUrl.hostname === "localhost";
  if (!isLoopback || !["54321", "55341"].includes(apiUrl.port)) {
    throw new Error(`Recusado: destino fora do Supabase local esperado (${apiUrl.origin}).`);
  }
}

export function configuredLocalApiUrl() {
  const config = readFileSync(join(supabaseDirectory, "config.toml"), "utf8");
  const port = config.match(/\[api\][\s\S]*?^port\s*=\s*(\d+)/m)?.[1];
  const apiUrl = `http://127.0.0.1:${port}`;
  assertLocalApiUrl(apiUrl);
  return apiUrl;
}

export function assertLocalSupabaseTarget() {
  const configPath = join(supabaseDirectory, "config.toml");
  const config = readFileSync(configPath, "utf8");

  const linkedProjectPath = join(supabaseDirectory, ".temp", "project-ref");
  assertLocalProjectIdentity(config, existsSync(linkedProjectPath));

  const status = runSupabase(["status", "--output", "env"], { capture: true });
  const apiUrlMatch = status.match(/^API_URL=["']?([^"'\r\n]+)["']?$/m);
  if (!apiUrlMatch) throw new Error("Recusado: status local não forneceu API_URL.");

  assertLocalApiUrl(apiUrlMatch[1]);
}
