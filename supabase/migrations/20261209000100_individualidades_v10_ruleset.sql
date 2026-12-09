-- Accept V1.0 for new templates and preserve initial and template records from previous editions.
alter table individualidades_private.initial_characters
  drop constraint initial_characters_ruleset_source_hash_check,
  add constraint initial_characters_ruleset_source_hash_check
  check(ruleset_source_hash in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43'));

create or replace function sheet_composition.supports_definition(system text, format integer, definition text, source text)
returns boolean language sql immutable set search_path=''
as $$ select coalesce(system='individualidades' and format=1 and definition in ('blank-character-v1','individualidades-template-v1')
  and source in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43'),false); $$;

create or replace function individualidades_private.valid_template_definition(value jsonb) returns boolean
language plpgsql stable set search_path='' as $$
declare k text; r jsonb; begin
 if value is null or octet_length(value::text)>1048576 or not extensions.jsonb_matches_schema(individualidades_private.template_definition_schema(),value) then return false; end if;
 if value->>'rulesetSourceHash' not in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43') then return false; end if;
 foreach k in array array['skills','officialContent','qualities','defects','equipment','techniques','talents','chosenAbilities','trainingEntries','damageDefenses'] loop
   if (select count(distinct coalesce(e->>'id',e->>'instanceId')) from jsonb_array_elements(value->k)e)<>jsonb_array_length(value->k) then return false; end if;
 end loop;
 if exists(select 1 from jsonb_array_elements(value->'officialContent') e where e->>'contentType' in ('variant','personality') group by e->>'contentType' having count(*)>1) then return false; end if;
 if value#>>'{values,focus}' is not null and not (
   (value#>>'{values,specialization}'='ofensiva' and value#>>'{values,focus}' in ('vanguarda','duelista','artilheiro')) or
   (value#>>'{values,specialization}'='tatica' and value#>>'{values,focus}' in ('atirador','escaramucador','controlador')) or
   (value#>>'{values,specialization}'='suporte' and value#>>'{values,focus}' in ('guardiao','amparador','estrategista'))) then return false; end if;
 for r in select * from jsonb_array_elements(value->'officialContent') loop
   k:=case r->>'contentType' when 'talent' then 'talents' when 'ability' then 'chosenAbilities' when 'training' then 'trainingEntries' when 'equipment' then 'equipment' else null end;
   if k is not null and not exists(select 1 from jsonb_array_elements(value->k) e where e->>'id'=r->>'instanceId') then return false; end if;
 end loop;
 for r in select * from jsonb_array_elements(value->'techniques') loop
   if r#>'{configuration,reserve_active}'='true'::jsonb then return false; end if;
   if not individualidades_private.validate_technique_configuration(r->'configuration') or not individualidades_private.validate_technique_construction(r->'construction') then return false; end if;
   if exists(select 1 from jsonb_array_elements(r#>'{construction,modifications}') m where m->>'origin'='CUSTOM') then return false; end if;
 end loop;
 return true;
exception when others then return false;
end $$;

create or replace function individualidades_private.empty_template_definition() returns jsonb language sql immutable set search_path='' as $$ select '{"schemaVersion":1,"rulesetSourceHash":"8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43","values":{"campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"individuality_maximum":null,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"personality_relationship":null,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_skill":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0},"skills":[],"officialContent":[],"qualities":[],"defects":[],"equipment":[],"techniques":[],"talents":[],"chosenAbilities":[],"trainingEntries":[],"damageDefenses":[]}'::jsonb; $$;

create or replace function sheet_composition.create_template(template_name text,author_email text,command_id uuid) returns jsonb
language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); target_author uuid; t uuid:=gen_random_uuid(); v uuid:=gen_random_uuid(); rid uuid;
 normalized text:=app_private.normalize_email(author_email); fingerprint text; prior sheet_private.template_authoring_commands%rowtype; result jsonb; lock_email text; begin
 if actor is null or command_id is null or not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if template_name is null or template_name<>sheet_private.normalize_sheet_name(template_name) or sheet_private.name_length_utf16(template_name) not between 1 and 160 then raise exception 'Invalid name.' using errcode='22023'; end if;
 perform set_config('app.template_author_recovery','enabled',true);
 for lock_email in select distinct e from unnest(array[normalized,(select normalized_email from app_private.account_access where user_id=actor)])e order by e loop perform app_private.lock_email(lock_email); end loop;
 if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 perform pg_advisory_xact_lock(hashtextextended(actor::text||command_id::text,725));
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(template_name,normalized)::text,'UTF8')),'hex');
 select * into prior from sheet_private.template_authoring_commands c where c.actor_id=actor and c.command_id=create_template.command_id;
 if found then if prior.operation<>'CREATE' or prior.request_hash<>fingerprint then raise exception 'Command conflict.' using errcode='23505'; end if; return prior.result; end if;
 select a.user_id into target_author from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
 if target_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 insert into sheet_private.templates(id,system_id,author_user_id,name,created_by) values(t,'individualidades',target_author,template_name,actor);
 insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,definition_key,format_version,source_hash,source_origin,draft_command_id)
 values(v,t,'individualidades',target_author,'individualidades-template-v1',1,'8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43','COMPILED_EMPTY_INITIALIZER',command_id);
 rid:=individualidades_private.append_template_revision(v,individualidades_private.empty_template_definition());
 result:=jsonb_build_object('templateId',t,'versionId',v,'revisionId',rid);
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,'CREATE',fingerprint,result);
 return result;
end $$;

create or replace function individualidades_private.training_adjusted_values(target uuid, v jsonb) returns jsonb language plpgsql stable set search_path='' as $$
declare strength_bonus integer:=0; speed_bonus integer:=0; intelligence_bonus integer:=0; charisma_bonus integer:=0; constitution_bonus integer:=0; technique_bonus integer:=0; power_bonus integer:=0; constitution_value numeric; level integer; health_bonus numeric:=0; result jsonb:=v;
begin
 select count(*) filter(where t.attribute_increase='strength'),count(*) filter(where t.attribute_increase='speed'),count(*) filter(where t.attribute_increase='intelligence'),count(*) filter(where t.attribute_increase='charisma'),count(*) filter(where t.attribute_increase='constitution'),count(*) filter(where t.attribute_increase='technique'),count(*) filter(where t.attribute_increase='power')
 into strength_bonus,speed_bonus,intelligence_bonus,charisma_bonus,constitution_bonus,technique_bonus,power_bonus
 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='fefd2c28-952c-49cb-a06e-161b588372b0' where t.sheet_id=target;
 result:=jsonb_set(result,'{strength}',to_jsonb((v->>'strength')::numeric+strength_bonus),false);
 result:=jsonb_set(result,'{speed}',to_jsonb((v->>'speed')::numeric+speed_bonus),false);
 result:=jsonb_set(result,'{intelligence}',to_jsonb((v->>'intelligence')::numeric+intelligence_bonus),false);
 result:=jsonb_set(result,'{charisma}',to_jsonb((v->>'charisma')::numeric+charisma_bonus),false);
 result:=jsonb_set(result,'{constitution}',to_jsonb((v->>'constitution')::numeric+constitution_bonus),false);
 result:=jsonb_set(result,'{technique}',to_jsonb((v->>'technique')::numeric+technique_bonus),false);
 result:=jsonb_set(result,'{power}',to_jsonb((v->>'power')::numeric+power_bonus),false);
 constitution_value:=(result->>'constitution')::numeric;
 level:=case when (v->>'experience')::bigint>=1350000 then 12 when (v->>'experience')::bigint>=660000 then 11 when (v->>'experience')::bigint>=325500 then 10 when (v->>'experience')::bigint>=162500 then 9 when (v->>'experience')::bigint>=80000 then 8 when (v->>'experience')::bigint>=38400 then 7 when (v->>'experience')::bigint>=18300 then 6 when (v->>'experience')::bigint>=8400 then 5 when (v->>'experience')::bigint>=3750 then 4 when (v->>'experience')::bigint>=1200 then 3 when (v->>'experience')::bigint>=300 then 2 else 1 end;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='88d51171-bfe5-4795-ab50-838c41eaa68c' where t.sheet_id=target) then health_bonus:=health_bonus+constitution_value*2; end if;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='291a8d66-c333-4d92-ad90-3b459d32264d' where t.sheet_id=target) then health_bonus:=health_bonus+level*3; end if;
 result:=jsonb_set(result,'{bonus_health}',to_jsonb(coalesce((v->>'bonus_health')::numeric,0)+health_bonus),false);
 return jsonb_set(result, '{bonus_stamina}', to_jsonb(coalesce((v->>'bonus_stamina')::numeric, 0) + 2 * (
   select least(4, count(*))
   from individualidades_private.training_entries t
   join content_private.sheet_content c
     on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training'
   where t.sheet_id=target and c.official_item_id='76157bd9-e2f8-55e6-bca4-3cf7a1d8d773'
 )), false);
end $$;
