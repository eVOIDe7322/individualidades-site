begin;
create extension if not exists pgtap with schema extensions;
select no_plan();

select ok(not (select rolcanlogin or rolbypassrls from pg_roles where rolname='sheet_api'),'function owner cannot log in or bypass RLS');
select ok(not pg_has_role('authenticated','sheet_api','MEMBER'),'application users cannot assume the function owner');
select ok(not has_schema_privilege('sheet_api','sheet_private','CREATE'),'runtime role cannot create objects');
select ok(not has_function_privilege('anon','public.create_sheet_from_template(uuid,uuid,text)','EXECUTE'),'anon cannot execute creation');
select ok(not has_function_privilege('service_role','public.create_sheet_from_template(uuid,uuid,text)','EXECUTE'),'service role is not a browser creation path');
select ok(not has_table_privilege('authenticated','sheet_private.sheets','INSERT'),'browser cannot create partial metadata');
select ok(not has_table_privilege('authenticated','sheet_private.sheet_members','INSERT'),'browser cannot grant itself membership');
select ok(not has_table_privilege('authenticated','individualidades_private.initial_characters','SELECT'),'private state is accessed only through scoped RPC');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid='sheet_private.sheets'::regclass),'Sheet has forced RLS');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid='individualidades_private.initial_characters'::regclass),'module state has forced RLS');
select is(sheet_private.name_length_utf16(repeat('😀',80)),160,'UTF-16 limit agrees with JavaScript for astral characters');
select is(sheet_private.normalize_sheet_name(chr(160)||chr(9)||'Ágata  Ren'||chr(65279)),'Ágata  Ren','normalization agrees with ECMAScript whitespace without changing internal spaces');

select app_private.operator_authorize_email('rq005-a@example.test',true,'Sheet test','individualidades-site','AUTHORIZE rq005-a@example.test');
select app_private.operator_authorize_email('rq005-b@example.test',true,'Sheet test','individualidades-site','AUTHORIZE rq005-b@example.test');
select app_private.operator_authorize_email('rq005-admin@example.test',true,'Sheet test','individualidades-site','AUTHORIZE rq005-admin@example.test');
insert into auth.users(id,aud,role,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at) values
('10000000-0000-4000-8000-000000000001','authenticated','authenticated','rq005-a@example.test',now(),'{"provider":"email"}','{}',now(),now()),
('10000000-0000-4000-8000-000000000002','authenticated','authenticated','rq005-b@example.test',now(),'{"provider":"email"}','{}',now(),now()),
('10000000-0000-4000-8000-000000000003','authenticated','authenticated','rq005-admin@example.test',now(),'{"provider":"email"}','{}',now(),now());
select app_private.operator_set_system_admin('10000000-0000-4000-8000-000000000003',true,'Sheet test','individualidades-site','GRANT SYSTEM ADMIN TO 10000000-0000-4000-8000-000000000003');
insert into sheet_private.rpg_systems values('individualidades','Individualidades'),('fixture-other','Other fixture') on conflict(id) do nothing;
insert into sheet_private.templates(id,system_id,author_user_id,name) values
('20000000-0000-4000-8000-000000000001','individualidades','10000000-0000-4000-8000-000000000001','Blank character'),
('20000000-0000-4000-8000-000000000002','individualidades','10000000-0000-4000-8000-000000000002','Private template');
insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,definition_key,format_version,source_hash,published_at) values
('30000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','individualidades','10000000-0000-4000-8000-000000000001','1','blank-character-v1',1,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',now()),
('30000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000002','individualidades','10000000-0000-4000-8000-000000000002','1','blank-character-v1',1,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',now()),
('30000000-0000-4000-8000-000000000003','20000000-0000-4000-8000-000000000001','individualidades','10000000-0000-4000-8000-000000000001','unsupported','unknown',1,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',now());
insert into sheet_private.template_grants values('20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001');
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
set local role authenticated;
select is(jsonb_array_length(public.list_available_templates()),1,'catalog excludes ungranted and unsupported versions');
select set_config('rq005.sheet',(public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','  Nova ficha  ')->>'sheetId'),true);
select is(public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Nova ficha')->>'sheetId',current_setting('rq005.sheet'),'same normalized command returns the same Sheet');
select is(public.read_sheet(current_setting('rq005.sheet')::uuid)->>'memberRole','OWNER','requester is the initial Owner');
select is(public.read_individualidades_initial_sheet(current_setting('rq005.sheet')::uuid)->>'characterName','Nova ficha','module name is initialized from normalized Sheet name');
select is(public.read_individualidades_initial_sheet(current_setting('rq005.sheet')::uuid)->'experience','0'::jsonb,'initial XP is zero');
select is(public.read_individualidades_initial_sheet(current_setting('rq005.sheet')::uuid)->'attributes'->'strength','1'::jsonb,'initial attribute is structured and equals one');
select is(public.read_individualidades_initial_sheet(current_setting('rq005.sheet')::uuid)->'equipment','[]'::jsonb,'no example equipment is granted');
select is(jsonb_array_length(public.list_my_sheets()),1,'owner can list the created Sheet');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Changed')$q$,'23505',null,'same key with changed payload conflicts');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000002','No access')$q$,'42501',null,'forged private template version is denied');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000003','Unsupported')$q$,'42501',null,'unsupported initializer is denied');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000001',repeat('😀',81))$q$,'22023',null,'oversized UTF-16 name is rejected on the server');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000001',chr(160))$q$,'22023',null,'Unicode-whitespace-only name is rejected');
reset role;
select is((select count(*)::integer from sheet_private.sheets),1,'denied and replayed requests create no extra Sheets');
select is((select count(*)::integer from sheet_private.sheet_members),1,'admin and template author gain no extra membership');
select throws_ok($q$update sheet_private.template_versions set definition_key='changed' where id='30000000-0000-4000-8000-000000000001'$q$,'23514',null,'published contents are immutable');
select throws_ok($q$delete from sheet_private.template_versions where id='30000000-0000-4000-8000-000000000001'$q$,'23514',null,'published version cannot be removed even before a Sheet references it');
select throws_ok($q$insert into sheet_private.sheets(system_id,template_id,template_version_id,name,created_by) values('fixture-other','20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Cross system','10000000-0000-4000-8000-000000000001')$q$,'23503',null,'composite provenance FK rejects cross-system Sheet');

select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000002',true);
set local role authenticated;
select is(public.list_my_sheets(),'[]'::jsonb,'another user cannot list the Sheet');
select is(public.list_available_templates(),'[]'::jsonb,'author without explicit usage grant cannot use its own template');
select throws_ok($q$select public.read_sheet(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'another user cannot read metadata');
select throws_ok($q$select public.read_individualidades_initial_sheet(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'another user cannot read module data');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Nova ficha')$q$,'42501',null,'command keys cannot reveal another user result');
reset role;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000003',true);
set local role authenticated;
select is(public.list_available_templates(),'[]'::jsonb,'System Admin has no implicit usage grant');
select throws_ok($q$select public.read_sheet(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'System Admin has no implicit Sheet membership');
reset role;

create function public.rq005_fail_initial_insert() returns trigger language plpgsql as $$begin raise exception 'Synthetic failure'; end$$;
create trigger rq005_fail_initial_insert before insert on individualidades_private.initial_characters for each row execute function public.rq005_fail_initial_insert();
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
set local role authenticated;
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000001','Rollback')$q$,'P0001',null,'module insertion failure aborts the creation');
reset role;
select is((select count(*)::integer from sheet_private.sheets),1,'failed module insertion leaves no metadata');
select is((select count(*)::integer from sheet_private.creation_commands),1,'failed transaction leaves no successful command');
select is((select count(*)::integer from sheet_private.sheet_members),1,'failed transaction leaves no membership');
drop trigger rq005_fail_initial_insert on individualidades_private.initial_characters;
drop function public.rq005_fail_initial_insert();
set local role authenticated;
select lives_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000001','Rollback')$q$,'same failed command can succeed after failure is removed');
reset role;
delete from sheet_private.template_grants where template_id='20000000-0000-4000-8000-000000000001';
update sheet_private.template_versions set retired_at=now() where id='30000000-0000-4000-8000-000000000001';
set local role authenticated;
select lives_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Nova ficha')$q$,'successful retry remains an authorized read after withdrawal');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000001','New denied')$q$,'42501',null,'new command after grant revocation is denied');
reset role;
select app_private.operator_authorize_email('rq005-a@example.test',false,'Sheet test','individualidades-site','REVOKE rq005-a@example.test');
set local role authenticated;
select throws_ok($q$select public.read_sheet(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'old JWT loses Sheet access after account allowlist revocation');
select throws_ok($q$select public.create_sheet_from_template('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Nova ficha')$q$,'42501',null,'successful retry is denied after account revocation');
reset role;
select * from finish();
rollback;
