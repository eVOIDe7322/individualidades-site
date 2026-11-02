import assert from 'node:assert/strict';
import {fixtureSql} from './rq005-local-fixture.mjs';
import {individualidadesEditableSheetSchema} from '../packages/contracts/src/systems/individualidades/index.ts';
const quote=s=>"'"+s.replaceAll("'","''")+"'";
export async function testTechniqueModifications({owner,other,versionId}){
 const created=await owner.client.rpc('create_sheet_from_template',{command_id:crypto.randomUUID(),template_version_id:versionId,name:'MD01 persisted fixture'});assert.ifError(created.error);const sheetId=created.data.sheetId;
 const catalog=await owner.client.rpc('read_individualidades_catalog',{sheet_id:sheetId});assert.ifError(catalog.error);const mods=catalog.data.filter(i=>i.content_type==='modification');assert.equal(mods.length,24);
 const definition={name:'Privada MD01',description:'Efeito privado da mesa.',repeatable:false,default_quantity:1,category:'Menor',requirements:'',reference:'Mesa',minimum_level:1,specialization:null,focus:null,weight:null,cost:1,details:{}};
 const customRequest={sheet_id:sheetId,command_id:crypto.randomUUID(),content_type:'modification',definition};
 const custom=await owner.client.rpc('create_individualidades_content',customRequest);assert.ifError(custom.error);assert.deepEqual((await owner.client.rpc('create_individualidades_content',customRequest)).data,custom.data);
 assert.equal((await owner.client.rpc('create_individualidades_content',{...customRequest,command_id:crypto.randomUUID(),definition:{...definition,cost:99}})).error?.code,'22023');
 const conf={forms:[],precision:null,effect:'',action:'',trigger:'',timing:'',duration:'',target:''};
 const selected=i=>({id:crypto.randomUUID(),catalog_id:i.origin==='OFFICIAL'?i.id:null,origin:i.origin,version:i.version,name:i.definition.name,description:i.definition.description,category:i.definition.category,cost:i.definition.cost,quality_id:null,discount:0,quality_reason:'',config:{...conf}});
 const reach=selected(mods.find(m=>m.definition.name==='Alcance ampliado'));const area=selected(mods.find(m=>m.definition.name==='Área'));area.config.forms=['Raio','Cone'];
 const record={id:crypto.randomUUID(),name:'Persistida MD01',description:'Texto preservado',grade:'G3',action:'Padrão',range:'9 m',area:'6 m',targets:'Um alvo',archetype:'Disparo',effect_attribute:'Poder',requirements:'Mãos livres',duration:'Instantânea',closure:'',payment:'Por uso',cost:2,recharge:'Sem recarga',trigger:'',timing:'',resistance:'Reflexos',construction_review:'Legado preservado',construction:{version:1,extras:[],modifications:[reach,area]}};
 const req={sheet_id:sheetId,expected_revision:0,command_id:crypto.randomUUID(),changes:{collection:'techniques',record}};
 const saved=await owner.client.rpc('save_individualidades_sheet',req);assert.ifError(saved.error);assert.deepEqual((await owner.client.rpc('save_individualidades_sheet',req)).data,saved.data);
 let state=individualidadesEditableSheetSchema.parse(saved.data);assert.equal(state.techniques[0].range,'9 m');assert.deepEqual(state.techniques[0].construction.modifications,[reach,area]);assert.equal(state.training_entries.length,0);assert.equal(state.values.training_points_received,25);
 fixtureSql(`update content_private.items set definition=jsonb_set(definition,'{description}',to_jsonb('Referência oficial atualizada na fixture.'::text)),version=version+1 where id=${quote(reach.catalog_id)};`);
 const live=await owner.client.rpc('read_individualidades_sheet',{sheet_id:sheetId});assert.ifError(live.error);assert.equal(live.data.techniques[0].construction.modifications[0].description,'Referência oficial atualizada na fixture.');assert.equal(live.data.techniques[0].construction.modifications[0].version,2);assert.equal(live.data.techniques[0].range,'9 m');assert.deepEqual(live.data.techniques[0].construction.modifications[1].config.forms,['Raio','Cone']);
 const invalid=await owner.client.rpc('save_individualidades_sheet',{...req,expected_revision:state.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:{...record,construction:{...record.construction,modifications:[...record.construction.modifications,selected(custom.data)]}}}});assert.equal(invalid.error?.code,'22023');
 record.construction.modifications=[area,selected(custom.data)];
 const next=await owner.client.rpc('save_individualidades_sheet',{...req,expected_revision:state.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record}});assert.ifError(next.error);
 fixtureSql(`insert into sheet_private.sheet_members(sheet_id,user_id,role) values(${quote(sheetId)},${quote(other.id)},'EDITOR');`);
 const otherCatalog=await other.client.rpc('read_individualidades_catalog',{sheet_id:sheetId});assert.ifError(otherCatalog.error);assert.equal(otherCatalog.data.some(i=>i.id===custom.data.id),false);
 const otherRead=await other.client.rpc('read_individualidades_sheet',{sheet_id:sheetId});assert.ifError(otherRead.error);assert.ok(JSON.stringify(otherRead.data).includes('Efeito privado da mesa.'));assert.ok(!JSON.stringify(otherRead.data).includes(custom.data.id));
 const history=await other.client.rpc('read_sheet_history',{sheet_id:sheetId});assert.ifError(history.error);assert.ok(!JSON.stringify(history.data).includes(custom.data.id));
 state=individualidadesEditableSheetSchema.parse(otherRead.data);const r=state.techniques[0];r.name='Editada sem acesso à biblioteca';
 const edited=await other.client.rpc('save_individualidades_sheet',{...req,expected_revision:state.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:r}});assert.ifError(edited.error);
 // An old client omitting the new field must not erase existing construction.
 const oldRecord={...r,name:'Cliente antigo'};delete oldRecord.construction;
 const legacy=await other.client.rpc('save_individualidades_sheet',{...req,expected_revision:edited.data.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:oldRecord}});assert.ifError(legacy.error);assert.deepEqual(legacy.data.techniques[0].construction,r.construction);
 const forged={...r,construction:{...r.construction,modifications:[{...reach,catalog_id:custom.data.id}]}};
 assert.equal((await other.client.rpc('save_individualidades_sheet',{...req,expected_revision:legacy.data.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:forged}})).error?.code,'22023');
 fixtureSql(`update sheet_private.sheet_members set role='VIEWER' where sheet_id=${quote(sheetId)} and user_id=${quote(other.id)};`);
 assert.equal((await other.client.rpc('save_individualidades_sheet',{...req,expected_revision:legacy.data.revision,command_id:crypto.randomUUID(),changes:{collection:'techniques',record:r}})).error?.code,'42501');
 console.log('PASS RQ014: 24 references, class/cost guards, atomic persistence/retry, legacy preservation, negative-capacity rejection, private snapshot and Viewer denial');
}
