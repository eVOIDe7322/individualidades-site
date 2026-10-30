import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fixtureSql} from './rq005-local-fixture.mjs';
import {calculateDescription} from '../packages/domain/src/systems/individualidades/index.ts';
const report=JSON.parse(readFileSync('docs/sources/rq011-ability-formatting.json','utf8'));
const structured=JSON.parse(readFileSync('docs/sources/rq013-structured-abilities.json','utf8'));
const migration=readFileSync('supabase/migrations/20261029002759_ability_calculation_formatting.sql','utf8');
const quote=value=>"'"+String(value).replaceAll("'","''")+"'";

export async function testAbilityFormatting({owner,versionId}) {
 const digest="md5(string_agg(id::text||version::text||definition::text,'|' order by id))";
 const before=fixtureSql(`select ${digest} from content_private.items;`);
 fixtureSql(migration);
 assert.equal(fixtureSql(`select ${digest} from content_private.items;`),before,'replaying editorial data migration does not change versions or definitions');
 const patch=report.patches.find(p=>p.name==='IMPACTO AMPLIFICADO');
 const edit=patch.edits[0];
 const output=fixtureSql(`begin;
 update content_private.items set definition=jsonb_set(definition,'{description}',to_jsonb('Edited independently by System Admin'::text)),version=version+1 where id=${quote(patch.id)};
 ${migration}
 select json_build_object('preserved',(select definition->>'description'='Edited independently by System Admin' from content_private.items where id=${quote(patch.id)}));
 rollback;`);
 assert.match(output,/"preserved"\s*:\s*true/,'admin edited field survives migration replay');
 const originalOutput=fixtureSql(`begin;
 update content_private.items set definition=jsonb_set(definition,'{description}',${quote(JSON.stringify(edit.before))}::jsonb) where id=${quote(patch.id)};
 ${migration}
 select json_build_object('formatted',(select definition->>'description'=${quote(edit.after)} from content_private.items where id=${quote(patch.id)}));
 rollback;`);
 assert.match(originalOutput,/"formatted"\s*:\s*true/,'original text is converted and validated');
 const created=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'RQ011 formulas'});assert.ifError(created.error);
 const sheetId=created.data.sheetId;
 const catalog=await owner.client.rpc('read_individualidades_catalog',{sheet_id:sheetId});assert.ifError(catalog.error);
 const expected=structured.patches.find(p=>p.id===patch.id)?.edits.find(e=>e.path[0]==='description')?.after??edit.after;
 const ability=catalog.data.find(item=>item.id===patch.id);assert.equal(ability.definition.description,expected);
 const saved=await owner.client.rpc('save_individualidades_sheet',{sheet_id:sheetId,expected_revision:0,command_id:crypto.randomUUID(),changes:{catalog:{item_id:ability.id,instance_id:crypto.randomUUID(),points:0,source:'',duration:''}}});assert.ifError(saved.error);
 assert.equal(saved.data.chosen_abilities[0].description,expected,'Sheet resolves the current structured official definition');
 const formula=[...edit.after.matchAll(/\{([^}]+)\}/g)][1][1];
 const v=saved.data.values;
 assert.equal(calculateDescription(formula,{FOR:v.strength,VEL:v.speed,INT:v.intelligence,CAR:v.charisma,CON:v.constitution,TEC:v.technique,POD:v.power,PROF:2,NVL:1}).result,13,'persisted expression evaluates using the current Sheet');
 console.log('PASS RQ011: guarded migration replay, admin edits preserved, official formulas acquired and evaluated through the Data API');
}
