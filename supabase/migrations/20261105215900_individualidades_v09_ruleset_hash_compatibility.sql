-- RQ-027: retain source identity on blank sheets and accept both published editions.
-- Existing rows keep the October hash; new sheets inherit their granted template's source.
alter table individualidades_private.initial_characters
  add column ruleset_source_hash text not null default '1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57'
  check (ruleset_source_hash in (
    '1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',
    '2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57'
  ));

create or replace function sheet_composition.supports_definition(system text, format integer, definition text, source text)
returns boolean language sql immutable set search_path=''
as $$ select coalesce(system='individualidades' and format=1
  and definition in ('blank-character-v1','individualidades-template-v1')
  and source in (
    '1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',
    '2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57'
  ),false); $$;

create or replace function sheet_composition.create_sheet(command_id uuid, template_version_id uuid, name text)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$
declare
  actor uuid:=sheet_private.actor_id(); normalized text:=sheet_private.normalize_sheet_name(name);
  actor_email text; template uuid; v sheet_private.template_versions%rowtype;
  prior sheet_private.creation_commands%rowtype; new_sheet uuid:=gen_random_uuid();
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if command_id is null or template_version_id is null or normalized is null or normalized='' or sheet_private.name_length_utf16(normalized)>160 then
    raise exception 'Invalid request.' using errcode='22023';
  end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform pg_advisory_xact_lock(hashtextextended(actor::text||':'||command_id::text,715));
  select c.* into prior from sheet_private.creation_commands c where c.actor_id=actor and c.command_id=create_sheet.command_id;
  if found then
    if prior.template_version_id is distinct from template_version_id or prior.normalized_name is distinct from normalized then
      raise exception 'Command conflict.' using errcode='23505';
    end if;
    if not sheet_private.can_read_sheet(prior.sheet_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    return sheet_composition.sheet_result(prior.sheet_id);
  end if;
  select t.template_id into template from sheet_private.template_versions t where t.id=template_version_id;
  if template is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(template);
  select t.* into v from sheet_private.template_versions t
  where t.id=template_version_id and t.published_at is not null and t.retired_at is null
    and exists(select 1 from sheet_private.template_grants g where g.template_id=t.template_id and g.user_id=actor);
  if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  insert into sheet_private.sheets(id,system_id,template_id,template_version_id,name,created_by)
  values(new_sheet,v.system_id,v.template_id,v.id,normalized,actor);
  insert into sheet_private.sheet_members(sheet_id,user_id,role) values(new_sheet,actor,'OWNER');
  if v.system_id='individualidades' then
    insert into individualidades_private.initial_characters(sheet_id,character_name,ruleset_source_hash)
    values(new_sheet,normalized,v.source_hash);
  else raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.creation_commands(actor_id,command_id,template_version_id,normalized_name,sheet_id)
  values(actor,command_id,v.id,normalized,new_sheet);
  return sheet_composition.sheet_result(new_sheet);
end $$;

create or replace function individualidades_private.read_initial_character(target uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$ declare c individualidades_private.initial_characters%rowtype; begin
  if not sheet_private.can_read_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select * into c from individualidades_private.initial_characters where sheet_id=target;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return jsonb_build_object(
    'schemaVersion',c.format_version,'sheetType','character','rulesetSourceHash',c.ruleset_source_hash,
    'characterName',c.character_name,'campaign',null,'experience',c.experience,
    'attributes',jsonb_build_object('strength',c.strength,'speed',c.speed,'intelligence',c.intelligence,'charisma',c.charisma,'constitution',c.constitution,'technique',c.technique,'power',c.power),
    'trainingPointsReceived',c.training_points_received,
    'resources',jsonb_build_object('health',jsonb_build_object('current',null,'temporary',0),'stamina',jsonb_build_object('current',null,'temporary',0),'individuality',jsonb_build_object('current',null,'maximum',null,'reserved',0,'temporary',0)),
    'combatBonuses',jsonb_build_object('passiveDefense',0,'movement',0,'dodge',0,'block',0,'maxHealth',0,'maxStamina',0),
    'choices',jsonb_build_object('variantId',null,'personalityId',null,'specializationId',null,'focusId',null),
    'base',jsonb_build_object('concept',null,'limits',null,'source',null,'recovery',null,'conversion',null,'attackAttribute',null,'dcAttribute',null,'attackBonus',0,'dcBonus',0,'qualities','[]'::jsonb,'defects','[]'::jsonb),
    'skills','[]'::jsonb,'talents','[]'::jsonb,'chosenAbilities','[]'::jsonb,'basicAbilityChoices','[]'::jsonb,'techniques','[]'::jsonb,'conditions','[]'::jsonb,'damageDefenses','[]'::jsonb,'trainingEntries','[]'::jsonb,'equipment','[]'::jsonb,
    'personalityRelationship',null,'notes',null,'money',null,'popularity',null,'successPoints',null
  );
end $$;

create or replace function individualidades_private.valid_template_definition(value jsonb) returns boolean
language plpgsql stable set search_path='' as $$
declare k text; r jsonb; begin
 if value is null or octet_length(value::text)>1048576 or not extensions.jsonb_matches_schema(individualidades_private.template_definition_schema(),value) then return false; end if;
 if value->>'rulesetSourceHash' not in (
   '1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',
   '2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57'
 ) then return false; end if;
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

create or replace function individualidades_private.empty_template_definition() returns jsonb
language sql immutable set search_path='' as $$ select jsonb_set(
  '{"schemaVersion":1,"rulesetSourceHash":"1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57","values":{"campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"individuality_maximum":null,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"personality_relationship":null,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_skill":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0},"skills":[],"officialContent":[],"qualities":[],"defects":[],"equipment":[],"techniques":[],"talents":[],"chosenAbilities":[],"trainingEntries":[],"damageDefenses":[]}'::jsonb,
  '{rulesetSourceHash}','"2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57"'::jsonb
); $$;

-- Preserve the existing initializer body and change only its source edition literal.
do $$ declare body text; old_hash text:='1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57';
begin
  select pg_get_functiondef('sheet_composition.create_template(text,text,uuid)'::regprocedure) into body;
  if position(old_hash in body)=0 then raise exception 'RQ-027 expected template initializer source hash'; end if;
  execute replace(body,old_hash,'2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57');
end $$;
