import { readdirSync, readFileSync, statSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const outputDirectory = join(root, "apps", "web", "dist");
const forbiddenMarkers = [
  ["service role key", /(?:VITE_)?SUPABASE_SERVICE_ROLE_KEY|service_role_key/i],
  ["paid provider key", /(?:OPENAI|ANTHROPIC|GEMINI|STRIPE)_API_KEY/i],
  ["provider secret token", /\bsk-(?:live|test|proj)-[A-Za-z0-9_-]{16,}/],
];
const violations = [];

function scan(directory) {
  for (const entry of readdirSync(directory)) {
    const path = join(directory, entry);
    if (statSync(path).isDirectory()) scan(path);
    else {
      if (path.endsWith(".map")) violations.push(`unexpected source map: ${path}`);
      const contents = readFileSync(path, "utf8");
      for (const [name, pattern] of forbiddenMarkers) {
        if (pattern.test(contents)) violations.push(`${name} marker found: ${path}`);
      }
    }
  }
}

try {
  scan(outputDirectory);
} catch (error) {
  console.error(`Build output is missing; run the web build first. ${error}`);
  process.exit(1);
}

if (violations.length) {
  console.error(violations.join("\n"));
  process.exit(1);
}

console.log("Bundle secret-marker and source-map scan passed.");
