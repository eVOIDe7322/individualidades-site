-- RQ-006: Core concurrency/history and concrete Individualidades editing.
grant create on schema sheet_private,individualidades_private to sheet_api;
alter table sheet_private.sheets add column revision bigint not null default 0 check(revision>=0);
create function sheet_private.can_edit_sheet(target uuid) returns boolean language sql stable security definer set search_path='' as $$ select sheet_private.can_read_sheet(target) and exists(select 1 from sheet_private.sheet_members m where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and m.role in ('OWNER','EDITOR')); $$;
alter function sheet_private.can_edit_sheet(uuid) owner to sheet_api;
revoke all on function sheet_private.can_edit_sheet(uuid) from public,anon,authenticated,service_role;
grant execute on function sheet_private.can_edit_sheet(uuid) to sheet_api;
grant execute on function sheet_private.can_read_sheet(uuid) to sheet_api;
grant update(revision,updated_at) on sheet_private.sheets to sheet_api;
create policy sheets_api_update on sheet_private.sheets for update to sheet_api using(sheet_private.can_edit_sheet(id)) with check(sheet_private.can_edit_sheet(id));
create table sheet_private.sheet_revisions (sheet_id uuid not null references sheet_private.sheets(id), revision bigint not null, author_id uuid not null references auth.users(id), command_id uuid not null, occurred_at timestamptz not null default now(), change_data jsonb not null check(jsonb_typeof(change_data)='object'), primary key(sheet_id,revision), unique(sheet_id,command_id));
alter table sheet_private.sheet_revisions enable row level security;
alter table sheet_private.sheet_revisions force row level security;
create policy revisions_api_read on sheet_private.sheet_revisions for select to sheet_api using(sheet_private.can_edit_sheet(sheet_id));
create policy revisions_api_insert on sheet_private.sheet_revisions for insert to sheet_api with check(sheet_private.can_edit_sheet(sheet_id) and author_id=(select sheet_private.actor_id()));
revoke all on sheet_private.sheet_revisions from public,anon,authenticated,service_role;
grant select,insert on sheet_private.sheet_revisions to sheet_api;
create table individualidades_private.character_sheets (sheet_id uuid primary key references sheet_private.sheets(id),
 character_name text not null check(character_name<>'' and character_name=sheet_private.normalize_sheet_name(character_name) and sheet_private.name_length_utf16(character_name)<=160),
 campaign text check(length(campaign)<=1000),
 experience bigint not null default 0 check(experience between 0 and 9007199254740991),
 strength integer not null default 1,
 speed integer not null default 1,
 intelligence integer not null default 1,
 charisma integer not null default 1,
 constitution integer not null default 1,
 technique integer not null default 1,
 power integer not null default 1,
 training_points_received integer not null default 25 check(training_points_received>=0),
 health_current numeric check(health_current between -9007199254740991 and 9007199254740991),
 health_temporary integer not null default 0 check(health_temporary>=0),
 stamina_current numeric check(stamina_current between -9007199254740991 and 9007199254740991),
 stamina_temporary integer not null default 0 check(stamina_temporary>=0),
 individuality_current numeric check(individuality_current between -9007199254740991 and 9007199254740991),
 individuality_maximum integer check(individuality_maximum>=0),
 individuality_reserved integer not null default 0 check(individuality_reserved>=0),
 individuality_temporary integer not null default 0 check(individuality_temporary>=0),
 bonus_passive_defense integer not null default 0,
 bonus_movement numeric not null default 0 check(bonus_movement between -9007199254740991 and 9007199254740991),
 bonus_dodge integer not null default 0,
 bonus_block integer not null default 0,
 bonus_health integer not null default 0,
 bonus_stamina integer not null default 0,
 specialization text check(specialization in ('ofensiva','tatica','suporte')),
 focus text check(focus in ('vanguarda','duelista','artilheiro','atirador','escaramucador','controlador','guardiao','amparador','estrategista')),
 variant text check(length(variant)<=1000),
 personality text check(length(personality)<=1000),
 personality_relationship text check(length(personality_relationship)<=20000),
 personality_uses integer not null default 0 check(personality_uses>=0),
 concept text check(length(concept)<=20000),
 limits text check(length(limits)<=20000),
 source text check(length(source)<=1000),
 recovery text check(length(recovery)<=1000),
 conversion text check(length(conversion)<=1000),
 attack_skill text check(attack_skill in ('acrobatics','athletics','performance','diplomacy','deception','dodge','fortitude','stealth','history','initiative','inspiration','intimidation','investigation','fight','medicine','perception','prediction','provocation','reflex','survival','tactics','technology','will')),
 attack_attribute text check(attack_attribute in ('strength','speed','intelligence','charisma','constitution','technique','power')),
 dc_attribute text check(dc_attribute in ('strength','speed','intelligence','charisma','constitution','technique','power')),
 attack_bonus integer not null default 0,
 dc_bonus integer not null default 0,
 notes text check(length(notes)<=20000),
 money numeric check(money between -9007199254740991 and 9007199254740991),
 popularity integer,
 success_points integer check(success_points>=0),
 available_creations integer check(available_creations>=0),
 check(focus is null or (specialization is not null and ((specialization='ofensiva' and focus in ('vanguarda','duelista','artilheiro')) or (specialization='tatica' and focus in ('atirador','escaramucador','controlador')) or (specialization='suporte' and focus in ('guardiao','amparador','estrategista'))))) );
alter table individualidades_private.character_sheets enable row level security;
alter table individualidades_private.character_sheets force row level security;
create policy character_sheets_read on individualidades_private.character_sheets for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy character_sheets_write on individualidades_private.character_sheets for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.character_sheets from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.character_sheets to sheet_api;
create table individualidades_private.conditions (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 effect text not null default '' check(length(effect)<=20000),
 source text not null default '' check(length(source)<=1000),
 duration text not null default '' check(length(duration)<=1000),
 primary key(sheet_id,id));
alter table individualidades_private.conditions enable row level security;
alter table individualidades_private.conditions force row level security;
create policy conditions_read on individualidades_private.conditions for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy conditions_write on individualidades_private.conditions for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.conditions from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.conditions to sheet_api;
create table individualidades_private.damage_defenses (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 context text not null check(context<>'' and context=sheet_private.normalize_sheet_name(context) and sheet_private.name_length_utf16(context)<=160),
 rd integer not null default 0 check(rd>=0),
 resistant boolean not null default false,
 immune boolean not null default false,
 primary key(sheet_id,id));
alter table individualidades_private.damage_defenses enable row level security;
alter table individualidades_private.damage_defenses force row level security;
create policy damage_defenses_read on individualidades_private.damage_defenses for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy damage_defenses_write on individualidades_private.damage_defenses for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.damage_defenses from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.damage_defenses to sheet_api;
create table individualidades_private.qualities (sheet_id uuid not null references sheet_private.sheets(id),
 applications text check(length(applications)<=20000),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 description text not null default '' check(length(description)<=20000),
 grade text not null default '' check(length(grade)<=32),
 primary key(sheet_id,id));
alter table individualidades_private.qualities enable row level security;
alter table individualidades_private.qualities force row level security;
create policy qualities_read on individualidades_private.qualities for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy qualities_write on individualidades_private.qualities for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.qualities from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.qualities to sheet_api;
create table individualidades_private.defects (sheet_id uuid not null references sheet_private.sheets(id),
 trigger text check(length(trigger)<=20000),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 description text not null default '' check(length(description)<=20000),
 grade text not null default '' check(length(grade)<=32),
 primary key(sheet_id,id));
alter table individualidades_private.defects enable row level security;
alter table individualidades_private.defects force row level security;
create policy defects_read on individualidades_private.defects for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy defects_write on individualidades_private.defects for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.defects from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.defects to sheet_api;
create table individualidades_private.training_entries (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 category text not null default '' check(length(category)<=1000),
 points integer not null default 0 check(points>=0),
 primary key(sheet_id,id));
alter table individualidades_private.training_entries enable row level security;
alter table individualidades_private.training_entries force row level security;
create policy training_entries_read on individualidades_private.training_entries for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy training_entries_write on individualidades_private.training_entries for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.training_entries from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.training_entries to sheet_api;
create table individualidades_private.equipment (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 quantity integer not null default 1 check(quantity>=0),
 weight numeric check(weight>=0 and weight between -9007199254740991 and 9007199254740991),
 status text not null default '' check(length(status)<=1000),
 notes text not null default '' check(length(notes)<=20000),
 primary key(sheet_id,id));
alter table individualidades_private.equipment enable row level security;
alter table individualidades_private.equipment force row level security;
create policy equipment_read on individualidades_private.equipment for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy equipment_write on individualidades_private.equipment for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.equipment from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.equipment to sheet_api;
create table individualidades_private.techniques (sheet_id uuid not null references sheet_private.sheets(id),
 archetype text check(length(archetype)<=20000),
 effect_attribute text check(length(effect_attribute)<=20000),
 area text check(length(area)<=20000),
 targets text check(length(targets)<=20000),
 requirements text check(length(requirements)<=20000),
 payment text check(length(payment)<=20000),
 trigger text check(length(trigger)<=20000),
 timing text check(length(timing)<=20000),
 closure text check(length(closure)<=20000),
 construction_review text check(length(construction_review)<=20000),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 description text not null default '' check(length(description)<=20000),
 grade text not null default '' check(length(grade)<=32),
 action text not null default '' check(length(action)<=1000),
 range text not null default '' check(length(range)<=1000),
 duration text not null default '' check(length(duration)<=1000),
 resistance text not null default '' check(length(resistance)<=1000),
 recharge text not null default '' check(length(recharge)<=1000),
 cost integer not null default 0 check(cost>=0),
 primary key(sheet_id,id));
alter table individualidades_private.techniques enable row level security;
alter table individualidades_private.techniques force row level security;
create policy techniques_read on individualidades_private.techniques for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy techniques_write on individualidades_private.techniques for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.techniques from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.techniques to sheet_api;
create table individualidades_private.talents (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 description text not null default '' check(length(description)<=20000),
 source text not null default '' check(length(source)<=1000),
 remaining_uses integer check(remaining_uses>=0),
 primary key(sheet_id,id));
alter table individualidades_private.talents enable row level security;
alter table individualidades_private.talents force row level security;
create policy talents_read on individualidades_private.talents for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy talents_write on individualidades_private.talents for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.talents from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.talents to sheet_api;
create table individualidades_private.chosen_abilities (sheet_id uuid not null references sheet_private.sheets(id),
 id uuid not null, created_at timestamptz not null default now(),
 name text not null check(name<>'' and name=sheet_private.normalize_sheet_name(name) and sheet_private.name_length_utf16(name)<=160),
 description text not null default '' check(length(description)<=20000),
 source text not null default '' check(length(source)<=1000),
 remaining_uses integer check(remaining_uses>=0),
 primary key(sheet_id,id));
alter table individualidades_private.chosen_abilities enable row level security;
alter table individualidades_private.chosen_abilities force row level security;
create policy chosen_abilities_read on individualidades_private.chosen_abilities for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy chosen_abilities_write on individualidades_private.chosen_abilities for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.chosen_abilities from public,anon,authenticated,service_role;
grant select,insert,update,delete on individualidades_private.chosen_abilities to sheet_api;
create table individualidades_private.skill_entries (sheet_id uuid not null references sheet_private.sheets(id), id text not null check(id in ('acrobatics','athletics','performance','diplomacy','deception','dodge','fortitude','stealth','history','initiative','inspiration','intimidation','investigation','fight','medicine','perception','prediction','provocation','reflex','survival','tactics','technology','will')), trained boolean not null, others integer not null, primary key(sheet_id,id));
alter table individualidades_private.skill_entries enable row level security;
alter table individualidades_private.skill_entries force row level security;
create policy skills_read on individualidades_private.skill_entries for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy skills_write on individualidades_private.skill_entries for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on individualidades_private.skill_entries from public,anon,authenticated,service_role;
grant select,insert,update on individualidades_private.skill_entries to sheet_api;
create function individualidades_private.read_character(target uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$ declare v jsonb; rev bigint; begin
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
end $$;
alter function individualidades_private.read_character(uuid) owner to sheet_api;
revoke all on function individualidades_private.read_character(uuid) from public,anon,service_role;
grant execute on function individualidades_private.read_character(uuid) to authenticated,sheet_api;
create function public.read_individualidades_sheet(sheet_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$ select individualidades_private.read_catalog_sheet(sheet_id); $$;
revoke all on function public.read_individualidades_sheet(uuid) from public,anon,service_role;
grant execute on function public.read_individualidades_sheet(uuid) to authenticated;
create function individualidades_private.validate_edit_object(obj jsonb, allowed text[]) returns void language plpgsql immutable set search_path='' as $$ begin if jsonb_typeof(obj)<>'object' or exists(select 1 from jsonb_object_keys(obj) k where not k=any(allowed)) then raise exception 'Invalid request.' using errcode='22023'; end if; end $$;
revoke all on function individualidades_private.validate_edit_object(jsonb,text[]) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.validate_edit_object(jsonb,text[]) to sheet_api;
create function individualidades_private.resource_maximums(v jsonb) returns numeric[] language sql immutable set search_path='' as $$
 with level as (select case when (v->>'experience')::bigint>=1350000 then 12 when (v->>'experience')::bigint>=660000 then 11 when (v->>'experience')::bigint>=325500 then 10 when (v->>'experience')::bigint>=162500 then 9 when (v->>'experience')::bigint>=80000 then 8 when (v->>'experience')::bigint>=38400 then 7 when (v->>'experience')::bigint>=18300 then 6 when (v->>'experience')::bigint>=8400 then 5 when (v->>'experience')::bigint>=3750 then 4 when (v->>'experience')::bigint>=1200 then 3 when (v->>'experience')::bigint>=300 then 2 else 1 end n)
 select array[floor(((v->>'strength')::numeric/2+(v->>'constitution')::numeric+1)*2+10+(n-1)*((v->>'constitution')::numeric+(v->>'strength')::numeric/2)+(v->>'bonus_health')::numeric),floor((v->>'constitution')::numeric/2+(v->>'power')::numeric+n+(v->>'bonus_stamina')::numeric)] from level;
$$;
revoke all on function individualidades_private.resource_maximums(jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.resource_maximums(jsonb) to sheet_api;

create function individualidades_private.save_character(target uuid, expected bigint, command uuid, changes jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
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
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','action','range','duration','resistance','recharge','cost','archetype','effect_attribute','area','targets','requirements','payment','trigger','timing','closure','construction_review']);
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
 insert into individualidades_private.techniques select (jsonb_populate_record(null::individualidades_private.techniques,'{"name":"","description":"","grade":"","action":"","range":"","duration":"","resistance":"","recharge":"","cost":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,action=excluded.action,range=excluded.range,duration=excluded.duration,resistance=excluded.resistance,recharge=excluded.recharge,cost=excluded.cost,archetype=excluded.archetype,effect_attribute=excluded.effect_attribute,area=excluded.area,targets=excluded.targets,requirements=excluded.requirements,payment=excluded.payment,trigger=excluded.trigger,timing=excluded.timing,closure=excluded.closure,construction_review=excluded.construction_review; end if;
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
end $$;
alter function individualidades_private.save_character(uuid,bigint,uuid,jsonb) owner to sheet_api;
revoke all on function individualidades_private.save_character(uuid,bigint,uuid,jsonb) from public,anon,service_role;
grant execute on function individualidades_private.save_character(uuid,bigint,uuid,jsonb) to authenticated;
create function public.save_individualidades_sheet(sheet_id uuid,expected_revision bigint,command_id uuid,changes jsonb) returns jsonb language sql volatile security invoker set search_path='' as $$ select individualidades_private.save_catalog_sheet(sheet_id,expected_revision,command_id,changes); $$;
revoke all on function public.save_individualidades_sheet(uuid,bigint,uuid,jsonb) from public,anon,service_role;
grant execute on function public.save_individualidades_sheet(uuid,bigint,uuid,jsonb) to authenticated;
create function sheet_private.read_history(target uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$ begin if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if; return coalesce((select jsonb_agg(to_jsonb(h) order by revision desc) from (select revision,author_id,occurred_at,change_data from sheet_private.sheet_revisions where sheet_id=target order by revision desc limit 100)h),'[]'::jsonb); end $$;
alter function sheet_private.read_history(uuid) owner to sheet_api;
revoke all on function sheet_private.read_history(uuid) from public,anon,service_role;
grant usage on schema sheet_private to authenticated;
grant execute on function sheet_private.read_history(uuid) to authenticated;
create function public.read_sheet_history(sheet_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$ select sheet_private.read_history(sheet_id); $$;
revoke all on function public.read_sheet_history(uuid) from public,anon,service_role;
grant execute on function public.read_sheet_history(uuid) to authenticated;
revoke create on schema sheet_private,individualidades_private from sheet_api;
