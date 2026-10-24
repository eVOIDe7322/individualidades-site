import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const violations = [];
const forbiddenByPackage = {
  domain: /(?:from\s*["'](?:react(?:-dom)?|@supabase\/|supabase|.*\.css)|import\s*["'](?:react(?:-dom)?|@supabase\/|supabase|.*\.css))/,
  contracts: /(?:from\s*["'](?:react(?:-dom)?|@supabase\/|supabase|@individualidades\/web|.*\.css)|import\s*["'](?:react(?:-dom)?|@supabase\/|supabase|@individualidades\/web|.*\.css))/,
};

function inspect(packageName, directory, pattern) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const path = join(directory, entry.name);
    if (entry.isDirectory()) inspect(packageName, path, pattern);
    else if (/\.[cm]?[jt]sx?$/.test(entry.name) && pattern.test(readFileSync(path, "utf8"))) {
      violations.push(`${packageName}: forbidden runtime import in ${path}`);
    }
  }
}

for (const [packageName, pattern] of Object.entries(forbiddenByPackage)) {
  inspect(packageName, join(root, "packages", packageName, "src"), pattern);
}

const webRoot = join(root, "apps", "web", "src");
function checkPublicPackageImports(directory) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const path = join(directory, entry.name);
    if (entry.isDirectory()) checkPublicPackageImports(path);
    else if (/\.[cm]?[jt]sx?$/.test(entry.name)) {
      const source = readFileSync(path, "utf8");
      for (const match of source.matchAll(/["'](@individualidades\/[a-z-]+(?:\/[^"']+)?)["']/g)) {
        if (match[1].split("/").length > 2) violations.push(`web must import package public API: ${path}: ${match[1]}`);
      }
    }
  }
}
checkPublicPackageImports(webRoot);

if (violations.length) {
  console.error(violations.join("\n"));
  process.exit(1);
}

console.log("Package import boundaries OK.");
