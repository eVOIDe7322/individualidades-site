import path from "node:path";
import { builtinModules } from "node:module";
import ts from "typescript";

const normalized = (value) => path.resolve(value).replaceAll("\\", "/");
const inside = (file, directory) => file === directory || file.startsWith(directory + "/");
const builtins = new Set(builtinModules.map((name) => name.replace(/^node:/, "")));

// Compiler API: comments and arbitrary strings are not dependency edges.
export function importsOf(file, source) {
  const tree = ts.createSourceFile(file, source, ts.ScriptTarget.Latest, true);
  const result = [];
  const add = (node) => result.push(ts.isStringLiteralLike(node) ? node.text : null);
  function visit(node) {
    if (ts.isImportDeclaration(node) || ts.isExportDeclaration(node)) {
      if (node.moduleSpecifier) add(node.moduleSpecifier);
    } else if (ts.isImportEqualsDeclaration(node) && ts.isExternalModuleReference(node.moduleReference)) {
      if (node.moduleReference.expression) add(node.moduleReference.expression);
    } else if (ts.isImportTypeNode(node) && ts.isLiteralTypeNode(node.argument)) {
      add(node.argument.literal);
    } else if (ts.isCallExpression(node) && (node.expression.kind === ts.SyntaxKind.ImportKeyword ||
      (ts.isIdentifier(node.expression) && node.expression.text === "require"))) {
      if (node.arguments[0]) add(node.arguments[0]);
      else result.push(null);
    }
    ts.forEachChild(node, visit);
  }
  visit(tree);
  return [...new Set(result)];
}

function featureOf(file, root) {
  const base = normalized(path.join(root, "apps/web/src/features"));
  if (!inside(file, base)) return null;
  const parts = file.slice(base.length + 1).split("/");
  const length = parts[0] === "systems" ? Math.min(3, parts.length - 1) : 1;
  return { id: parts.slice(0, length).join("/"), root: base + "/" + parts.slice(0, length).join("/") };
}

export function analyzeSources({ root, sources, packages }) {
  root = normalized(root);
  const files = new Map([...sources].map(([name, text]) => [normalized(name), text]));
  const packageList = packages.map((p) => ({ ...p, directory: normalized(p.directory) }));
  const violations = [];
  const graph = new Map();
  const fail = (file, reason) => violations.push(path.relative(root, file).replaceAll("\\", "/") + ": " + reason);
  const part = (file, name) => inside(file, root + "/packages/" + name + "/src");
  const core = (file) => ["domain", "contracts"].some((p) => inside(file, root + "/packages/" + p + "/src/core"));
  const system = (file) => file.match(/\/(?:domain|contracts)\/src\/systems\/([^/]+)\//)?.[1] ?? null;
  const systemUi = (file) => file.match(/\/features\/systems\/([^/]+)\//)?.[1] ?? null;

  function resolve(file, specifier) {
    if (specifier.startsWith(".")) {
      const base = normalized(path.resolve(path.dirname(file), specifier));
      return [base, base.replace(/\.js$/, ".ts"), base + ".ts", base + ".tsx", base + ".js", base + "/index.ts", base + "/index.tsx"]
        .find((candidate) => files.has(candidate));
    }
    const pkg = packageList.find((p) => specifier === p.name || specifier.startsWith(p.name + "/"));
    if (!pkg) {
      if (specifier.startsWith("@individualidades/") || specifier.startsWith("#")) fail(file, "unresolved internal package/alias: " + specifier);
      return null;
    }
    const entry = specifier === pkg.name ? "." : "." + specifier.slice(pkg.name.length);
    const target = pkg.exports[entry];
    if (typeof target !== "string") { fail(file, "package API is not exported: " + specifier); return null; }
    return normalized(path.resolve(pkg.directory, target));
  }

  for (const [file, source] of files) {
    const edges = new Set();
    const pure = part(file, "domain") || part(file, "contracts");
    const sourceFeature = featureOf(file, root);
    for (const specifier of importsOf(file, source)) {
      if (specifier === null) { fail(file, "computed import/require cannot be statically checked"); continue; }
      if (pure && (/^(?:react(?:-dom)?(?:\/|$)|@supabase\/|supabase(?:\/|$)|node:)/.test(specifier) || builtins.has(specifier) || /\.(?:css|scss|sass|less|svg|png)$/.test(specifier))) fail(file, "forbidden runtime dependency: " + specifier);
      const target = resolve(file, specifier);
      if (!target) {
        if (specifier.startsWith(".") && !/\.(?:css|svg|png)$/.test(specifier)) fail(file, "unresolved local import: " + specifier);
        continue;
      }
      edges.add(target);
      if (part(file, "domain") && !part(target, "domain")) fail(file, "domain cannot depend on transport, UI, backend or database: " + specifier);
      if (part(file, "contracts") && !(part(target, "contracts") || part(target, "domain"))) fail(file, "contracts cannot depend on UI, backend or database: " + specifier);
      if (system(file) && system(target) && system(file) !== system(target)) fail(file, "RPG module cannot depend on another system: " + specifier);
      if (system(file) && core(target) && path.basename(target) !== "index.ts") fail(file, "module must consume a public Core index: " + specifier);
      const targetFeature = featureOf(target, root);
      if (targetFeature && sourceFeature?.id !== targetFeature.id && target !== targetFeature.root + "/index.ts") fail(file, "cross-feature import must use its public index: " + specifier);
      if (sourceFeature && !sourceFeature.id.startsWith("systems/") && (system(target) || systemUi(target))) fail(file, "generic feature cannot import an RPG module: " + specifier);
      if (systemUi(file) && systemUi(target) && systemUi(file) !== systemUi(target)) fail(file, "system UI cannot depend on another RPG: " + specifier);
    }
    graph.set(file, edges);
  }
  // Follow intermediary barrels, including those outside core/.
  for (const start of files.keys()) {
    if (!core(start)) continue;
    const seen = new Set([start]);
    const queue = [...(graph.get(start) ?? [])];
    while (queue.length) {
      const target = queue.shift();
      if (seen.has(target)) continue;
      seen.add(target);
      if (system(target)) fail(start, "Core reaches an RPG module through its dependency graph: " + path.relative(root, target));
      queue.push(...(graph.get(target) ?? []));
    }
  }
  const visiting = new Set(), visited = new Set();
  function checkCycle(file) {
    if (visiting.has(file)) { fail(file, "dependency cycle"); return; }
    if (visited.has(file)) return;
    visiting.add(file);
    for (const target of graph.get(file) ?? []) if (files.has(target)) checkCycle(target);
    visiting.delete(file);
    visited.add(file);
  }
  for (const file of files.keys()) checkCycle(file);
  return [...new Set(violations)];
}
