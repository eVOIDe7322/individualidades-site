import assert from "node:assert/strict";
import path from "node:path";
import { test } from "node:test";
import { analyzeSources, importsOf } from "./architecture-boundaries.mjs";

const root = path.resolve("virtual-architecture-fixture");
const domain = "packages/domain/src/";
const contracts = "packages/contracts/src/";
const web = "apps/web/src/";
const core = domain + "core/index.ts";
const system = domain + "systems/individualidades/index.ts";
const metadata = ["domain", "contracts", "database-types"].map((name) => ({
  name: "@individualidades/" + name,
  directory: path.join(root, "packages", name),
  exports: { ".": "./src/index.ts", "./core": "./src/core/index.ts", "./systems/individualidades": "./src/systems/individualidades/index.ts" },
}));
function analyze(files) {
  const sources = new Map(Object.entries({
    [core]: "export {};", [system]: "export {};",
    [domain + "index.ts"]: 'export * from "./core/index.ts";',
    [contracts + "core/index.ts"]: "export {};",
    [contracts + "systems/individualidades/index.ts"]: "export {};",
    ...files,
  }).map(([name, text]) => [path.join(root, name), text]));
  return analyzeSources({ root, sources, packages: metadata });
}
function denied(files, reason) {
  assert.ok(analyze(files).some((message) => message.includes(reason)), JSON.stringify(analyze(files)));
}

test("parses dependencies without treating comments and strings as imports", () => {
  assert.deepEqual(importsOf("example.ts", '// import "react"\nconst text = \'from "react"\';'), []);
});

for (const statement of [
  'import { x } from "../systems/individualidades/index.ts";',
  'export * from "../systems/individualidades/index.ts";',
  'export type { X } from "../systems/individualidades/index.ts";',
  'const m = import("../systems/individualidades/index.ts");',
  'type X = import("../systems/individualidades/index.ts").X;',
  'import x = require("../systems/individualidades/index.ts");',
]) test("rejects Core dependency syntax: " + statement, () => {
  denied({ [core]: statement }, "Core reaches an RPG module");
});

test("rejects a module hidden behind an intermediary barrel", () => {
  denied({ [core]: 'export * from "../bridge.ts";', [domain + "bridge.ts"]: 'export * from "./systems/individualidades/index.ts";' }, "Core reaches an RPG module");
});

for (const specifier of ["react", "react-dom/client", "@supabase/supabase-js", "node:fs", "fs", "./theme.css"]) {
  test("rejects impure dependency " + specifier, () => denied({ [core]: 'import "' + specifier + '";' }, "forbidden runtime dependency"));
}
test("rejects multiline React imports and type-only runtime dependencies", () => {
  denied({ [core]: 'import type {\n ReactNode\n} from "react";' }, "forbidden runtime dependency");
});
test("rejects computed imports", () => denied({ [core]: "const id = 'x'; import(id);" }, "computed import"));
test("allows module to consume public Core", () => assert.deepEqual(analyze({ [system]: 'import type { X } from "../../core/index.ts";' }), []));
test("rejects private Core consumption from module", () => denied({ [system]: 'import "../../core/private.ts";', [domain + "core/private.ts"]: "export {};" }, "public Core index"));
test("rejects cross-system dependencies", () => denied({ [system]: 'import "../future/index.ts";', [domain + "systems/future/index.ts"]: "export {};" }, "another system"));
test("rejects domain dependency on contracts", () => denied({ [core]: 'import "@individualidades/contracts/core";' }, "domain cannot depend"));
test("allows composition to use declared package subpaths", () => assert.deepEqual(analyze({ [web + "app/registry.ts"]: 'import "@individualidades/domain/core"; import "@individualidades/domain/systems/individualidades";' }), []));
test("rejects undeclared deep package imports", () => denied({ [web + "app/registry.ts"]: 'import "@individualidades/domain/src/core/index.ts";' }, "not exported"));
test("rejects internal aliases without a known resolution", () => denied({ [core]: 'import "#hidden-module";' }, "unresolved internal"));
test("rejects generic feature consuming system domain", () => denied({ [web + "features/sheets/index.ts"]: 'import "@individualidades/domain/systems/individualidades";' }, "generic feature"));
test("rejects cross-feature internals", () => denied({ [web + "features/sheets/index.ts"]: 'import "../sharing/private.ts";', [web + "features/sharing/private.ts"]: "export {};" }, "public index"));
test("allows cross-feature public APIs", () => assert.deepEqual(analyze({ [web + "features/sheets/index.ts"]: 'import "../sharing/index.ts";', [web + "features/sharing/index.ts"]: "export {};" }), []));
test("rejects generic feature consuming system UI", () => denied({ [web + "features/sheets/index.ts"]: 'import "../systems/individualidades/sheet/index.ts";', [web + "features/systems/individualidades/sheet/index.ts"]: "export {};" }, "generic feature"));
test("rejects feature cycles even through public APIs", () => denied({ [web + "features/a/index.ts"]: 'import "../b/index.ts";', [web + "features/b/index.ts"]: 'import "../a/index.ts";' }, "dependency cycle"));
