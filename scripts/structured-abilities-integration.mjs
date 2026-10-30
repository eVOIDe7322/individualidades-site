import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fixtureSql} from './rq005-local-fixture.mjs';
const manifest=JSON.parse(readFileSync('docs/sources/rq013-structured-abilities.json','utf8'));
const migration=readFileSync('supabase/migrations/20261029224700_structured_ability_text.sql','utf8');
const quote=value=>"'"+String(value).replaceAll("'","''")+"'";
export async function testStructuredAbilities({owner,versionId}) {
 const digest="md5(string_agg(id::text||version::text||definition::text,'|' order by id))";
 const before=fixtureSql(`select ${digest} from content_private.items;`);fixtureSql(migration);assert.equal(fixtureSql(`select ${digest} from content_private.items;`),before);
 const patch=manifest.patches.find(p=>p.name==='AURA INTIMIDADORA'),desc=patch.edits.find(e=>e.path[0]==='description');
 const guard=fixtureSql(`begin;
 update content_private.items set definition=jsonb_set(jsonb_set(definition,'{description}',${quote(JSON.stringify(desc.before))}::jsonb),'{details,activation}',to_jsonb('Independent admin action'::text),true) where id=${quote(patch.id)};
 ${migration}
 select json_build_object('descriptionPreserved',(select definition->>'description'=${quote(desc.before)} from content_private.items where id=${quote(patch.id)}),'actionPreserved',(select definition#>>'{details,activation}'='Independent admin action' from content_private.items where id=${quote(patch.id)}));rollback;`);
 assert.match(guard,/"descriptionPreserved"\s*:\s*true/);assert.match(guard,/"actionPreserved"\s*:\s*true/);
 const created=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'RQ013 structured abilities'});assert.ifError(created.error);
 const response=await owner.client.rpc('save_individualidades_sheet',{sheet_id:created.data.sheetId,expected_revision:0,command_id:crypto.randomUUID(),changes:{catalog:{item_id:patch.id,instance_id:crypto.randomUUID(),points:0,source:'',duration:''}}});assert.ifError(response.error);
 const talent=response.data.content.find(i=>i.content_type==='talent');assert.equal(talent.definition.description,desc.after);assert.equal(talent.definition.details.activation,'Ação bônus.');assert.equal(talent.definition.details.frequency,'{PROF} por Descanso Longo.');
 assert.equal(response.data.talents[0].description,desc.after);
 console.log('PASS RQ013: structured fields through Data API, coherent admin-edit guard and idempotent migration replay');
}
