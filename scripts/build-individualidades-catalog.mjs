// RQ-007: deterministic, reviewed module content. Never downloads or mutates a database.
import { readFileSync, writeFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { individualidadesCatalogItemSchema } from "../packages/contracts/src/systems/individualidades/index.ts";
const source = JSON.parse(readFileSync("docs/sources/rq007-individualidades-catalog.json", "utf8"));
const book = readFileSync("references/individualidades/2026-10-28/Individualidades.pdf");
if (createHash("sha256").update(book).digest("hex") !== source.source_hash) throw new Error("Book/catalog edition mismatch");
const quote = value => "'" + String(value).replaceAll("'", "''") + "'";
const ids = new Set();
for (const item of source.items) {
  individualidadesCatalogItemSchema.parse(Object.fromEntries(Object.entries(item).filter(([key]) => !["source_hash", "source_page"].includes(key))));
  if (ids.has(item.id) || item.source_hash !== source.source_hash || !Number.isInteger(item.source_page) || item.source_page < 1 || item.source_page > 122) throw new Error("Invalid catalog provenance");
  ids.add(item.id);
}
const counts = Object.fromEntries([...new Set(source.items.map(item => item.content_type))].map(kind => [kind, source.items.filter(item => item.content_type === kind).length]));
if (JSON.stringify(counts) !== JSON.stringify({ variant: 6, personality: 17, talent: 75, condition: 36, ability: 81, equipment: 44, training: 18 })) throw new Error("Unexpected catalog coverage");
const statements = ["-- RQ-007 reviewed official content; edition 2026-10-28. No sample character data.", "insert into sheet_private.rpg_systems(id,name) values('individualidades','Individualidades') on conflict(id) do nothing;",
  ...source.items.map(item => `insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values(${quote(item.id)},'individualidades',${quote(item.content_type)},${item.version},${quote(JSON.stringify(item.definition))}::jsonb,${quote(item.source_hash)},${item.source_page});`)];
const target = process.argv[2];
if (target) {
  if (!/^supabase\/migrations\/\d{14}_[a-z_]+\.sql$/.test(target)) throw new Error("Expected a generated migration in this repository");
  const old = readFileSync(target, "utf8");
  if (old.includes("RQ-007 reviewed official content")) throw new Error("Catalog already appended");
  writeFileSync(target, old.trimEnd() + "\n\n" + statements.join("\n") + "\n");
}
console.log("Validated 277 module definitions, stable IDs, strict contracts and current PDF hash.");
