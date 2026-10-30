import assert from "node:assert/strict";
import test from "node:test";
import{readFileSync}from"node:fs";
import{individualidadesOfficialAbilityPublishSchema}from"../packages/contracts/src/systems/individualidades/index.ts";
const source=JSON.parse(readFileSync(new URL('../docs/sources/rq008-basic-ability-seed-2026-10-28.json',import.meta.url),'utf8'));
const command={content_id:source.items[0].id,expected_version:1,command_id:crypto.randomUUID(),definition:source.items[0].definition};
test('official publication contract does not accept forged authority or client-selected versions',()=>{
  assert.equal(individualidadesOfficialAbilityPublishSchema.safeParse(command).success,true);
  for(const extra of [{author_id:crypto.randomUUID()},{is_system_admin:true},{system_id:'other'},{version:99},{expected_version:0}])assert.equal(individualidadesOfficialAbilityPublishSchema.safeParse({...command,...extra}).success,false);
});
test('all seeded basics preserve the six reviewed progression levels per specialization',()=>{
  assert.equal(source.items.length,18);
  for(const specialization of ['ofensiva','tatica','suporte'])assert.deepEqual(source.items.filter(item=>item.definition.specialization===specialization).map(item=>item.definition.minimum_level),[1,3,5,7,9,12]);
});
