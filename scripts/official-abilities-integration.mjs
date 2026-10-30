import assert from "node:assert/strict";
import { fixtureSql } from "./rq005-local-fixture.mjs";
import { individualidadesEditableSheetSchema, individualidadesOfficialAbilitySchema } from "../packages/contracts/src/systems/individualidades/index.ts";
const sql=value=>"'"+String(value).replaceAll("'","''")+"'";

export async function testOfficialAbilities({ owner, other, publisher, versionId, anonymous, service }) {
  fixtureSql(`select app_private.operator_set_system_admin(${sql(publisher.id)},true,'RQ008 fixture','individualidades-site',${sql('GRANT SYSTEM ADMIN TO '+publisher.id)});`);
  const list=await publisher.client.rpc("list_individualidades_official_abilities"); assert.ifError(list.error);
  const items=list.data.map(item=>individualidadesOfficialAbilitySchema.parse(item)); assert.equal(items.length,99); assert.equal(items.filter(i=>i.content_type==="basic_ability").length,18);
  const noSheets=await publisher.client.rpc("list_my_sheets");assert.ifError(noSheets.error);assert.equal(noSheets.data.length,0);
  assert.equal(fixtureSql(`select count(*) from sheet_private.sheet_members where user_id=${sql(publisher.id)}`),"0");
  const chosen=items.find(i=>i.definition.name==="GOLPES DE PRESSÃO");
  const basic=items.find(i=>i.content_type==="basic_ability"&&i.definition.name==="Fundamentos Ofensivos");
  async function sheet(name) { const created=await owner.client.rpc("create_sheet_from_template",{command_id:crypto.randomUUID(),template_version_id:versionId,name}); assert.ifError(created.error); const id=created.data.sheetId;
    let revision=0;
    const save=async changes=>{const result=await owner.client.rpc("save_individualidades_sheet",{sheet_id:id,expected_revision:revision,command_id:crypto.randomUUID(),changes});assert.ifError(result.error);revision=result.data.revision;return result.data;};
    await save({values:{specialization:"ofensiva",focus:"vanguarda"}});
    const state=await save({catalog:{item_id:chosen.id,instance_id:crypto.randomUUID(),points:0,source:"",duration:""}});
    await save({collection:"chosen_abilities",record:{...state.chosen_abilities[0],remaining_uses:3}});
    return {id,save};
  }
  const first=await sheet("RQ008 propagation A"),second=await sheet("RQ008 propagation B");
  fixtureSql(`insert into sheet_private.sheet_members values(${sql(second.id)},${sql(other.id)},'VIEWER');`);
  assert.equal((await publisher.client.rpc("read_sheet",{sheet_id:first.id})).error?.code,"42501","catalog Admin has no implicit Sheet access");
  const custom=await owner.client.rpc("create_individualidades_content",{sheet_id:first.id,command_id:crypto.randomUUID(),content_type:"ability",definition:{...chosen.definition,name:"Snapshot privado RQ008"}});assert.ifError(custom.error);
  const adminView=await publisher.client.rpc("list_individualidades_official_abilities");assert.ifError(adminView.error);assert.ok(!adminView.data.some(item=>item.id===custom.data.id));
  await first.save({catalog:{item_id:custom.data.id,instance_id:crypto.randomUUID(),points:0,source:"",duration:""}});
  const body={content_id:chosen.id,expected_version:chosen.version,command_id:crypto.randomUUID(),definition:{...chosen.definition,description:"Definição oficial publicada pelo Admin RQ008."}};
  for(const client of [owner.client,other.client,anonymous,service]) { assert.ok((await client.rpc("publish_individualidades_official_ability",body)).error); assert.ok((await client.rpc("list_individualidades_official_abilities")).error); }
  const forged=await other.client.auth.updateUser({data:{is_system_admin:true}});assert.ifError(forged.error);
  assert.equal((await other.client.rpc("publish_individualidades_official_ability",body)).error?.code,"42501");
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",{...body,content_id:custom.data.id})).error?.code,"42501","System Admin cannot mutate private library content");
  const publications=await Promise.all(Array.from({length:6},()=>publisher.client.rpc("publish_individualidades_official_ability",body)));
  for(const response of publications){assert.ifError(response.error);assert.equal(response.data.version,chosen.version+1);}
  assert.equal(fixtureSql(`select count(*) from content_private.publication_commands where content_id=${sql(chosen.id)}`),"1");
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",{...body,command_id:crypto.randomUUID()})).error?.code,"40001");
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",{...body,definition:{...body.definition,name:"Different payload"}})).error?.code,"23505");
  const read=async(client,id)=>{const response=await client.rpc("read_individualidades_sheet",{sheet_id:id});assert.ifError(response.error);return individualidadesEditableSheetSchema.parse(response.data);};
  for(const [client,id]of [[owner.client,first.id],[other.client,second.id]]){const state=await read(client,id);assert.equal(state.chosen_abilities[0].description,body.definition.description);assert.equal(state.chosen_abilities[0].remaining_uses,3);}
  const privateCopy=(await read(owner.client,first.id)).chosen_abilities.find(item=>item.name==="Snapshot privado RQ008");assert.equal(privateCopy.description,chosen.definition.description);
  const publishBasic={content_id:basic.id,expected_version:basic.version,command_id:crypto.randomUUID(),definition:{...basic.definition,description:"Básica atualizada RQ008."}};
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",{...publishBasic,definition:{...basic.definition,minimum_level:3}})).error?.code,"22023");
  assert.ifError((await publisher.client.rpc("publish_individualidades_official_ability",publishBasic)).error);
  assert.equal((await read(owner.client,first.id)).basic_abilities.find(item=>item.id===basic.id).definition.description,publishBasic.definition.description);
  assert.equal((await read(other.client,second.id)).basic_abilities.find(item=>item.id===basic.id).definition.description,publishBasic.definition.description);
  fixtureSql(`select app_private.operator_set_system_admin(${sql(publisher.id)},false,'RQ008 revoke','individualidades-site',${sql('REVOKE SYSTEM ADMIN FROM '+publisher.id)});`);
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",body)).error?.code,"42501","revoked role denies successful command replay");
  assert.equal((await publisher.client.rpc("list_individualidades_official_abilities")).error?.code,"42501");
  fixtureSql(`select app_private.operator_set_system_admin(${sql(publisher.id)},true,'RQ008 restore','individualidades-site',${sql('GRANT SYSTEM ADMIN TO '+publisher.id)});`);
  fixtureSql(`select app_private.operator_authorize_email(${sql(publisher.email)},false,'RQ008 revoke allowlist','individualidades-site',${sql('REVOKE '+publisher.email)});`);
  assert.equal((await publisher.client.rpc("publish_individualidades_official_ability",body)).error?.code,"42501");
  fixtureSql(`select app_private.operator_authorize_email(${sql(publisher.email)},true,'RQ008 restore allowlist','individualidades-site',${sql('AUTHORIZE '+publisher.email)});`);
  for(const item of [chosen,basic])assert.ifError((await publisher.client.rpc("publish_individualidades_official_ability",{content_id:item.id,expected_version:item.version+1,command_id:crypto.randomUUID(),definition:item.definition})).error);
  console.log("PASS RQ008: persisted System Admin without Sheet membership; two-player propagation; basics; private snapshots; six concurrent retries; conflicts; forged roles and revocation denied");
  return {sheetId:first.id};
}
