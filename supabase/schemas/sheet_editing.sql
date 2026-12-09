grant create on schema individualidades_private to sheet_api;
-- RQ-015: closed versioned inputs in the concrete RPG table, never a Core payload.
create function individualidades_private.validate_technique_configuration(value jsonb) returns boolean language plpgsql immutable set search_path='' as $$
declare k text; v jsonb;
begin
 if value is null or value='null'::jsonb then return true; end if;
 if jsonb_typeof(value)<>'object' or octet_length(value::text)>100000 or (select count(*) from jsonb_object_keys(value)) not between 31 and 33 or exists(select 1 from jsonb_object_keys(value) as candidate(key) where candidate.key not in ('extreme_consequence','reserve_active') and not candidate.key=any(array['version','range_mode','resolution','target_kind','duration_kind','payment_kind','application','equivalent','passive_mode','area_form','damage_type','movement_mode','benefit_test','control_direction','reaction_count','frequency','maintenance_interval','attack_item_id','attack_name','attack_damage','attack_source','cost_mode','efficiency','efficiency_source','manual_potent_cost','manual_extreme_cost','manual_result','manual_potent_result','manual_extreme_result','manual_reason','review_fields'])) or not value ?& array['version','range_mode','resolution','target_kind','duration_kind','payment_kind','application','equivalent','passive_mode','area_form','damage_type','movement_mode','benefit_test','control_direction','reaction_count','frequency','maintenance_interval','attack_item_id','attack_name','attack_damage','attack_source','cost_mode','efficiency','efficiency_source','manual_potent_cost','manual_extreme_cost','manual_result','manual_potent_result','manual_extreme_result','manual_reason','review_fields'] then return false; end if;
 for k,v in select * from jsonb_each(value) loop
 case k
 when 'version' then if v<>'1'::jsonb then return false; end if;
 when 'range_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('distance','body','personal','touch','attack','manual')) then return false; end if;
 when 'resolution' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('attack','resistance','none','manual')) then return false; end if;
 when 'target_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('self','creature','ally','position','area','object','manual')) then return false; end if;
 when 'duration_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('instant','lasting','sustained','concentrated','permanent','manual')) then return false; end if;
 when 'payment_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('consumption','reserve','continuous','manual')) then return false; end if;
 when 'application' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('damage','barrier','rd','support','movement','control','healing','structure','manual')) then return false; end if;
 when 'equivalent' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('disparo','barreira','reforco','suporte','mobilidade','cura','controle','criacao')) then return false; end if;
 when 'passive_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('natural','reserve','conditional','reactive','automatic')) then return false; end if;
 when 'reserve_active' then if jsonb_typeof(v)<>'boolean' then return false; end if;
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
 when 'extreme_consequence' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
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
end $$;
revoke all on function individualidades_private.validate_technique_configuration(jsonb) from public,anon,authenticated,service_role;
alter function individualidades_private.validate_technique_configuration(jsonb) owner to sheet_api;
-- RQ-014: bounded module construction; legacy records remain NULL.
create function individualidades_private.validate_technique_construction(value jsonb) returns boolean language plpgsql immutable set search_path='' as $$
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
end $$;
revoke all on function individualidades_private.validate_technique_construction(jsonb) from public,anon,authenticated,service_role;
alter function individualidades_private.validate_technique_construction(jsonb) owner to sheet_api;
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
 calculation_formulas jsonb not null default '[]'::jsonb check(jsonb_typeof(calculation_formulas)='array' and jsonb_array_length(calculation_formulas)<=400),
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
 attribute_increase text check(attribute_increase is null or attribute_increase in ('strength','speed','intelligence','charisma','constitution','technique','power')),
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
 construction jsonb check(individualidades_private.validate_technique_construction(construction)),
 configuration jsonb check(individualidades_private.validate_technique_configuration(configuration)),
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
create function individualidades_private.read_character(target uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$ declare v jsonb; rev bigint; formulas jsonb; begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select revision into rev from sheet_private.sheets where id=target;
 select to_jsonb(c)-'sheet_id' into v from individualidades_private.character_sheets c where c.sheet_id=target;
 if v is null then select '{"character_name":"","campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"health_current":null,"health_temporary":0,"stamina_current":null,"stamina_temporary":0,"individuality_current":null,"individuality_maximum":null,"individuality_reserved":0,"individuality_temporary":0,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"variant":null,"personality":null,"personality_relationship":null,"personality_uses":0,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_skill":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0,"notes":null,"money":null,"popularity":null,"success_points":null,"available_creations":null}'::jsonb || jsonb_build_object('character_name',c.character_name,'experience',c.experience,'strength',c.strength,'speed',c.speed,'intelligence',c.intelligence,'charisma',c.charisma,'constitution',c.constitution,'technique',c.technique,'power',c.power,'training_points_received',c.training_points_received) into v from individualidades_private.initial_characters c where sheet_id=target; end if;
 formulas:=coalesce(v->'calculation_formulas','[]'::jsonb); v:=v-'calculation_formulas';
 return jsonb_build_object('revision',rev,'values',v,'calculation_formulas',formulas,'skills',coalesce((select jsonb_agg(to_jsonb(k)-'sheet_id' order by k.id) from individualidades_private.skill_entries k where sheet_id=target),'[]'::jsonb),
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
create function individualidades_private.training_adjusted_values(target uuid, v jsonb) returns jsonb language plpgsql stable set search_path='' as $$
declare strength_bonus integer:=0; speed_bonus integer:=0; intelligence_bonus integer:=0; charisma_bonus integer:=0; constitution_bonus integer:=0; technique_bonus integer:=0; power_bonus integer:=0; constitution_value numeric; level numeric; health_bonus numeric:=0; result jsonb:=v; formulas jsonb; variables jsonb;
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
 select coalesce(jsonb_object_agg(entry->>'key', entry->'formula'), '{}'::jsonb) into formulas
 from jsonb_array_elements(coalesce(v->'calculation_formulas', '[]'::jsonb)) entry;
 variables:=individualidades_private.sheet_formula_variables(result, formulas);
 constitution_value:=(variables->>'CON')::numeric;
 level:=(variables->>'NVL')::numeric;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='88d51171-bfe5-4795-ab50-838c41eaa68c' where t.sheet_id=target) then health_bonus:=health_bonus+constitution_value*2; end if;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='291a8d66-c333-4d92-ad90-3b459d32264d' where t.sheet_id=target) then health_bonus:=health_bonus+level*3; end if;
 result:=result||jsonb_build_object('formula_variables', variables, 'formulas', formulas);
 result:=jsonb_set(result,'{bonus_health}',to_jsonb(coalesce(
   individualidades_private.evaluate_formula(formulas->>'bonuses.health', (v->>'bonus_health')::double precision, variables, false),
   (v->>'bonus_health')::double precision, 0) + health_bonus::double precision), false);
 return jsonb_set(result, '{bonus_stamina}', to_jsonb(coalesce(
   individualidades_private.evaluate_formula(formulas->>'bonuses.stamina', (v->>'bonus_stamina')::double precision, variables, false),
   (v->>'bonus_stamina')::double precision, 0) + 2 * (
   select least(4, count(*))
   from individualidades_private.training_entries t
   join content_private.sheet_content c
     on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training'
   where t.sheet_id=target and c.official_item_id='76157bd9-e2f8-55e6-bca4-3cf7a1d8d773'
 )), false);
end $$;
revoke all on function individualidades_private.training_adjusted_values(uuid,jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.training_adjusted_values(uuid,jsonb) to sheet_api;
create function individualidades_private.resource_maximums(v jsonb) returns numeric[] language sql immutable set search_path='' as $$
 with context as (
   select coalesce((v#>>'{formula_variables,NVL}')::double precision,
          individualidades_private.level_from_xp((v->>'experience')::bigint)) as level,
          coalesce((v#>>'{formula_variables,FOR}')::double precision, (v->>'strength')::double precision) / 2 as half_strength,
          coalesce((v#>>'{formula_variables,CON}')::double precision, (v->>'constitution')::double precision) as constitution,
          coalesce((v#>>'{formula_variables,POD}')::double precision, (v->>'power')::double precision) as power
 ), maximums as (
   select floor((half_strength + constitution + 1) * 2 + 10
     + (level - 1) * (constitution + half_strength) + (v->>'bonus_health')::double precision) as health,
     floor((case when level=1 then constitution / 2 + power + 1 else level + constitution / 2 + power end)
     + (v->>'bonus_stamina')::double precision) as stamina
   from context
 )
 select array[
   coalesce(individualidades_private.evaluate_formula(v#>>'{formulas,resources.health_max}', health, v->'formula_variables', true), health)::numeric,
   coalesce(individualidades_private.evaluate_formula(v#>>'{formulas,resources.stamina_max}', stamina, v->'formula_variables', true), stamina)::numeric
 ] from maximums;
$$;
revoke all on function individualidades_private.resource_maximums(jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.resource_maximums(jsonb) to sheet_api;

create function individualidades_private.save_character(target uuid, expected bigint, command uuid, changes jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; rev bigint; prior sheet_private.sheet_revisions%rowtype; obj jsonb; initial jsonb; collection text; rid uuid; formula_row jsonb; formula_key text; formula_seen text[]:='{}'; maximums_before numeric[]; maximums_after numeric[]; current_values jsonb;
 initial_state jsonb; previous_formulas jsonb; next_formulas jsonb; formula_inputs jsonb; begin
 if actor is null or not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' or octet_length(changes::text)>200000 then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 select revision into rev from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from sheet_private.sheet_revisions r where r.sheet_id=target and r.command_id=command;
 if found then if prior.author_id<>actor or prior.change_data<>changes or prior.revision<>expected+1 then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_character(target); end if;
 if rev<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 initial_state:=individualidades_private.read_character(target);
 initial:=initial_state->'values';
 previous_formulas:=initial_state->'calculation_formulas';
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,initial||jsonb_build_object('sheet_id',target,'calculation_formulas','[]'::jsonb))).* on conflict do nothing;
 if changes ? 'calculation_formulas' then
  perform individualidades_private.validate_edit_object(changes,array['calculation_formulas']); obj:=changes->'calculation_formulas';
  if jsonb_typeof(obj)<>'array' or jsonb_array_length(obj)>400 then raise exception 'Invalid formulas.' using errcode='22023'; end if;
  for formula_row in select value from jsonb_array_elements(obj) loop
   perform individualidades_private.validate_edit_object(formula_row,array['key','formula']);
   formula_key:=formula_row->>'key';
   if jsonb_typeof(formula_row->'key')<>'string' or jsonb_typeof(formula_row->'formula')<>'string' or length(formula_key)>120 or length(formula_row->>'formula')>258 or (formula_key !~ '^(attributes\.(strength|speed|intelligence|charisma|constitution|technique|power)|progression\.(level|proficiency|available_training_points)|resources\.(health_max|stamina_max|individuality_reserved|individuality_passive|individuality_in_play)|combat\.(passive_defense|movement|dodge|block|attack_base|dc_base|attack|dc)|bonuses\.(passive_defense|movement|dodge|block|health|stamina)|skills\.(acrobatics|athletics|performance|diplomacy|deception|dodge|fortitude|stealth|history|initiative|inspiration|intimidation|investigation|fight|medicine|perception|prediction|provocation|reflex|survival|tactics|technology|will)\.total|technique:[0-9a-fA-F-]{36}:(spaces\.(total|used|discount|additional|free)|range|area\.(radius|line|cone)|mode\.(basic|potent|extreme)\.(value|faces|pi)))$') or (formula_row->>'formula' !~ '^\{[^{}]+\}$') or (formula_row->>'formula' !~ '^[{}A-Za-z_0-9[:space:]+*/().,×÷−-]+$') or (formula_key like 'technique:%' and not exists(select 1 from individualidades_private.techniques t where t.sheet_id=target and lower(t.id::text)=lower(split_part(formula_key,':',2)))) or formula_key=any(formula_seen) then raise exception 'Invalid formulas.' using errcode='22023'; end if;
   formula_seen:=array_append(formula_seen,formula_key);
  end loop;
  for formula_row in
    select entry from jsonb_array_elements(obj) entry
    where entry->>'key' like 'bonuses.%' and not (previous_formulas @> jsonb_build_array(entry))
  loop
    if formula_inputs is null then
      formula_inputs:=individualidades_private.training_adjusted_values(target, initial || jsonb_build_object('calculation_formulas', obj));
    end if;
    if individualidades_private.evaluate_formula(formula_row->>'formula',
      (initial->>('bonus_' || split_part(formula_row->>'key', '.', 2)))::double precision,
      formula_inputs->'formula_variables', false) is null then
      raise exception 'Invalid bonus formula.' using errcode='22023';
    end if;
  end loop;

  if exists(select 1 from jsonb_array_elements(previous_formulas || obj) entry
    where entry->>'key' in ('bonuses.health', 'bonuses.stamina')) then
    maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
      target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
    maximums_after:=individualidades_private.resource_maximums(coalesce(formula_inputs,
      individualidades_private.training_adjusted_values(target, initial || jsonb_build_object('calculation_formulas', obj))));
    update individualidades_private.character_sheets set
      health_current=health_current + greatest(0, maximums_after[1] - maximums_before[1]),
      stamina_current=stamina_current + greatest(0, maximums_after[2] - maximums_before[2])
    where sheet_id=target;
  end if;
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
 select coalesce(jsonb_agg(entry order by ord), '[]'::jsonb) into next_formulas
 from jsonb_array_elements(previous_formulas) with ordinality as entries(entry, ord)
 where entry->>'key' not like 'bonuses.%' or not (obj ? ('bonus_' || split_part(entry->>'key', '.', 2)));
 maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
 maximums_after:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || obj || jsonb_build_object('calculation_formulas', next_formulas)));
 update individualidades_private.character_sheets set
   calculation_formulas=next_formulas,
   health_current=case when not(obj ? 'health_current') then health_current + greatest(0, maximums_after[1] - maximums_before[1]) else health_current end,
   stamina_current=case when not(obj ? 'stamina_current') then stamina_current + greatest(0, maximums_after[2] - maximums_before[2]) else stamina_current end
 where sheet_id=target;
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
 maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
 if changes ? 'removeId' then delete from individualidades_private.training_entries where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','category','points','attribute_increase']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'category' and jsonb_typeof(obj->'category') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'points' and jsonb_typeof(obj->'points') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attribute_increase' and obj->'attribute_increase'<>'null'::jsonb and (jsonb_typeof(obj->'attribute_increase')<>'string' or obj->>'attribute_increase' not in ('strength','speed','intelligence','charisma','constitution','technique','power')) then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.training_entries select (jsonb_populate_record(null::individualidades_private.training_entries,'{"name":"","category":"","points":0,"attribute_increase":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,category=excluded.category,points=excluded.points,attribute_increase=excluded.attribute_increase; end if;
 current_values:=individualidades_private.read_character(target)->'values';
 maximums_after:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, current_values || jsonb_build_object('calculation_formulas', previous_formulas)));
 update individualidades_private.character_sheets set
   health_current=health_current + (maximums_after[1] - maximums_before[1]),
   stamina_current=stamina_current + (maximums_after[2] - maximums_before[2])
 where sheet_id=target and (health_current is not null or stamina_current is not null);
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
