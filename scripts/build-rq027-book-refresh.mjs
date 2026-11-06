// RQ-027: deterministic content migration from the user-supplied V0.9 book.
// This script only validates local source files and writes the requested migration.
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { individualidadesCatalogItemSchema, individualidadesContentDefinitionSchema } from "../packages/contracts/src/systems/individualidades/index.ts";
import { individualidadesOfficialAbilitySchema } from "../packages/contracts/src/systems/individualidades/official-abilities.ts";

const pdfPath = "references/individualidades/2026-11-05/Individualidades-V0.9.pdf";
const pdfHash = createHash("sha256").update(readFileSync(pdfPath)).digest("hex");
const catalog = JSON.parse(readFileSync("docs/sources/rq027-v09-individualidades-catalog.json", "utf8"));
const basics = JSON.parse(readFileSync("docs/sources/rq027-v09-basic-abilities.json", "utf8"));
const modifications = JSON.parse(readFileSync("docs/sources/rq027-v09-modifications.json", "utf8"));
const mapping = JSON.parse(readFileSync("docs/sources/rq027-ability-id-mapping.json", "utf8"));
const target = process.argv[2] ?? "supabase/migrations/20261105220000_individualidades_v09_catalog_refresh.sql";
if (!/^supabase\/migrations\/\d{14}_[a-z0-9_]+\.sql$/.test(target)) throw new Error("Expected a migration path in this repository");
if (catalog.sha256 !== pdfHash || basics.sha256 !== pdfHash || modifications.sourceHash !== pdfHash || mapping.sourceHash !== pdfHash) throw new Error("Source manifests do not match the supplied PDF hash");
if (catalog.pageCount !== 141 || catalog.items.length !== 277 || basics.items.length !== 18 || modifications.items.length !== 24 || mapping.items.length !== 81) throw new Error("Unexpected V0.9 catalog coverage");

const expected = { variant: 6, personality: 17, talent: 75, condition: 36, equipment: 44, training: 18, ability: 81 };
const counts = Object.fromEntries(Object.entries(expected).map(([kind]) => [kind, catalog.items.filter(item => item.content_type === kind).length]));
if (JSON.stringify(counts) !== JSON.stringify(expected)) throw new Error("Unexpected content type counts");
const rows = [...catalog.items, ...basics.items, ...modifications.items];
const ids = new Set();
for (const row of rows) {
  if (ids.has(row.id)) throw new Error(`Duplicate official content ID ${row.id}`);
  ids.add(row.id);
  if (row.source_hash && row.source_hash !== pdfHash) throw new Error(`Stale source hash for ${row.id}`);
  if (row.source_page && (row.source_page < 1 || row.source_page > 141)) throw new Error(`Invalid PDF page for ${row.id}`);
  const item = Object.fromEntries(Object.entries(row).filter(([key]) => !["source_hash", "source_page"].includes(key)));
  if (row.content_type === "basic_ability") individualidadesOfficialAbilitySchema.parse(item);
  else if (row.content_type === "modification") {
    individualidadesContentDefinitionSchema.parse(row.definition);
    if (row.system_id !== "individualidades" || row.origin !== "OFFICIAL" || !Number.isInteger(row.version) || row.version < 1) throw new Error(`Invalid modification item ${row.id}`);
  } else individualidadesCatalogItemSchema.parse(item);
}
if (rows.length !== 319) throw new Error("Unexpected total official content count");

const quote = value => `'${String(value).replaceAll("'", "''")}'`;
const values = rows.map(row => `(${quote(row.id)}::uuid,${quote(JSON.stringify(row.definition))}::jsonb,${quote(pdfHash)},${row.source_page})`).join(",\n  ");
const sql = `-- RQ-027 reviewed official Individualidades content for V0.9.
-- Updates definitions in place to preserve official IDs and existing sheet/template references.
-- Does not modify custom entries, snapshots, sheets, revisions, or administrative publication receipts.
do $$
declare refreshed integer;
begin
  with source(id, definition, source_hash, source_page) as (values
  ${values}
  ), changed as (
    update content_private.items as current
       set definition = source.definition,
           source_hash = source.source_hash,
           source_page = source.source_page,
           version = current.version + 1,
           updated_at = now()
      from source
     where current.id = source.id
       and current.system_id = 'individualidades'
       and current.owner_id is null
       and (current.definition is distinct from source.definition
         or current.source_hash is distinct from source.source_hash
         or current.source_page is distinct from source.source_page)
    returning current.id
  )
  select count(*) into refreshed from changed;
  if refreshed not in (0, ${rows.length}) then
    raise exception 'RQ-027 expected 0 or ${rows.length} official content rows, updated %', refreshed;
  end if;
end $$;
`;
writeFileSync(target, sql, "utf8");
console.log(`Validated ${rows.length} official V0.9 definitions (${pdfHash}) and wrote ${target}.`);
