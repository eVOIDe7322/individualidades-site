import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { assertLocalSupabaseTarget, runSupabase } from "./supabase-local.mjs";

try {
  assertLocalSupabaseTarget();
  const generated = runSupabase(["gen", "types", "typescript", "--local"], { capture: true });
  const destination = join(process.cwd(), "packages", "database-types", "src", "database.types.ts");
  mkdirSync(dirname(destination), { recursive: true });
  writeFileSync(destination, `// GENERATED FILE — DO NOT EDIT MANUALLY.\n${generated}`, "utf8");
  console.log(`Generated ${destination}`);
} catch (error) {
  console.error(error instanceof Error ? error.message : error);
  process.exitCode = 1;
}
