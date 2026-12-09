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
select is(individualidades_private.evaluate_formula('{AUTO + −(PROF × 2) + 1,5}',5,'{"PROF":2}',false),2.5::double precision,'formula keeps decimal, unary and parenthesized arithmetic');
select is(individualidades_private.evaluate_formula('{2 3}',0,'{}',false),null::double precision,'formula rejects adjacent operands separated by a space');
select is(individualidades_private.evaluate_formula('{(-2,5)}',0,'{}',true),-3::double precision,'final rounding floors negative results');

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

select is(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->>'revision','0','editable view starts at revision zero');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,0,'60000000-0000-4000-8000-000000000001','{"values":{"campaign":"Nova campanha","strength":5,"health_current":12,"experience":1200}}')$q$,'Owner saves real fields');
select is(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->'values'->>'campaign','Nova campanha','saved campaign is returned');
select is(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->>'revision','1','revision increments once');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,0,'60000000-0000-4000-8000-000000000001','{"values":{"campaign":"Nova campanha","strength":5,"health_current":12,"experience":1200}}')$q$,'retry is idempotent');
select is(jsonb_array_length(public.read_sheet_history(current_setting('rq005.sheet')::uuid)),1,'retry does not duplicate history');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,0,gen_random_uuid(),'{"values":{"campaign":"stale"}}')$q$,'40001',null,'stale revisions cannot overwrite');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,1,gen_random_uuid(),'{"values":{"owner_id":"forged"}}')$q$,'22023',null,'forged authority field is rejected');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,1,gen_random_uuid(),'{"values":{"experience":"1500"}}')$q$,'22023',null,'numeric strings are rejected');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,1,gen_random_uuid(),'{"values":{"experience":-1}}')$q$,'23514',null,'negative XP is rejected');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,1,gen_random_uuid(),'{"values":{"focus":"vanguarda"}}')$q$,'23514',null,'focus cannot exist without a specialization');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,1,gen_random_uuid(),'{"skill":{"id":"acrobatics","trained":true,"others":-2}}')$q$,'skill training and signed modifier persist');
select is(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->>'revision','2','failed transactions did not increment revision');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,2,gen_random_uuid(),'{"values":{"constitution":3}}')$q$,'permanent maximum increases preserve damage');
select is(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->'values'->>'health_current','20','health increases only by the permanent maximum difference');
reset role;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000002',true);
set local role authenticated;
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,3,gen_random_uuid(),'{"values":{"campaign":"intrusion"}}')$q$,'42501',null,'other user cannot edit');
select throws_ok($q$select public.read_sheet_history(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'other user cannot read history');
reset role;
insert into sheet_private.sheet_members values(current_setting('rq005.sheet')::uuid,'10000000-0000-4000-8000-000000000002','VIEWER');
set local role authenticated;
select lives_ok($q$select public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)$q$,'Viewer can read');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,3,gen_random_uuid(),'{"values":{"campaign":"viewer write"}}')$q$,'42501',null,'Viewer cannot edit');
select throws_ok($q$select public.read_sheet_history(current_setting('rq005.sheet')::uuid)$q$,'42501',null,'Viewer cannot read history');
reset role;
update sheet_private.sheet_members set role='EDITOR' where user_id='10000000-0000-4000-8000-000000000002';
set local role authenticated;
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,3,gen_random_uuid(),'{"values":{"notes":"Editor wrote this"}}')$q$,'Editor can save');
select is(jsonb_array_length(public.read_sheet_history(current_setting('rq005.sheet')::uuid)),4,'Editor can consult history');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,4,gen_random_uuid(),'{"values":{"stamina_current":3,"bonus_stamina":1}}')$q$,'Editor records a stamina current value and fixed bonus');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,5,'60000000-0000-4000-8000-000000000029',
  '{"calculation_formulas":[{"key":"bonuses.health","formula":"{(NVL + FOR) / 2}"},{"key":"bonuses.stamina","formula":"{CON / 2}"},{"key":"bonuses.movement","formula":"{AUTO + 1,5 × VEL}"}]}')$q$,'Editor saves the choice bonus formulas');
select is((public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)#>>'{values,health_current}')::numeric,24::numeric,'PV rises by the formula bonus');
select is((public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)#>>'{values,stamina_current}')::numeric,4::numeric,'PE includes the fraction before rounding the maximum');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,5,'60000000-0000-4000-8000-000000000029',
  '{"calculation_formulas":[{"key":"bonuses.health","formula":"{(NVL + FOR) / 2}"},{"key":"bonuses.stamina","formula":"{CON / 2}"},{"key":"bonuses.movement","formula":"{AUTO + 1,5 × VEL}"}]}')$q$,'Formula retry is idempotent');
select is((public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)#>>'{values,stamina_current}')::numeric,4::numeric,'Retry applies the maximum delta once');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,6,gen_random_uuid(),'{"values":{"constitution":5}}')$q$,'Constitution changes a stamina formula');
select is((public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)#>>'{values,stamina_current}')::numeric,6::numeric,'PE current follows its recomputed maximum');
select lives_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,7,gen_random_uuid(),'{"values":{"bonus_health":6}}')$q$,'A fixed value replaces a formula');
select is(jsonb_array_length(public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)->'calculation_formulas'),2,'The other formulas remain saved');
select is((public.read_individualidades_sheet(current_setting('rq005.sheet')::uuid)#>>'{values,health_current}')::numeric,34::numeric,'Only the difference from the old formula is added to PV');
select throws_ok($q$select public.save_individualidades_sheet(current_setting('rq005.sheet')::uuid,8,gen_random_uuid(),
  '{"calculation_formulas":[{"key":"bonuses.health","formula":"{1 / (PROF - 3)}"}]}')$q$,
  '22023','Invalid bonus formula.','A formula with division by zero is rejected');
reset role;
select ok(not has_function_privilege('anon','public.save_individualidades_sheet(uuid,bigint,uuid,jsonb)','EXECUTE'),'anon cannot call save');
select ok(not has_function_privilege('service_role','public.save_individualidades_sheet(uuid,bigint,uuid,jsonb)','EXECUTE'),'service role is not a browser write path');
select ok(not has_table_privilege('authenticated','individualidades_private.character_sheets','UPDATE'),'client cannot bypass the revision command');
select ok(not has_schema_privilege('sheet_api','individualidades_private','CREATE'),'runtime cannot create module objects');
select * from finish();rollback;
