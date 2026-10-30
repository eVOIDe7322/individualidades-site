import assert from "node:assert/strict";
import test from "node:test";
import { readFileSync } from "node:fs";
import { individualidadesCatalogItemSchema, individualidadesContentDefinitionSchema, individualidadesSheetChangeSchema } from "../packages/contracts/src/systems/individualidades/index.ts";
const catalog = JSON.parse(readFileSync(new URL("../docs/sources/rq007-individualidades-catalog.json",import.meta.url),"utf8"));
test("current book catalog has the complete closed talent and specialization sets",()=>{
  const items=catalog.items.map(item=>individualidadesCatalogItemSchema.parse(Object.fromEntries(Object.entries(item).filter(([key])=>!["source_hash","source_page"].includes(key)))));
  assert.equal(items.length,277); assert.equal(new Set(items.map(item=>item.id)).size,277);
  assert.equal(items.filter(item=>item.content_type==="talent").length,75);
  for(const specialization of ["ofensiva","tatica","suporte"]){const abilities=items.filter(item=>item.content_type==="ability"&&item.definition.specialization===specialization);assert.equal(abilities.length,27);assert.equal(abilities.filter(item=>item.definition.focus===null).length,18);assert.deepEqual([...new Set(abilities.map(item=>item.definition.minimum_level))].sort((a,b)=>a-b),[2,6,10]);}
  assert.equal(items.find(item=>item.definition.name==="Munição de Borracha").definition.weight,null);
  assert.equal(items.find(item=>item.definition.name==="Mochila").definition.weight,0,"a real zero weight remains distinct from an unknown weight");
});
test("module definitions and selections reject authority and unbounded or invalid values",()=>{
  const definition=catalog.items[0].definition;
  for(const change of [{owner_id:"forged"},{weight:-1},{minimum_level:13},{cost:1.5},{details:{unknown:"value"}},{default_quantity:-1}])assert.equal(individualidadesContentDefinitionSchema.safeParse({...definition,...change}).success,false);
  assert.equal(individualidadesCatalogItemSchema.safeParse({...catalog.items[0],system_id:"other-rpg"}).success,false);
  const catalogSelection={item_id:catalog.items[0].id,instance_id:crypto.randomUUID(),points:0,source:"",duration:""};
  assert.equal(individualidadesSheetChangeSchema.safeParse({catalog:catalogSelection}).success,true);
  assert.equal(individualidadesSheetChangeSchema.safeParse({catalog:{...catalogSelection,requirements_confirmed:false}}).success,true);
  assert.equal(individualidadesSheetChangeSchema.safeParse({catalog:{...catalogSelection,owner_id:crypto.randomUUID()}}).success,false);
});
