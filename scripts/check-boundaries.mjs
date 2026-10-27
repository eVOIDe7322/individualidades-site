import { readFileSync, readdirSync } from "node:fs";
import path from "node:path";
import { analyzeSources } from "./architecture-boundaries.mjs";

const root = process.cwd();
const sources = new Map();
function readSources(directory) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const file = path.join(directory, entry.name);
    if (entry.isDirectory()) readSources(file);
    else if (/\.[cm]?[jt]sx?$/.test(entry.name)) sources.set(file, readFileSync(file, "utf8"));
  }
}
const packages = readdirSync(path.join(root, "packages"), { withFileTypes: true })
  .filter((entry) => entry.isDirectory()).map((entry) => {
    const directory = path.join(root, "packages", entry.name);
    const manifest = JSON.parse(readFileSync(path.join(directory, "package.json"), "utf8"));
    readSources(path.join(directory, "src"));
    return { name: manifest.name, directory, exports: manifest.exports };
  });
readSources(path.join(root, "apps/web/src"));
const violations = analyzeSources({ root, sources, packages });
if (violations.length) {
  console.error(violations.join("\n"));
  process.exitCode = 1;
} else {
  console.log("Core/module/package/feature import boundaries OK (TypeScript AST).");
}
