begin;
create extension if not exists pgtap with schema extensions;
select no_plan();
select is((select count(*)::integer from content_private.items where content_type='modification' and owner_id is null),24,'all existing modification references available');
create temporary table technique_payload as select jsonb_build_object('version',1,'extras','[]'::jsonb,'modifications',jsonb_build_array(jsonb_build_object(
 'id','11111111-1111-4111-8111-111111111111','catalog_id',id,'origin','OFFICIAL','version',version,
 'name',definition->>'name','description',definition->>'description','category',definition->>'category','cost',definition->'cost',
 'quality_id',null,'discount',0,'quality_reason','','config',jsonb_build_object('forms','[]'::jsonb,'precision',null,'effect','','action','','trigger','','timing','','duration','','target','')))) as payload
from content_private.items where content_type='modification' and owner_id is null and definition->>'name'='Alcance ampliado';
select ok(individualidades_private.validate_technique_construction(payload),'closed construction payload is accepted') from technique_payload;
select ok(individualidades_private.validate_technique_construction(null),'legacy NULL construction remains valid');
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications,0,cost}','2')),'class cannot be assigned a free cost') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications,0,bonus}','10')),'unbounded bonus field is rejected') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications,0,origin}','"CUSTOM"')),'custom snapshot cannot keep a private library identifier') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications,0,discount}','1')),'discount requires explicit source and reason') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications}',(payload->'modifications')||(payload->'modifications'))),'duplicate instance IDs cannot be saved') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{modifications,0,config,forms}','["Raio","Raio"]')),'shape choices cannot duplicate a form') from technique_payload;
select ok(not individualidades_private.validate_technique_construction(jsonb_set(payload,'{extras}','[{"kind":"limitation","source":"Origem","spaces":4}]')),'limitation class grants at most its three existing spaces') from technique_payload;
select ok(not has_function_privilege('authenticated','individualidades_private.validate_technique_sources(uuid,jsonb,text)','execute'),'module validator is not a public operation');
select ok(not has_schema_privilege('sheet_api','individualidades_private','create'),'ownership-transfer CREATE privilege is removed');
select * from finish();
rollback;
