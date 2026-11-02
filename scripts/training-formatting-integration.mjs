import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fixtureSql} from './rq005-local-fixture.mjs';
const manifest=JSON.parse(readFileSync('docs/sources/rq012-training-formatting.json','utf8'));
const migration=readFileSync('supabase/migrations/20261029034125_training_calculation_formatting.sql','utf8');
const quote=value=>"'"+String(value).replaceAll("'","''")+"'";
export async function testTrainingFormatting({owner,versionId}) {
 const digest="md5(string_agg(id::text||version::text||definition::text,'|' order by id))";
 const before=fixtureSql(`select ${digest} from content_private.items;`);fixtureSql(migration);
 assert.equal(fixtureSql(`select ${digest} from content_private.items;`),before,'replay is idempotent');
 const patch=manifest.patches.find(p=>p.name==='Vitalidade Exponencial');
 const preserved=fixtureSql(`begin; update content_private.items set definition=jsonb_set(definition,'{description}',to_jsonb('Independent edit'::text)) where id=${quote(patch.id)}; ${migration} select json_build_object('preserved',(select definition->>'description'='Independent edit' from content_private.items where id=${quote(patch.id)})); rollback;`);
 assert.match(preserved,/"preserved"\s*:\s*true/);
 const created=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'RQ012 training formulas'});assert.ifError(created.error);
 const currentDescription=fixtureSql(`select definition->>'description' from content_private.items where id=${quote(patch.id)};`);
 const saved=await owner.client.rpc('save_individualidades_sheet',{sheet_id:created.data.sheetId,expected_revision:0,command_id:crypto.randomUUID(),changes:{catalog:{item_id:patch.id,instance_id:crypto.randomUUID(),points:10,source:'',duration:''}}});assert.ifError(saved.error);
 assert.equal(saved.data.training_entries[0].points,10);
 assert.equal(saved.data.content.find(i=>i.content_type==='training').definition.description,currentDescription,'acquisition uses the current official catalog definition');
 const updated=await owner.client.rpc('save_individualidades_sheet',{sheet_id:created.data.sheetId,expected_revision:saved.data.revision,command_id:crypto.randomUUID(),changes:{values:{experience:1200}}});assert.ifError(updated.error);
 assert.equal(updated.data.training_entries[0].points,10,'XP does not change recorded PT');
 console.log('PASS RQ012: training migration replay, admin-edit guard, formula acquisition and recorded PT preserved');
}
