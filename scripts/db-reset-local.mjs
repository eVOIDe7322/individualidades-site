import { assertLocalSupabaseTarget, runSupabase } from "./supabase-local.mjs";

try {
  assertLocalSupabaseTarget();
  runSupabase(["db", "reset", "--local"]);
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
}
