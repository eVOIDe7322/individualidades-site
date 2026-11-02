SET local check_function_bodies = off;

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
 perform individualidades_private.validate_edit_object(selection,array['item_id','instance_id','requirements_confirmed','points','source','duration','attribute_increase']);
 if not selection ?& array['item_id','instance_id','points','source','duration'] or (selection ? 'requirements_confirmed' and jsonb_typeof(selection->'requirements_confirmed')<>'boolean') or jsonb_typeof(selection->'points')<>'number' or (selection->>'points')::numeric not between 0 and 2147483647 or trunc((selection->>'points')::numeric)<>(selection->>'points')::numeric or jsonb_typeof(selection->'source')<>'string' or length(selection->>'source')>1000 or jsonb_typeof(selection->'duration')<>'string' or length(selection->>'duration')>1000 then raise exception 'Invalid selection.' using errcode='22023'; end if;
 select * into item from content_private.items where id=(selection->>'item_id')::uuid and system_id='individualidades';
 if not found or not exists(select 1 from sheet_private.sheets where id=target and system_id=item.system_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if item.id='fefd2c28-952c-49cb-a06e-161b588372b0' then
  if jsonb_typeof(selection->'attribute_increase')<>'string' or selection->>'attribute_increase' not in ('strength','speed','intelligence','charisma','constitution','technique','power') then raise exception 'Choose an attribute for this training.' using errcode='22023'; end if;
 elsif selection ? 'attribute_increase' then raise exception 'Invalid selection.' using errcode='22023'; end if;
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
   when 'training' then record_data:=record_data||jsonb_build_object('category',item.definition->>'category','points',(selection->>'points')::integer,'attribute_increase',selection->'attribute_increase');
   else raise exception 'Invalid selection.' using errcode='22023';
  end case;
  if item.content_type='equipment' then select record_data||(r-'id'-'name') into record_data from jsonb_array_elements(current_state->collection) r where r->>'id'=instance::text; if record_data is null then record_data:=jsonb_build_object('id',instance,'name',item.definition->>'name','quantity',coalesce((item.definition->>'default_quantity')::integer,1),'weight',item.definition->'weight','status',coalesce(item.definition->'details'->>'state',''),'notes',''); end if; end if;
  normalized:=jsonb_build_object('collection',collection,'record',record_data);
 end if;
 delete from content_private.sheet_content where sheet_id=target and instance_id=instance;
 insert into content_private.sheet_content(sheet_id,system_id,instance_id,content_type,official_item_id,definition_snapshot,version_snapshot) values(target,item.system_id,instance,item.content_type,case when item.owner_id is null then item.id else null end,case when item.owner_id is not null then item.definition else null end,case when item.owner_id is not null then item.version else null end);
 result:=individualidades_private.save_character(target,expected,command,normalized);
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
declare actor uuid:=sheet_private.actor_id(); actor_email text; rev bigint; prior sheet_private.sheet_revisions%rowtype; obj jsonb; initial jsonb; collection text; rid uuid; formula_row jsonb; formula_key text; formula_seen text[]:='{}'; max_health_before numeric; max_health_after numeric; max_stamina_before numeric; max_stamina_after numeric; current_values jsonb; begin
 if actor is null or not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' or octet_length(changes::text)>200000 then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 select revision into rev from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from sheet_private.sheet_revisions r where r.sheet_id=target and r.command_id=command;
 if found then if prior.author_id<>actor or prior.change_data<>changes or prior.revision<>expected+1 then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_character(target); end if;
 if rev<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 initial:=individualidades_private.read_character(target)->'values';
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,initial||jsonb_build_object('sheet_id',target,'calculation_formulas','[]'::jsonb))).* on conflict do nothing;
 if changes ? 'calculation_formulas' then
  perform individualidades_private.validate_edit_object(changes,array['calculation_formulas']); obj:=changes->'calculation_formulas';
  if jsonb_typeof(obj)<>'array' or jsonb_array_length(obj)>400 then raise exception 'Invalid formulas.' using errcode='22023'; end if;
  for formula_row in select value from jsonb_array_elements(obj) loop
   perform individualidades_private.validate_edit_object(formula_row,array['key','formula']);
   formula_key:=formula_row->>'key';
   if jsonb_typeof(formula_row->'key')<>'string' or jsonb_typeof(formula_row->'formula')<>'string' or length(formula_key)>120 or length(formula_row->>'formula')>258 or (formula_key !~ '^(progression\.(level|proficiency|available_training_points)|resources\.(health_max|stamina_max|individuality_in_play)|combat\.(passive_defense|movement|dodge|block|attack_base|dc_base|attack|dc)|skills\.(acrobatics|athletics|performance|diplomacy|deception|dodge|fortitude|stealth|history|initiative|inspiration|intimidation|investigation|fight|medicine|perception|prediction|provocation|reflex|survival|tactics|technology|will)\.total|technique:[0-9a-fA-F-]{36}:(spaces\.(total|used|discount|additional|free)|range|area\.(radius|line|cone)|mode\.(basic|potent|extreme)\.(value|faces|pi)))$') or (formula_row->>'formula' !~ '^\{[^{}]+\}$') or (formula_row->>'formula' !~ '^[{}A-Za-z_0-9[:space:]+*/().,×÷−-]+$') or (formula_key like 'technique:%' and not exists(select 1 from individualidades_private.techniques t where t.sheet_id=target and lower(t.id::text)=lower(split_part(formula_key,':',2)))) or formula_key=any(formula_seen) then raise exception 'Invalid formulas.' using errcode='22023'; end if;
   formula_seen:=array_append(formula_seen,formula_key);
  end loop;
  update individualidades_private.character_sheets set calculation_formulas=obj where sheet_id=target;
 elsif changes ? 'values' then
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
 health_current=case when not(obj ? 'health_current') then health_current+greatest(0,(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial||obj)))[1]-(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial)))[1]) else health_current end,
 stamina_current=case when not(obj ? 'stamina_current') then stamina_current+greatest(0,(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial||obj)))[2]-(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial)))[2]) else stamina_current end where sheet_id=target;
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
 max_health_before:=(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial)))[1];
 max_stamina_before:=(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,initial)))[2];
 if changes ? 'removeId' then delete from individualidades_private.training_entries where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','category','points','attribute_increase']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'category' and jsonb_typeof(obj->'category') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'points' and jsonb_typeof(obj->'points') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attribute_increase' and obj->'attribute_increase'<>'null'::jsonb and (jsonb_typeof(obj->'attribute_increase')<>'string' or obj->>'attribute_increase' not in ('strength','speed','intelligence','charisma','constitution','technique','power')) then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.training_entries select (jsonb_populate_record(null::individualidades_private.training_entries,'{"name":"","category":"","points":0,"attribute_increase":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,category=excluded.category,points=excluded.points,attribute_increase=excluded.attribute_increase; end if;
 current_values:=individualidades_private.read_character(target)->'values';
 max_health_after:=(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,current_values)))[1];
 max_stamina_after:=(individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(target,current_values)))[2];
 update individualidades_private.character_sheets set health_current=health_current+(max_health_after-max_health_before) where sheet_id=target and health_current is not null;
 update individualidades_private.character_sheets set stamina_current=stamina_current+(max_stamina_after-max_stamina_before) where sheet_id=target and stamina_current is not null;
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
 if changes ? 'removeId' then delete from individualidades_private.techniques where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if; update individualidades_private.character_sheets set calculation_formulas=coalesce((select jsonb_agg(f.value) from jsonb_array_elements(calculation_formulas) f(value) where f.value->>'key' not like 'technique:'||rid::text||':%'),'[]'::jsonb) where sheet_id=target;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','action','range','duration','resistance','recharge','cost','archetype','effect_attribute','area','targets','requirements','payment','trigger','timing','closure','construction_review','construction','configuration']);
 if not obj ? 'configuration' then obj:=jsonb_set(obj,'{configuration}',coalesce((select configuration from individualidades_private.techniques where sheet_id=target and id=rid),'null'::jsonb)); end if;
 if not individualidades_private.validate_technique_configuration(obj->'configuration') then raise exception 'Invalid technique configuration.' using errcode='22023'; end if;
 if obj->'configuration'->>'attack_item_id' is not null and not exists(select 1 from individualidades_private.equipment e where e.sheet_id=target and e.id=(obj->'configuration'->>'attack_item_id')::uuid) then raise exception 'Attack item unavailable.' using errcode='22023'; end if;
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
 insert into individualidades_private.techniques select (jsonb_populate_record(null::individualidades_private.techniques,'{"name":"","description":"","grade":"","action":"","range":"","duration":"","resistance":"","recharge":"","cost":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,action=excluded.action,range=excluded.range,duration=excluded.duration,resistance=excluded.resistance,recharge=excluded.recharge,cost=excluded.cost,archetype=excluded.archetype,effect_attribute=excluded.effect_attribute,area=excluded.area,targets=excluded.targets,requirements=excluded.requirements,payment=excluded.payment,trigger=excluded.trigger,timing=excluded.timing,closure=excluded.closure,construction_review=excluded.construction_review,construction=excluded.construction,configuration=excluded.configuration; end if;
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

CREATE OR REPLACE FUNCTION individualidades_private.training_adjusted_values (
  target uuid,
  v      jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY INVOKER
  SET search_path TO ''
  AS $function$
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
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='291a8d66-c333-4d92-ad90-3b459d32264d' where t.sheet_id=target) then health_bonus:=health_bonus+level*5; end if;
 result:=jsonb_set(result,'{bonus_health}',to_jsonb(coalesce((v->>'bonus_health')::numeric,0)+health_bonus),false);
 return result;
end $function$;

REVOKE ALL ON FUNCTION "individualidades_private"."training_adjusted_values"(uuid, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."training_adjusted_values"(uuid, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."training_adjusted_values"(uuid, jsonb) TO "sheet_api";
