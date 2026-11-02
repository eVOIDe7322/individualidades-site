SET local check_function_bodies = off;

ALTER TABLE "individualidades_private"."techniques"
  ADD COLUMN "configuration" jsonb;

CREATE OR REPLACE FUNCTION individualidades_private.read_character (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare v jsonb; rev bigint; begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select revision into rev from sheet_private.sheets where id=target;
 select to_jsonb(c)-'sheet_id' into v from individualidades_private.character_sheets c where c.sheet_id=target;
 if v is null then select '{"character_name":"","campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"health_current":null,"health_temporary":0,"stamina_current":null,"stamina_temporary":0,"individuality_current":null,"individuality_maximum":null,"individuality_reserved":0,"individuality_temporary":0,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"variant":null,"personality":null,"personality_relationship":null,"personality_uses":0,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_skill":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0,"notes":null,"money":null,"popularity":null,"success_points":null,"available_creations":null}'::jsonb || jsonb_build_object('character_name',c.character_name,'experience',c.experience,'strength',c.strength,'speed',c.speed,'intelligence',c.intelligence,'charisma',c.charisma,'constitution',c.constitution,'technique',c.technique,'power',c.power,'training_points_received',c.training_points_received) into v from individualidades_private.initial_characters c where sheet_id=target; end if;
 return jsonb_build_object('revision',rev,'values',v,'skills',coalesce((select jsonb_agg(to_jsonb(k)-'sheet_id' order by k.id) from individualidades_private.skill_entries k where sheet_id=target),'[]'::jsonb),
 'conditions',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.conditions r where sheet_id=target),'[]'::jsonb),
 'damage_defenses',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.damage_defenses r where sheet_id=target),'[]'::jsonb),
 'qualities',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.qualities r where sheet_id=target),'[]'::jsonb),
 'defects',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.defects r where sheet_id=target),'[]'::jsonb),
 'training_entries',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.training_entries r where sheet_id=target),'[]'::jsonb),
 'equipment',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.equipment r where sheet_id=target),'[]'::jsonb),
 'techniques',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.techniques r where sheet_id=target),'[]'::jsonb),
 'talents',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.talents r where sheet_id=target),'[]'::jsonb),
 'chosen_abilities',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.chosen_abilities r where sheet_id=target),'[]'::jsonb));
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.resource_maximums (
  v jsonb
)
  RETURNS numeric[]
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
 with level as (select case when (v->>'experience')::bigint>=1350000 then 12 when (v->>'experience')::bigint>=660000 then 11 when (v->>'experience')::bigint>=325500 then 10 when (v->>'experience')::bigint>=162500 then 9 when (v->>'experience')::bigint>=80000 then 8 when (v->>'experience')::bigint>=38400 then 7 when (v->>'experience')::bigint>=18300 then 6 when (v->>'experience')::bigint>=8400 then 5 when (v->>'experience')::bigint>=3750 then 4 when (v->>'experience')::bigint>=1200 then 3 when (v->>'experience')::bigint>=300 then 2 else 1 end n)
 select array[floor(((v->>'strength')::numeric/2+(v->>'constitution')::numeric+1)*2+10+(n-1)*((v->>'constitution')::numeric+(v->>'strength')::numeric/2)+(v->>'bonus_health')::numeric),floor((v->>'constitution')::numeric/2+(v->>'power')::numeric+n+(v->>'bonus_stamina')::numeric)] from level;
$function$;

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

CREATE OR REPLACE FUNCTION individualidades_private.validate_technique_configuration (
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
declare k text; v jsonb;
begin
 if value is null or value='null'::jsonb then return true; end if;
 if jsonb_typeof(value)<>'object' or octet_length(value::text)>40000 or (select count(*) from jsonb_object_keys(value))<>31 or not value ?& array['version','range_mode','resolution','target_kind','duration_kind','payment_kind','application','equivalent','passive_mode','area_form','damage_type','movement_mode','benefit_test','control_direction','reaction_count','frequency','maintenance_interval','attack_item_id','attack_name','attack_damage','attack_source','cost_mode','efficiency','efficiency_source','manual_potent_cost','manual_extreme_cost','manual_result','manual_potent_result','manual_extreme_result','manual_reason','review_fields'] then return false; end if;
 for k,v in select * from jsonb_each(value) loop
 case k
 when 'version' then if v<>'1'::jsonb then return false; end if;
 when 'range_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('distance','body','personal','touch','attack','manual')) then return false; end if;
 when 'resolution' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('attack','resistance','none','manual')) then return false; end if;
 when 'target_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('self','creature','ally','position','area','object','manual')) then return false; end if;
 when 'duration_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('instant','lasting','sustained','concentrated','manual')) then return false; end if;
 when 'payment_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('consumption','reserve','continuous','manual')) then return false; end if;
 when 'application' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('damage','barrier','rd','support','movement','control','healing','structure','manual')) then return false; end if;
 when 'equivalent' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('disparo','barreira','reforco','suporte','mobilidade','cura','controle','criacao')) then return false; end if;
 when 'passive_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('natural','reserve','conditional','reactive','automatic')) then return false; end if;
 when 'area_form' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('Raio','Linha','Cone')) then return false; end if;
 when 'control_direction' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('push','pull','both','manual')) then return false; end if;
 when 'damage_type' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>160 then return false; end if;
 when 'movement_mode' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'benefit_test' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'frequency' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'maintenance_interval' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'attack_name' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>160 then return false; end if;
 when 'attack_damage' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'attack_source' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'efficiency_source' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'manual_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'manual_potent_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'manual_extreme_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'manual_reason' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'cost_mode' then if v not in ('"standard"'::jsonb,'"manual"'::jsonb) then return false; end if;
 when 'reaction_count','efficiency' then if jsonb_typeof(v)<>'number' or (v#>>'{}')::numeric<>trunc((v#>>'{}')::numeric) or (v#>>'{}')::numeric not between (case when k='reaction_count' then 1 else 0 end) and (case when k='reaction_count' then 3 else 32 end) then return false; end if;
 when 'manual_potent_cost','manual_extreme_cost' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'number' or (v#>>'{}')::numeric<>trunc((v#>>'{}')::numeric) or (v#>>'{}')::numeric not between 0 and 2147483647) then return false; end if;
 when 'attack_item_id' then if v<>'null'::jsonb then if jsonb_typeof(v)<>'string' then return false; end if; perform (v#>>'{}')::uuid; end if;
 when 'review_fields' then if jsonb_typeof(v)<>'array' or jsonb_array_length(v)>8 or exists(select 1 from jsonb_array_elements(v) f where f not in ('"range_mode"'::jsonb,'"resolution"'::jsonb,'"target_kind"'::jsonb,'"duration_kind"'::jsonb,'"payment_kind"'::jsonb,'"application"'::jsonb,'"attack"'::jsonb,'"modifications"'::jsonb)) or (select count(distinct f) from jsonb_array_elements(v) f)<>jsonb_array_length(v) then return false; end if;
 else return false;
 end case;
 end loop;
 if (value->>'efficiency')::integer>0 and length(btrim(value->>'efficiency_source'))=0 then return false; end if;
 return true;
exception when others then return false;
end $function$;

-- Ownership transfer only; runtime role must not retain DDL privileges.
GRANT CREATE ON SCHEMA individualidades_private TO sheet_api;
ALTER FUNCTION "individualidades_private"."validate_technique_configuration"(jsonb) OWNER TO "sheet_api";
REVOKE CREATE ON SCHEMA individualidades_private FROM sheet_api;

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
  if jsonb_typeof(e)<>'object' or (select count(*) from jsonb_object_keys(e)) not between 3 and 4 or exists(select 1 from jsonb_object_keys(e) key where key not in ('kind','source','spaces','limitation_type')) or (e ? 'limitation_type' and (e->>'kind'<>'limitation' or jsonb_typeof(e->'limitation_type')<>'string' or e->>'limitation_type' not in ('recarga','preparacao','imobilidade','membro','concentracao','autodano','pe','pi','ambiente','pessoal','alvo','exposicao','perda'))) or not e ?& array['kind','source','spaces'] or jsonb_typeof(e->'kind')<>'string' or e->>'kind' not in ('limitation','improvement') or jsonb_typeof(e->'source')<>'string' or length(btrim(e->>'source')) not between 1 and 1000 or jsonb_typeof(e->'spaces')<>'number' or (e->>'spaces')::numeric<>trunc((e->>'spaces')::numeric) or (e->>'spaces')::numeric not between 1 and (case when e->>'kind'='limitation' then 3 else 1000 end) then return false; end if;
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

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_configuration"(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."validate_technique_configuration"(jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_technique_configuration"(jsonb) TO "sheet_api";

ALTER TABLE "individualidades_private"."techniques"
  ADD CONSTRAINT "techniques_configuration_check" CHECK (individualidades_private.validate_technique_configuration(configuration));
