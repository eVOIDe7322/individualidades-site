-- SYSTEM/INDIVIDUALIDADES: structured values for the blank-character-v1 aggregate.
-- Remaining blank values are reproducible from that immutable compiled definition.
create schema if not exists individualidades_private;
revoke all on schema individualidades_private from public, anon, authenticated, service_role;
grant usage on schema individualidades_private to sheet_api;
grant create on schema individualidades_private to sheet_api;
create table individualidades_private.initial_characters (
  sheet_id uuid primary key,
  system_id text not null default 'individualidades' check(system_id='individualidades'),
  format_version integer not null default 1 check(format_version=1),
  ruleset_source_hash text not null default '1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57'
    check(ruleset_source_hash in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43')),
  character_name text not null check(character_name=sheet_private.normalize_sheet_name(character_name) and character_name<>'' and sheet_private.name_length_utf16(character_name)<=160),
  experience bigint not null default 0 check(experience=0),
  strength smallint not null default 1 check(strength=1),
  speed smallint not null default 1 check(speed=1),
  intelligence smallint not null default 1 check(intelligence=1),
  charisma smallint not null default 1 check(charisma=1),
  constitution smallint not null default 1 check(constitution=1),
  technique smallint not null default 1 check(technique=1),
  power smallint not null default 1 check(power=1),
  training_points_received integer not null default 25 check(training_points_received=25),
  foreign key(sheet_id,system_id) references sheet_private.sheets(id,system_id)
);
alter table individualidades_private.initial_characters enable row level security;
alter table individualidades_private.initial_characters force row level security;
create policy characters_api_read on individualidades_private.initial_characters for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy characters_api_insert on individualidades_private.initial_characters for insert to sheet_api with check(
  exists(select 1 from sheet_private.sheets s where s.id=sheet_id and s.created_by=(select sheet_private.actor_id()) and s.system_id='individualidades')
);
revoke all on individualidades_private.initial_characters from public, anon, authenticated, service_role;
grant select,insert on individualidades_private.initial_characters to sheet_api;

create function individualidades_private.read_initial_character(target uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$ declare c individualidades_private.initial_characters%rowtype; begin
  if not sheet_private.can_read_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select * into c from individualidades_private.initial_characters where sheet_id=target;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return jsonb_build_object(
    'schemaVersion',c.format_version,'sheetType','character',
    'rulesetSourceHash',c.ruleset_source_hash,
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
alter function individualidades_private.read_initial_character(uuid) owner to sheet_api;
revoke all on function individualidades_private.read_initial_character(uuid) from public, anon, service_role;
grant usage on schema individualidades_private to authenticated;
grant execute on function individualidades_private.read_initial_character(uuid) to authenticated;
create function public.read_individualidades_initial_sheet(sheet_id uuid)
returns jsonb language sql stable security invoker set search_path=''
as $$ select individualidades_private.read_initial_character(sheet_id); $$;
revoke all on function public.read_individualidades_initial_sheet(uuid) from public, anon, service_role;
grant execute on function public.read_individualidades_initial_sheet(uuid) to authenticated;
revoke create on schema individualidades_private from sheet_api;
