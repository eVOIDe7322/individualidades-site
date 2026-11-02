import assert from 'node:assert/strict';
import {fixtureSql} from './rq005-local-fixture.mjs';
import {createTechniqueConfiguration,individualidadesEditableSheetSchema} from '../packages/contracts/src/systems/individualidades/index.ts';
const quote=s=>"'"+s.replaceAll("'","''")+"'";
export async function testTechniqueEditor({owner,other,versionId}) {
 const created=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'MD02 persisted fixture'});assert.ifError(created.error);const sheetId=created.data.sheetId;
 const record={id:crypto.randomUUID(),name:'Chama MD02',description:'Narrativa',grade:'G3',archetype:'Disparo',effect_attribute:'Poder',action:'Padrão',range:'',area:'',targets:'Uma criatura',duration:'Instantânea',resistance:'Reflexos',recharge:'',cost:2,payment:'Consumo',trigger:'',timing:'',closure:'',requirements:'',construction_review:'',construction:null,configuration:{...createTechniqueConfiguration(),application:'damage',range_mode:'distance',resolution:'attack',target_kind:'creature',duration_kind:'instant',payment_kind:'consumption',damage_type:'Fogo'}};
 const req={sheet_id:sheetId,expected_revision:0,command_id:crypto.randomUUID(),changes:{collection:'techniques',record}};
 const saved=await owner.client.rpc('save_individualidades_sheet',req);assert.ifError(saved.error);assert.deepEqual((await owner.client.rpc('save_individualidades_sheet',req)).data,saved.data);
 const state=individualidadesEditableSheetSchema.parse(saved.data);assert.deepEqual(state.techniques[0].configuration,record.configuration);assert.equal(state.training_entries.length,0);assert.equal(state.values.training_points_received,25);
 const reloaded=await owner.client.rpc('read_individualidades_sheet',{sheet_id:sheetId});assert.ifError(reloaded.error);assert.deepEqual(reloaded.data.techniques[0].configuration,record.configuration);
 const legacy={...record,name:'Cliente antigo preserva MD02'};delete legacy.configuration;
 const updated=await owner.client.rpc('save_individualidades_sheet',{...req,expected_revision:1,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:legacy}});assert.ifError(updated.error);assert.deepEqual(updated.data.techniques[0].configuration,record.configuration);
 const foreignSheet=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'MD02 separate inventory'});assert.ifError(foreignSheet.error);
 const foreignItem=crypto.randomUUID();fixtureSql(`insert into individualidades_private.equipment(sheet_id,id,name) values(${quote(foreignSheet.data.sheetId)},${quote(foreignItem)},'Arma em outra ficha');`);
 for(const config of [{...record.configuration,role:'OWNER'},{...record.configuration,attack_item_id:crypto.randomUUID()},{...record.configuration,attack_item_id:foreignItem},{...record.configuration,efficiency:1}])assert.equal((await owner.client.rpc('save_individualidades_sheet',{...req,expected_revision:2,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:{...record,configuration:config}}})).error?.code,'22023');
 fixtureSql(`insert into sheet_private.sheet_members(sheet_id,user_id,role) values(${quote(sheetId)},${quote(other.id)},'VIEWER');`);
 assert.equal((await other.client.rpc('save_individualidades_sheet',{...req,expected_revision:2,command_id:crypto.randomUUID()})).error?.code,'42501');
 const history=await owner.client.rpc('read_sheet_history',{sheet_id:sheetId});assert.ifError(history.error);assert.ok(JSON.stringify(history.data).includes('configuration'));
 console.log('PASS RQ015: typed configuration persisted, reloaded, revisioned, idempotent; older clients preserve it; unknown authority/items and Viewer writes denied; PT unchanged');
}
