import { spawn } from "node:child_process";
import { resolve } from "node:path";
import { assertLocalSupabaseTarget, runSupabase } from "./supabase-local.mjs";

assertLocalSupabaseTarget();
const status = runSupabase(["status", "--output", "env"], { capture: true });
const publicKey = status.match(/^ANON_KEY="?([^"\r\n]+)"?$/m)?.[1];
const apiUrl = status.match(/^API_URL="?([^"\r\n]+)"?$/m)?.[1];
if (!publicKey || !apiUrl) throw new Error("Local public API configuration unavailable.");
const child = spawn(process.execPath, [resolve("apps/web/node_modules/vite/bin/vite.js"), resolve("apps/web"), "--host", "127.0.0.1", "--port", "5173", "--strictPort"], {
  windowsHide: true, stdio: "inherit", env: { ...process.env, VITE_SUPABASE_URL: apiUrl, VITE_SUPABASE_PUBLISHABLE_KEY: publicKey },
});
child.once("exit", code => { process.exitCode = code ?? 1; });
