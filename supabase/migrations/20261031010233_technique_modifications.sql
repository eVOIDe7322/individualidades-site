SET local check_function_bodies = off;
-- Ownership transfer needs CREATE temporarily; the runtime role keeps no CREATE.
GRANT CREATE ON SCHEMA individualidades_private TO sheet_api;

ALTER TABLE "individualidades_private"."techniques"
  ADD COLUMN "construction" jsonb;

CREATE OR REPLACE FUNCTION individualidades_private.create_content (
  target  uuid,
  command uuid,
  kind    text,
  value   jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare item content_private.items%rowtype; actor uuid:=sheet_private.actor_id(); actor_email text;
begin
 if command is null or not sheet_private.can_edit_sheet(target) or not exists(select 1 from sheet_private.sheets where id=target and system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if kind='basic_ability' or not individualidades_private.validate_content(kind,value) then raise exception 'Invalid content.' using errcode='22023'; end if;
 insert into content_private.items(id,system_id,content_type,owner_id,definition) values(command,'individualidades',kind,actor,value) on conflict do nothing;
 select * into item from content_private.items where id=command;
 if not found or item.owner_id is distinct from actor or item.content_type<>kind or item.definition<>value then raise exception 'Command conflict.' using errcode='23505'; end if;
 return jsonb_build_object('id',item.id,'system_id',item.system_id,'content_type',item.content_type,'origin','CUSTOM','version',item.version,'definition',item.definition);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.list_official_abilities()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
 if not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin','OFFICIAL','version',version,'definition',definition) order by content_type,definition->>'specialization',(definition->>'minimum_level')::integer,definition->>'name') from content_private.items where system_id='individualidades' and owner_id is null and content_type in ('basic_ability','ability')),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.publish_official_ability (
  target   uuid,
  expected integer,
  command  uuid,
  value    jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; item content_private.items%rowtype; prior content_private.publication_commands%rowtype;
begin
 if actor is null or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if target is null or expected is null or expected<1 or command is null or value is null or jsonb_typeof(value)<>'object' or octet_length(value::text)>80000 then raise exception 'Invalid request.' using errcode='22023'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 if not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into item from content_private.items where id=target and system_id='individualidades' and owner_id is null and content_type in ('basic_ability','ability') for update;
 if not found or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from content_private.publication_commands where command_id=command;
 if found then
  if prior.author_id<>actor or prior.content_id<>target or prior.previous_version<>expected or prior.published_definition<>value then raise exception 'Command conflict.' using errcode='23505'; end if;
  return jsonb_build_object('id',target,'system_id','individualidades','content_type',item.content_type,'origin','OFFICIAL','version',prior.published_version,'definition',prior.published_definition);
 end if;
 if item.version<>expected then raise exception 'Version conflict.' using errcode='40001'; end if;
 if not individualidades_private.validate_content(item.content_type,value) then raise exception 'Invalid definition.' using errcode='22023'; end if;
 if item.content_type='basic_ability' and (value->'minimum_level' is distinct from item.definition->'minimum_level' or value->'specialization' is distinct from item.definition->'specialization' or value->'focus' is distinct from item.definition->'focus') then raise exception 'Structural fields cannot be changed.' using errcode='22023'; end if;
 update content_private.items set definition=value,version=version+1,updated_at=now() where id=target;
 insert into content_private.publication_commands(command_id,content_id,author_id,previous_version,published_version,previous_definition,published_definition) values(command,target,actor,item.version,item.version+1,item.definition,value);
 return jsonb_build_object('id',target,'system_id','individualidades','content_type',item.content_type,'origin','OFFICIAL','version',item.version+1,'definition',value);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.read_catalog (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from sheet_private.sheets where id=target and system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin',case when owner_id is null then 'OFFICIAL' else 'CUSTOM' end,'version',version,'definition',definition) order by definition->>'name') from content_private.items where system_id='individualidades' and content_type<>'basic_ability'),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.read_catalog_sheet (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare result jsonb; binding record; definition jsonb; kind text; collection text; records jsonb;
begin
 result:=individualidades_private.read_character(target);
 result:=result||jsonb_build_object('content','[]'::jsonb,'basic_abilities',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition) order by (i.definition->>'minimum_level')::integer) from content_private.items i where i.system_id='individualidades' and i.owner_id is null and i.content_type='basic_ability'),'[]'::jsonb));
 for binding in select b.*,coalesce(i.definition,b.definition_snapshot) as resolved_definition,coalesce(i.version,b.version_snapshot) as resolved_version from content_private.sheet_content b left join content_private.items i on i.id=b.official_item_id where b.sheet_id=target loop
  definition:=binding.resolved_definition; kind:=binding.content_type;
  collection:=case kind when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
  if collection is not null and not exists(select 1 from jsonb_array_elements(result->collection) r where r->>'id'=binding.instance_id::text) then continue; end if;
  result:=jsonb_set(result,'{content}',(result->'content')||jsonb_build_array(jsonb_build_object('instance_id',binding.instance_id,'content_type',kind,'origin',case when binding.official_item_id is null then 'CUSTOM' else 'OFFICIAL' end,'version',binding.resolved_version,'definition',definition)));
  if binding.official_item_id is null then continue; end if;
  if kind in ('variant','personality') then result:=jsonb_set(result,array['values',kind],definition->'name');
  else
   select jsonb_agg(case when r->>'id'=binding.instance_id::text then r||jsonb_build_object('name',definition->>'name')||case when kind in ('talent','ability') then jsonb_build_object('description',definition->>'description','source',definition->>'reference') when kind='condition' then jsonb_build_object('effect',definition->>'description') else '{}'::jsonb end else r end) into records from jsonb_array_elements(result->collection) r;
   result:=jsonb_set(result,array[collection],records);
  end if;
 end loop;
 return result;
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.save_catalog_sheet (
  target   uuid,
  expected bigint,
  command  uuid,
  changes  jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare item content_private.items%rowtype; selection jsonb; normalized jsonb; record_data jsonb; collection text; instance uuid; actor uuid:=sheet_private.actor_id(); actor_email text; prior content_private.selection_commands%rowtype; current_state jsonb; result jsonb; was_replay boolean;
begin
 if not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 perform 1 from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from content_private.selection_commands where sheet_id=target and command_id=command;
 if found then if prior.author_id<>actor or prior.expected_revision<>expected or prior.request<>changes then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_catalog_sheet(target); end if;
 if not changes ? 'catalog' then
  was_replay:=exists(select 1 from sheet_private.sheet_revisions where sheet_id=target and command_id=command);
  result:=individualidades_private.save_character(target,expected,command,changes);
  if was_replay then return individualidades_private.read_catalog_sheet(target); end if;
  if changes ? 'removeId' then delete from content_private.sheet_content where sheet_id=target and instance_id=(changes->>'removeId')::uuid; end if;
  if changes->'values' ? 'variant' then delete from content_private.sheet_content where sheet_id=target and content_type='variant'; end if;
  if changes->'values' ? 'personality' then delete from content_private.sheet_content where sheet_id=target and content_type='personality'; end if;
  return individualidades_private.read_catalog_sheet(target);
 end if;
 if (select revision from sheet_private.sheets where id=target)<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 perform individualidades_private.validate_edit_object(changes,array['catalog']); selection:=changes->'catalog';
 perform individualidades_private.validate_edit_object(selection,array['item_id','instance_id','requirements_confirmed','points','source','duration']);
 if not selection ?& array['item_id','instance_id','points','source','duration'] or (selection ? 'requirements_confirmed' and jsonb_typeof(selection->'requirements_confirmed')<>'boolean') or jsonb_typeof(selection->'points')<>'number' or (selection->>'points')::numeric not between 0 and 2147483647 or trunc((selection->>'points')::numeric)<>(selection->>'points')::numeric or jsonb_typeof(selection->'source')<>'string' or length(selection->>'source')>1000 or jsonb_typeof(selection->'duration')<>'string' or length(selection->>'duration')>1000 then raise exception 'Invalid selection.' using errcode='22023'; end if;
 select * into item from content_private.items where id=(selection->>'item_id')::uuid and system_id='individualidades';
 if not found or not exists(select 1 from sheet_private.sheets where id=target and system_id=item.system_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 instance:=(selection->>'instance_id')::uuid;
 if exists(select 1 from content_private.sheet_content where sheet_id=target and instance_id=instance and content_type<>item.content_type) then raise exception 'Instance conflict.' using errcode='23505'; end if;
 current_state:=individualidades_private.read_character(target);
 collection:=case item.content_type when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
 if item.content_type in ('variant','personality') then
  normalized:=jsonb_build_object('values',jsonb_build_object(item.content_type,item.definition->>'name'));
  delete from content_private.sheet_content where sheet_id=target and content_type=item.content_type;
 else
  record_data:=jsonb_build_object('id',instance,'name',item.definition->>'name');
  case item.content_type
   when 'talent','ability' then record_data:=record_data||jsonb_build_object('description',item.definition->>'description','source',item.definition->>'reference','remaining_uses',null);
   when 'equipment' then record_data:=record_data||jsonb_build_object('quantity',coalesce((item.definition->>'default_quantity')::integer,1),'weight',item.definition->'weight','status',coalesce(item.definition->'details'->>'state',''),'notes','');
   when 'condition' then record_data:=record_data||jsonb_build_object('effect',item.definition->>'description','source',selection->>'source','duration',selection->>'duration');
   when 'training' then record_data:=record_data||jsonb_build_object('category',item.definition->>'category','points',(selection->>'points')::integer);
   else raise exception 'Invalid selection.' using errcode='22023';
  end case;
  if item.content_type='equipment' then select record_data||(r-'id'-'name') into record_data from jsonb_array_elements(current_state->collection) r where r->>'id'=instance::text; if record_data is null then record_data:=jsonb_build_object('id',instance,'name',item.definition->>'name','quantity',coalesce((item.definition->>'default_quantity')::integer,1),'weight',item.definition->'weight','status',coalesce(item.definition->'details'->>'state',''),'notes',''); end if; end if;
  normalized:=jsonb_build_object('collection',collection,'record',record_data);
 end if;
 result:=individualidades_private.save_character(target,expected,command,normalized);
 delete from content_private.sheet_content where sheet_id=target and instance_id=instance;
 insert into content_private.sheet_content(sheet_id,system_id,instance_id,content_type,official_item_id,definition_snapshot,version_snapshot) values(target,item.system_id,instance,item.content_type,case when item.owner_id is null then item.id else null end,case when item.owner_id is not null then item.definition else null end,case when item.owner_id is not null then item.version else null end);
 insert into content_private.selection_commands values(target,command,actor,expected,changes);
 return individualidades_private.read_catalog_sheet(target);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.save_character (
  target   uuid,
  expected bigint,
  command  uuid,
  changes  jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; rev bigint; prior sheet_private.sheet_revisions%rowtype; obj jsonb; initial jsonb; collection text; rid uuid; begin
 if actor is null or not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' or octet_length(changes::text)>200000 then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 select revision into rev from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from sheet_private.sheet_revisions r where r.sheet_id=target and r.command_id=command;
 if found then if prior.author_id<>actor or prior.change_data<>changes or prior.revision<>expected+1 then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_character(target); end if;
 if rev<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 initial:=individualidades_private.read_character(target)->'values';
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,initial||jsonb_build_object('sheet_id',target))).* on conflict do nothing;
 if changes ? 'values' then
 perform individualidades_private.validate_edit_object(changes,array['values']); obj:=changes->'values';
 perform individualidades_private.validate_edit_object(obj,array['character_name','campaign','experience','strength','speed','intelligence','charisma','constitution','technique','power','training_points_received','health_current','health_temporary','stamina_current','stamina_temporary','individuality_current','individuality_maximum','individuality_reserved','individuality_temporary','bonus_passive_defense','bonus_movement','bonus_dodge','bonus_block','bonus_health','bonus_stamina','specialization','focus','variant','personality','personality_relationship','personality_uses','concept','limits','source','recovery','conversion','attack_skill','attack_attribute','dc_attribute','attack_bonus','dc_bonus','notes','money','popularity','success_points','available_creations']);
 if obj='{}'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'character_name' and jsonb_typeof(obj->'character_name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'campaign' and jsonb_typeof(obj->'campaign') <> 'string' and obj->'campaign'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'experience' and jsonb_typeof(obj->'experience') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'strength' and jsonb_typeof(obj->'strength') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'speed' and jsonb_typeof(obj->'speed') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'intelligence' and jsonb_typeof(obj->'intelligence') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'charisma' and jsonb_typeof(obj->'charisma') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'constitution' and jsonb_typeof(obj->'constitution') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'technique' and jsonb_typeof(obj->'technique') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'power' and jsonb_typeof(obj->'power') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'training_points_received' and jsonb_typeof(obj->'training_points_received') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'health_current' and jsonb_typeof(obj->'health_current') <> 'number' and obj->'health_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'health_temporary' and jsonb_typeof(obj->'health_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'stamina_current' and jsonb_typeof(obj->'stamina_current') <> 'number' and obj->'stamina_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'stamina_temporary' and jsonb_typeof(obj->'stamina_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_current' and jsonb_typeof(obj->'individuality_current') <> 'number' and obj->'individuality_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_maximum' and jsonb_typeof(obj->'individuality_maximum') <> 'number' and obj->'individuality_maximum'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_reserved' and jsonb_typeof(obj->'individuality_reserved') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_temporary' and jsonb_typeof(obj->'individuality_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_passive_defense' and jsonb_typeof(obj->'bonus_passive_defense') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_movement' and jsonb_typeof(obj->'bonus_movement') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_dodge' and jsonb_typeof(obj->'bonus_dodge') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_block' and jsonb_typeof(obj->'bonus_block') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_health' and jsonb_typeof(obj->'bonus_health') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_stamina' and jsonb_typeof(obj->'bonus_stamina') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'specialization' and jsonb_typeof(obj->'specialization') <> 'string' and obj->'specialization'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'focus' and jsonb_typeof(obj->'focus') <> 'string' and obj->'focus'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'variant' and jsonb_typeof(obj->'variant') <> 'string' and obj->'variant'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality' and jsonb_typeof(obj->'personality') <> 'string' and obj->'personality'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality_relationship' and jsonb_typeof(obj->'personality_relationship') <> 'string' and obj->'personality_relationship'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality_uses' and jsonb_typeof(obj->'personality_uses') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'concept' and jsonb_typeof(obj->'concept') <> 'string' and obj->'concept'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'limits' and jsonb_typeof(obj->'limits') <> 'string' and obj->'limits'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' and obj->'source'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'recovery' and jsonb_typeof(obj->'recovery') <> 'string' and obj->'recovery'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'conversion' and jsonb_typeof(obj->'conversion') <> 'string' and obj->'conversion'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attack_attribute' and jsonb_typeof(obj->'attack_attribute') <> 'string' and obj->'attack_attribute'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'dc_attribute' and jsonb_typeof(obj->'dc_attribute') <> 'string' and obj->'dc_attribute'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attack_bonus' and jsonb_typeof(obj->'attack_bonus') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'dc_bonus' and jsonb_typeof(obj->'dc_bonus') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'notes' and jsonb_typeof(obj->'notes') <> 'string' and obj->'notes'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'money' and jsonb_typeof(obj->'money') <> 'number' and obj->'money'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'popularity' and jsonb_typeof(obj->'popularity') <> 'number' and obj->'popularity'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'success_points' and jsonb_typeof(obj->'success_points') <> 'number' and obj->'success_points'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'available_creations' and jsonb_typeof(obj->'available_creations') <> 'number' and obj->'available_creations'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'attack_skill' and jsonb_typeof(obj->'attack_skill')<>'string' and obj->'attack_skill'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 update individualidades_private.character_sheets c set (character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_skill,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations)=(select character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_skill,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations from jsonb_populate_record(null::individualidades_private.character_sheets,initial||obj)) where sheet_id=target;
 update individualidades_private.character_sheets set
 health_current=case when not(obj ? 'health_current') then health_current+greatest(0,(individualidades_private.resource_maximums(initial||obj))[1]-(individualidades_private.resource_maximums(initial))[1]) else health_current end,
 stamina_current=case when not(obj ? 'stamina_current') then stamina_current+greatest(0,(individualidades_private.resource_maximums(initial||obj))[2]-(individualidades_private.resource_maximums(initial))[2]) else stamina_current end where sheet_id=target;
 elsif changes ? 'skill' then
 perform individualidades_private.validate_edit_object(changes,array['skill']); obj:=changes->'skill'; perform individualidades_private.validate_edit_object(obj,array['id','trained','others']);
 if jsonb_typeof(obj->'id')<>'string' or jsonb_typeof(obj->'trained')<>'boolean' or jsonb_typeof(obj->'others')<>'number' or (obj->>'others')::numeric<>trunc((obj->>'others')::numeric) then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.skill_entries(sheet_id,id,trained,others) values(target,obj->>'id',(obj->>'trained')::boolean,(obj->>'others')::integer) on conflict(sheet_id,id) do update set trained=excluded.trained,others=excluded.others;
 else
 collection:=changes->>'collection';
 if changes ? 'removeId' then perform individualidades_private.validate_edit_object(changes,array['collection','removeId']); rid:=(changes->>'removeId')::uuid; else perform individualidades_private.validate_edit_object(changes,array['collection','record']); obj:=changes->'record'; rid:=(obj->>'id')::uuid; end if;
 if rid is null then raise exception 'Invalid request.' using errcode='22023'; end if;
 case collection
when 'conditions' then
 if changes ? 'removeId' then delete from individualidades_private.conditions where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','effect','source','duration']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'effect' and jsonb_typeof(obj->'effect') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'duration' and jsonb_typeof(obj->'duration') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.conditions select (jsonb_populate_record(null::individualidades_private.conditions,'{"name":"","effect":"","source":"","duration":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,effect=excluded.effect,source=excluded.source,duration=excluded.duration; end if;
when 'damage_defenses' then
 if changes ? 'removeId' then delete from individualidades_private.damage_defenses where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','context','rd','resistant','immune']);
 if obj ? 'context' and jsonb_typeof(obj->'context') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'rd' and jsonb_typeof(obj->'rd') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'resistant' and jsonb_typeof(obj->'resistant') <> 'boolean' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'immune' and jsonb_typeof(obj->'immune') <> 'boolean' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.damage_defenses select (jsonb_populate_record(null::individualidades_private.damage_defenses,'{"context":"","rd":0,"resistant":false,"immune":false}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set context=excluded.context,rd=excluded.rd,resistant=excluded.resistant,immune=excluded.immune; end if;
when 'qualities' then
 if changes ? 'removeId' then delete from individualidades_private.qualities where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','applications']);
if obj ? 'applications' and jsonb_typeof(obj->'applications') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.qualities select (jsonb_populate_record(null::individualidades_private.qualities,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,applications=excluded.applications; end if;
when 'defects' then
 if changes ? 'removeId' then delete from individualidades_private.defects where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','trigger']);
if obj ? 'trigger' and jsonb_typeof(obj->'trigger') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.defects select (jsonb_populate_record(null::individualidades_private.defects,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,trigger=excluded.trigger; end if;
when 'training_entries' then
 if changes ? 'removeId' then delete from individualidades_private.training_entries where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','category','points']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'category' and jsonb_typeof(obj->'category') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'points' and jsonb_typeof(obj->'points') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.training_entries select (jsonb_populate_record(null::individualidades_private.training_entries,'{"name":"","category":"","points":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,category=excluded.category,points=excluded.points; end if;
when 'equipment' then
 if changes ? 'removeId' then delete from individualidades_private.equipment where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','quantity','weight','status','notes']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'quantity' and jsonb_typeof(obj->'quantity') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'weight' and jsonb_typeof(obj->'weight') <> 'number' and obj->'weight'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'status' and jsonb_typeof(obj->'status') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'notes' and jsonb_typeof(obj->'notes') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.equipment select (jsonb_populate_record(null::individualidades_private.equipment,'{"name":"","quantity":1,"weight":null,"status":"","notes":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,quantity=excluded.quantity,weight=excluded.weight,status=excluded.status,notes=excluded.notes; end if;
when 'techniques' then
 if changes ? 'removeId' then delete from individualidades_private.techniques where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','action','range','duration','resistance','recharge','cost','archetype','effect_attribute','area','targets','requirements','payment','trigger','timing','closure','construction_review','construction']);
 if not obj ? 'construction' then obj:=jsonb_set(obj,'{construction}',coalesce((select construction from individualidades_private.techniques where sheet_id=target and id=rid),'null'::jsonb)); end if;
 if not individualidades_private.validate_technique_sources(target,obj->'construction',obj->>'grade') then raise exception 'Invalid construction.' using errcode='22023'; end if;
if obj ? 'archetype' and jsonb_typeof(obj->'archetype') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'effect_attribute' and jsonb_typeof(obj->'effect_attribute') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'area' and jsonb_typeof(obj->'area') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'targets' and jsonb_typeof(obj->'targets') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'requirements' and jsonb_typeof(obj->'requirements') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'payment' and jsonb_typeof(obj->'payment') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'trigger' and jsonb_typeof(obj->'trigger') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'timing' and jsonb_typeof(obj->'timing') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'closure' and jsonb_typeof(obj->'closure') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'construction_review' and jsonb_typeof(obj->'construction_review') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'action' and jsonb_typeof(obj->'action') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'range' and jsonb_typeof(obj->'range') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'duration' and jsonb_typeof(obj->'duration') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'resistance' and jsonb_typeof(obj->'resistance') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'recharge' and jsonb_typeof(obj->'recharge') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'cost' and jsonb_typeof(obj->'cost') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.techniques select (jsonb_populate_record(null::individualidades_private.techniques,'{"name":"","description":"","grade":"","action":"","range":"","duration":"","resistance":"","recharge":"","cost":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,action=excluded.action,range=excluded.range,duration=excluded.duration,resistance=excluded.resistance,recharge=excluded.recharge,cost=excluded.cost,archetype=excluded.archetype,effect_attribute=excluded.effect_attribute,area=excluded.area,targets=excluded.targets,requirements=excluded.requirements,payment=excluded.payment,trigger=excluded.trigger,timing=excluded.timing,closure=excluded.closure,construction_review=excluded.construction_review,construction=excluded.construction; end if;
when 'talents' then
 if changes ? 'removeId' then delete from individualidades_private.talents where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','source','remaining_uses']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'remaining_uses' and jsonb_typeof(obj->'remaining_uses') <> 'number' and obj->'remaining_uses'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.talents select (jsonb_populate_record(null::individualidades_private.talents,'{"name":"","description":"","source":"","remaining_uses":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,source=excluded.source,remaining_uses=excluded.remaining_uses; end if;
when 'chosen_abilities' then
 if changes ? 'removeId' then delete from individualidades_private.chosen_abilities where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','source','remaining_uses']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'remaining_uses' and jsonb_typeof(obj->'remaining_uses') <> 'number' and obj->'remaining_uses'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.chosen_abilities select (jsonb_populate_record(null::individualidades_private.chosen_abilities,'{"name":"","description":"","source":"","remaining_uses":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,source=excluded.source,remaining_uses=excluded.remaining_uses; end if;
else raise exception 'Invalid request.' using errcode='22023'; end case;
 end if;
 update sheet_private.sheets set revision=rev+1,updated_at=now() where id=target;
 insert into sheet_private.sheet_revisions(sheet_id,revision,author_id,command_id,change_data) values(target,rev+1,actor,command,changes);
 return individualidades_private.read_character(target);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.validate_content (
  kind  text,
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
declare k text; v jsonb;
begin
 if kind not in ('variant','personality','talent','ability','equipment','condition','training','basic_ability','modification') or value is null or jsonb_typeof(value)<>'object' or octet_length(value::text)>80000 then return false; end if;
 if (select count(*) from jsonb_object_keys(value)) not between 12 and 13 or not value ?& array['name','repeatable','description','category','requirements','reference','minimum_level','specialization','focus','weight','cost','details'] then return false; end if;
 -- Twelve required fields. No unknown properties accepted.
 for k,v in select * from jsonb_each(value) loop
  if k=any(array['name','description','category','requirements','reference']) then
   if jsonb_typeof(v)<>'string' then return false; end if;
   if length(value->>k)>(case k when 'description' then 20000 when 'requirements' then 4000 when 'reference' then 1000 else 160 end) then return false; end if;
  elsif k='repeatable' then if jsonb_typeof(v)<>'boolean' then return false; end if;
  elsif k='default_quantity' then if jsonb_typeof(v)<>'number' or (v::text)::numeric not between 0 and 2147483647 or trunc((v::text)::numeric)<>(v::text)::numeric then return false; end if;
  elsif k='minimum_level' then if jsonb_typeof(v)<>'number' or (v::text)::numeric not between 1 and 12 or trunc((v::text)::numeric)<>(v::text)::numeric then return false; end if;
  elsif k='specialization' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or value->>k not in ('ofensiva','tatica','suporte')) then return false; end if;
  elsif k='focus' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or value->>k not in ('vanguarda','duelista','artilheiro','atirador','escaramucador','controlador','guardiao','amparador','estrategista')) then return false; end if;
  elsif k in ('weight','cost') then if v<>'null'::jsonb and (jsonb_typeof(v)<>'number' or (v::text)::numeric<0 or (v::text)::numeric>(case when k='weight' then 1000000 else 2147483647 end) or (k='cost' and trunc((v::text)::numeric)<>(v::text)::numeric)) then return false; end if;
  elsif k='details' then
   if jsonb_typeof(v)<>'object' or exists(select 1 from jsonb_each(v) d where d.key<>all(array['activation','frequency','range','duration','resource','resistance','ending','severity','trait','passives','ability','price','state','repetition']) or jsonb_typeof(d.value)<>'string' or length(d.value#>>'{}')>4000) then return false; end if;
  else return false;
  end if;
 end loop;
 if kind='modification' and (value->>'category' not in ('Menor','Maior','Excepcional') or value->'cost'<>to_jsonb(case value->>'category' when 'Menor' then 1 when 'Maior' then 2 when 'Excepcional' then 3 end)) then return false; end if;
 return length(btrim(value->>'name'))>0 and value->>'name'=sheet_private.normalize_sheet_name(value->>'name') and sheet_private.name_length_utf16(value->>'name')<=160 and length(btrim(value->>'description'))>0;
exception when others then return false;
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.validate_technique_construction (
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
declare m jsonb; e jsonb; k text; v jsonb;
begin
 if value is null or value='null'::jsonb then return true; end if;
 if jsonb_typeof(value)<>'object' or octet_length(value::text)>160000 or (select count(*) from jsonb_object_keys(value))<>3 or not value ?& array['version','extras','modifications'] or value->'version'<>'1'::jsonb then return false; end if;
 if jsonb_typeof(value->'extras')<>'array' or jsonb_typeof(value->'modifications')<>'array' or jsonb_array_length(value->'extras')>32 or jsonb_array_length(value->'modifications')>32 then return false; end if;
 for e in select * from jsonb_array_elements(value->'extras') loop
  if jsonb_typeof(e)<>'object' or (select count(*) from jsonb_object_keys(e))<>3 or not e ?& array['kind','source','spaces'] or jsonb_typeof(e->'kind')<>'string' or e->>'kind' not in ('limitation','improvement') or jsonb_typeof(e->'source')<>'string' or length(btrim(e->>'source')) not between 1 and 1000 or jsonb_typeof(e->'spaces')<>'number' or (e->>'spaces')::numeric<>trunc((e->>'spaces')::numeric) or (e->>'spaces')::numeric not between 1 and (case when e->>'kind'='limitation' then 3 else 1000 end) then return false; end if;
 end loop;
 for m in select * from jsonb_array_elements(value->'modifications') loop
  if jsonb_typeof(m)<>'object' or (select count(*) from jsonb_object_keys(m))<>12 or not m ?& array['id','catalog_id','origin','version','name','description','category','cost','quality_id','discount','quality_reason','config'] then return false; end if;
  if jsonb_typeof(m->'id')<>'string' or (m->'quality_id'<>'null'::jsonb and jsonb_typeof(m->'quality_id')<>'string') then return false; end if;
  perform (m->>'id')::uuid;
  if jsonb_typeof(m->'origin')<>'string' or m->>'origin' not in ('OFFICIAL','CUSTOM') or (m->>'origin'='OFFICIAL' and (m->'catalog_id'='null'::jsonb or jsonb_typeof(m->'catalog_id')<>'string')) or (m->>'origin'='CUSTOM' and m->'catalog_id'<>'null'::jsonb) then return false; end if;
  if m->'catalog_id'<>'null'::jsonb then perform (m->>'catalog_id')::uuid; end if;
  if m->'quality_id'<>'null'::jsonb then perform (m->>'quality_id')::uuid; end if;
  if jsonb_typeof(m->'name')<>'string' or length(btrim(m->>'name')) not between 1 and 160 or jsonb_typeof(m->'description')<>'string' or length(m->>'description') not between 1 and 20000 or jsonb_typeof(m->'quality_reason')<>'string' or length(m->>'quality_reason')>1000 then return false; end if;
  if jsonb_typeof(m->'version')<>'number' or (m->>'version')::numeric not between 1 and 2147483647 or (m->>'version')::numeric<>trunc((m->>'version')::numeric) then return false; end if;
  if jsonb_typeof(m->'category')<>'string' or m->>'category' not in ('Menor','Maior','Excepcional') or m->'cost'<>to_jsonb(case m->>'category' when 'Menor' then 1 when 'Maior' then 2 when 'Excepcional' then 3 end) then return false; end if;
  if jsonb_typeof(m->'discount')<>'number' or (m->>'discount')::numeric<>trunc((m->>'discount')::numeric) or (m->>'discount')::numeric not between 0 and (m->>'cost')::numeric or ((m->>'discount')::integer>0 and (m->'quality_id'='null'::jsonb or length(btrim(m->>'quality_reason'))=0)) then return false; end if;
  if jsonb_typeof(m->'config')<>'object' or (select count(*) from jsonb_object_keys(m->'config'))<>8 or not (m->'config') ?& array['forms','precision','effect','action','trigger','timing','duration','target'] then return false; end if;
  for k,v in select * from jsonb_each(m->'config') loop
   if k='forms' then if jsonb_typeof(v)<>'array' or jsonb_array_length(v)>2 or exists(select 1 from jsonb_array_elements(v) f where f not in ('"Raio"'::jsonb,'"Linha"'::jsonb,'"Cone"'::jsonb)) or (select count(distinct f) from jsonb_array_elements(v) f)<>jsonb_array_length(v) then return false; end if;
   elsif k='precision' then if v not in ('null'::jsonb,'"attack"'::jsonb,'"dc"'::jsonb) then return false; end if;
   elsif jsonb_typeof(v)<>'string' or length(v#>>'{}')>(case when k='effect' then 4000 else 1000 end) then return false;
   end if;
  end loop;
 end loop;
 if (select count(distinct entry->>'id') from jsonb_array_elements(value->'modifications') entry)<>jsonb_array_length(value->'modifications') or (select count(entry->>'catalog_id')<>count(distinct entry->>'catalog_id') from jsonb_array_elements(value->'modifications') entry) then return false; end if;
 return true;
exception when others then return false;
end $function$;

ALTER FUNCTION "individualidades_private"."validate_technique_construction"(jsonb) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION individualidades_private.validate_technique_sources (
  target uuid,
  value  jsonb,
  grade  text
)
  RETURNS boolean
  LANGUAGE plpgsql
  STABLE
  SET search_path TO ''
  AS $function$
declare m jsonb; d jsonb; q text; cap integer; total integer; used integer:=0;
begin
 if value is null or value='null'::jsonb then return true; end if;
 if not individualidades_private.validate_technique_construction(value) or grade !~ '^G[1-5]$' then return false; end if;
 total:=substring(grade from 2)::integer+coalesce((select sum((e->>'spaces')::integer) from jsonb_array_elements(value->'extras') e),0);
 for m in select * from jsonb_array_elements(value->'modifications') loop
  if m->>'origin'='OFFICIAL' then
   select definition into d from content_private.items where id=(m->>'catalog_id')::uuid and owner_id is null and system_id='individualidades' and content_type='modification';
   if not found or d->'cost'<>m->'cost' or d->'category'<>m->'category' or d->'name'<>m->'name' then return false; end if;
  end if;
  if (m->>'discount')::integer>0 then
   select x.grade into q from individualidades_private.qualities x where x.sheet_id=target and x.id=(m->>'quality_id')::uuid;
   if not found or q !~ '^Q[1-5]$' then return false; end if;
   cap:=ceil(substring(q from 2)::numeric/2);
   if (m->>'discount')::integer>cap or (m->>'origin'='OFFICIAL' and m->>'name' in ('Automática','Ação Independente')) then return false; end if;
  end if;
  used:=used+(m->>'cost')::integer-(m->>'discount')::integer;
 end loop;
 return used<=total;
exception when others then return false;
end $function$;

ALTER FUNCTION "individualidades_private"."validate_technique_sources"(uuid, jsonb, text) OWNER TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_construction"(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_construction"(jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_technique_construction"(jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_sources"(uuid, jsonb, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_sources"(uuid, jsonb, text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_technique_sources"(uuid, jsonb, text) TO "sheet_api";

ALTER TABLE "individualidades_private"."techniques"
  ADD CONSTRAINT "techniques_construction_check" CHECK (individualidades_private.validate_technique_construction(construction));

-- Existing 24 references, verified verbatim (whitespace-normalized) in current PDF pp.57–59.
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('b39228f6-a3b1-5f5b-8acf-e8eec0ff78d4','individualidades','modification','{"name":"Alcance ampliado","repeatable":false,"default_quantity":1,"description":"Dobra o alcance original calculado, sem ampliar a área. Respeita percepção e obstáculos.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('435dd0ef-bfbd-545c-837f-fb959cb7e6c5','individualidades','modification','{"name":"Precisão","repeatable":false,"default_quantity":1,"description":"+2 nos testes de ataque ou +1 na CD da Técnica, escolhidos na criação; vale para sua execução inteira.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('4f6a9013-fd62-5b22-88b6-cbe62f660fa2','individualidades','modification','{"name":"Empurrão pequeno","repeatable":false,"default_quantity":1,"description":"Empurra ou puxa um alvo até 0,75 × atributo metros, mínimo 1,5 m, além do efeito principal; exige resistência quando hostil.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('37b0fec0-101e-5fb2-8ecf-b74fa5576c09','individualidades','modification','{"name":"Duração curta","repeatable":false,"default_quantity":1,"description":"Um benefício de uma rolagem fica disponível por 1 minuto e pode beneficiar duas rolagens distintas; não soma consigo mesmo.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('69f88e7d-7b20-5194-8e36-24cf753a80a8','individualidades','modification','{"name":"Alvo adicional limitado","repeatable":false,"default_quantity":1,"description":"Afeta um segundo alvo diferente com metade da potência, mínimo 1 dado ou +1 de benefício; o alvo principal conserva a potência integral. Paga uma ativação.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('507e75a3-e504-5bb3-846a-dcc2ef8f7710','individualidades','modification','{"name":"Movimento breve","repeatable":false,"default_quantity":1,"description":"Acrescenta percurso de 0,75 × atributo metros, mínimo 1,5 m, antes ou depois do efeito. Integra a ativação; não concede ação nem crédito para tarefas.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('cedcdc13-7848-5642-8465-0d0276fccd40','individualidades','modification','{"name":"Condição Fraca","repeatable":false,"default_quantity":1,"description":"Aplica uma condição de pequeno impacto até o fim do segundo turno do alvo; resistência ao aplicar. Registre condição e duração.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('69832b0a-5048-5c2f-867a-1381ee204aa2','individualidades','modification','{"name":"Reação Repetível","repeatable":false,"default_quantity":1,"description":"Pode responder a novos gatilhos na rodada, pagando cada uso e Reação. A partir do segundo uso, reduza seu custo em 1 PI, respeitando os pisos de Eficiência.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('fddd5da1-32ab-572d-88ec-3ef2991ecab1','individualidades','modification','{"name":"Rajada","repeatable":false,"default_quantity":1,"description":"Acrescenta +1DP técnico antes da Intensidade e divide o total entre até 3 golpes, mínimo 1 dado por golpe. Mesmo alvo ou alvos diferentes; bônus externos não se repetem.","category":"Menor","requirements":"","reference":"Individualidades · §4.9 · p. 57","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":1,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',57) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('3654f13c-6b81-55b7-8329-9d8f912da717','individualidades','modification','{"name":"Potência aumentada","repeatable":false,"default_quantity":1,"description":"+2DP no efeito-base rolado, antes da Intensidade e das reduções de dados por arma ou resistência. Não aumenta valores fixos.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('360ac993-b47d-5363-87b6-f0e2c66035d1','individualidades','modification','{"name":"Área","repeatable":false,"default_quantity":1,"description":"Converte efeito individual em área básica. Registre duas formas compatíveis (raio, linha ou cone) e escolha uma por uso; pode excluir criaturas em quantidade igual à Proficiência. Dano e resistência seguem 4.8.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('1c43fa62-2fb8-54b5-8cd9-3f48949aa982','individualidades','modification','{"name":"Condição relevante","repeatable":false,"default_quantity":1,"description":"Aplica uma condição Média ou Forte sem incapacitar nem conceder crítico automático, ou duas Fracas compatíveis. Dura até o fim do segundo turno do alvo; resistência inicial única contra o conjunto.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('2ebc9cbb-1daa-5366-8999-2f1f505a3158','individualidades','modification','{"name":"Reação","repeatable":false,"default_quantity":1,"description":"Permite executar em Reação ou na ação original. Registre gatilho e momento antes ou depois dele; usa a potência normal do Arquétipo escolhido. 1/rodada, salvo Repetível; paga PI e Reação.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('3ee97bf8-c5e3-5df1-8275-35d22a099e39','individualidades','modification','{"name":"Ação Bônus","repeatable":false,"default_quantity":1,"description":"Permite ativar por Bônus ou pela ação original. Inclui sacar a arma ou foco necessário que esteja acessível, sem gastar metros; não concede outra ação bônus.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('285aa820-c39d-5c61-8ed7-b2a276378c5b','individualidades','modification','{"name":"Proteção de aliado","repeatable":false,"default_quantity":1,"description":"Aplica proteção pessoal a um aliado ao alcance e permite interceptar com percurso de até 1,5 × atributo metros, respeitando deslocamento normal, caminho e limite de uma interceptação por rodada.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('064a6700-5af7-5d39-8348-a9d595762ce8','individualidades','modification','{"name":"Duração significativa","repeatable":false,"default_quantity":1,"description":"Suporte beneficia todas as rolagens de um tipo por 3 rodadas. Proteção limitada a um ataque pode valer contra ataques durante esse prazo. Manter depois exige novo pagamento registrado; não repete dano, cura ou reparo.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('0c353a3f-d4ec-5b46-85e9-7f435e9d1e66','individualidades','modification','{"name":"Perfuração","repeatable":false,"default_quantity":1,"description":"Ignora RD igual a 3 + Bônus de Proficiência por alvo afetado e por uso, mesmo em rajada. Não ignora resistência, Barreira ou imunidade.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('3e1b8e7f-7e9c-5a10-81a8-c51bfc23c6a6','individualidades','modification','{"name":"Mobilidade adicional","repeatable":false,"default_quantity":1,"description":"Acrescenta 3 × atributo metros ao percurso principal de Mobilidade ou Controle, antes da Intensidade; exige modalidade e caminho compatíveis.","category":"Maior","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":2,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('2f50b465-0aa5-5e0a-86fa-0ad1dcd4235f','individualidades','modification','{"name":"Condição Excepcional","repeatable":false,"default_quantity":1,"description":"Pode incapacitar, retirar ações principais ou permitir críticos automáticos. Exige Extrema e resistência inicial; dura até o fim do segundo turno do alvo, com nova resistência ao fim do primeiro para encerrar.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('face1e80-3176-5abd-8960-938d733f8e6d','individualidades','modification','{"name":"Automática","repeatable":false,"default_quantity":1,"description":"Dispensa ação; registre até dois gatilhos alternativos, novos e independentes. Pode escolher ativar quando ocorrer um deles, 1/rodada; paga PI normalmente, sem exigir Reação.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('43e32d2b-a95d-5199-8b7b-6cc46f477a09','individualidades','modification','{"name":"Grande área","repeatable":false,"default_quantity":1,"description":"Triplica a dimensão original da área (raio ou comprimento), sem ampliar o alcance até seu centro. Seletividade depende das propriedades da Técnica.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('c3e88f2d-5ad4-5c61-8dc9-3474a306d83a','individualidades','modification','{"name":"Controle amplo","repeatable":false,"default_quantity":1,"description":"Permite agarrão remoto ou manipulação forte sobre até dois alvos ao alcance, sem dividir a distância de controle. Cada alvo resiste e pode escapar; manutenção não causa dano ou novo deslocamento gratuito.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('ef0f9ccb-7d28-5318-8520-54712a530f79','individualidades','modification','{"name":"Ação Independente","repeatable":false,"default_quantity":1,"description":"A manifestação recebe uma ação registrada por rodada com potência integral do modelo equivalente. Compartilhada entre ajudantes; cada resultado paga PI. Não concede turno completo nem novas reservas.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 58","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',58) on conflict(id) do nothing;
insert into content_private.items(id,system_id,content_type,definition,source_hash,source_page) values('82f90414-e985-5bfc-8c59-0a852c88443d','individualidades','modification','{"name":"Versatilidade elevada","repeatable":false,"default_quantity":1,"description":"Registra três formas de resultado relacionadas e permite escolher uma por ativação. Cada forma tem parâmetros próprios e cabe na mesma Base; não executa três efeitos pelo preço de um.","category":"Excepcional","requirements":"","reference":"Individualidades · §4.9 · p. 59","minimum_level":1,"specialization":null,"focus":null,"weight":null,"cost":3,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',59) on conflict(id) do nothing;

REVOKE CREATE ON SCHEMA individualidades_private FROM sheet_api;
