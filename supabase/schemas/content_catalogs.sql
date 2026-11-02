-- RQ-007: generic ownership and Sheet snapshots; payload validation/selection is module-specific.
create schema if not exists content_private;
revoke all on schema content_private from public,anon,authenticated,service_role;
grant usage,create on schema content_private to sheet_api;
grant create on schema individualidades_private to sheet_api;
create table content_private.items (
 id uuid primary key, system_id text not null references sheet_private.rpg_systems(id), content_type text not null check(length(content_type) between 1 and 80),
 owner_id uuid references auth.users(id), version integer not null default 1 check(version>0),
 definition jsonb not null check(jsonb_typeof(definition)='object' and octet_length(definition::text)<=80000),
 source_hash text check(source_hash is null or source_hash ~ '^[a-f0-9]{64}$'), source_page integer check(source_page>0),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check((owner_id is null and source_hash is not null and source_page is not null) or (owner_id is not null and source_hash is null and source_page is null)),
 unique(id,system_id,content_type)
);
create index content_items_owner_system_type on content_private.items(owner_id,system_id,content_type);
alter table content_private.items enable row level security;
alter table content_private.items force row level security;
create policy catalog_read on content_private.items for select to sheet_api using(public.current_user_access() and (owner_id is null or owner_id=(select sheet_private.actor_id())));
create policy catalog_create on content_private.items for insert to sheet_api with check(public.current_user_access() and owner_id=(select sheet_private.actor_id()) and owner_id is not null);
revoke all on content_private.items from public,anon,authenticated,service_role;
grant select,insert on content_private.items to sheet_api;
create table content_private.sheet_content (
 sheet_id uuid not null, system_id text not null, instance_id uuid not null, content_type text not null,
 official_item_id uuid, definition_snapshot jsonb, version_snapshot integer,
 primary key(sheet_id,instance_id),
 foreign key(sheet_id,system_id) references sheet_private.sheets(id,system_id),
 foreign key(official_item_id,system_id,content_type) references content_private.items(id,system_id,content_type),
 check((official_item_id is not null and definition_snapshot is null and version_snapshot is null) or (official_item_id is null and definition_snapshot is not null and version_snapshot is not null and jsonb_typeof(definition_snapshot)='object' and octet_length(definition_snapshot::text)<=80000 and version_snapshot>0))
);
create index sheet_content_official on content_private.sheet_content(official_item_id,system_id,content_type);
alter table content_private.sheet_content enable row level security;
alter table content_private.sheet_content force row level security;
create policy snapshot_read on content_private.sheet_content for select to sheet_api using(sheet_private.can_read_sheet(sheet_id));
create policy snapshot_write on content_private.sheet_content for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id)) with check(sheet_private.can_edit_sheet(sheet_id));
revoke all on content_private.sheet_content from public,anon,authenticated,service_role;
grant select,insert,update,delete on content_private.sheet_content to sheet_api;
-- Private idempotency receipts are never exposed in the shared revision log.
create table content_private.selection_commands (
 sheet_id uuid not null references sheet_private.sheets(id), command_id uuid not null, author_id uuid not null references auth.users(id), expected_revision bigint not null,
 request jsonb not null check(octet_length(request::text)<=10000), primary key(sheet_id,command_id)
);
alter table content_private.selection_commands enable row level security;
alter table content_private.selection_commands force row level security;
create policy selection_receipts on content_private.selection_commands for all to sheet_api using(sheet_private.can_edit_sheet(sheet_id) and author_id=(select sheet_private.actor_id())) with check(sheet_private.can_edit_sheet(sheet_id) and author_id=(select sheet_private.actor_id()));
revoke all on content_private.selection_commands from public,anon,authenticated,service_role;
grant select,insert on content_private.selection_commands to sheet_api;

create function individualidades_private.validate_content(kind text, value jsonb) returns boolean language plpgsql immutable set search_path='' as $$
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
end $$;
-- Matching the twelve required fields above; keep one constraint at the module boundary.
alter table content_private.items add constraint individualidades_definition check(system_id<>'individualidades' or individualidades_private.validate_content(content_type,definition));

create function individualidades_private.read_catalog(target uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from sheet_private.sheets where id=target and system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin',case when owner_id is null then 'OFFICIAL' else 'CUSTOM' end,'version',version,'definition',definition) order by definition->>'name') from content_private.items where system_id='individualidades' and content_type<>'basic_ability'),'[]'::jsonb);
end $$;
create function individualidades_private.create_content(target uuid, command uuid, kind text, value jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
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
end $$;

create function individualidades_private.read_catalog_sheet(target uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare result jsonb; binding record; definition jsonb; kind text; collection text; records jsonb;
begin
 result:=individualidades_private.read_character(target);
 result:=result||jsonb_build_object('content','[]'::jsonb,'basic_abilities',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition) order by (i.definition->>'minimum_level')::integer) from content_private.items i where i.system_id='individualidades' and i.owner_id is null and i.content_type='basic_ability'),'[]'::jsonb));
 for binding in select b.*,coalesce(i.definition,b.definition_snapshot) as resolved_definition,coalesce(i.version,b.version_snapshot) as resolved_version from content_private.sheet_content b left join content_private.items i on i.id=b.official_item_id where b.sheet_id=target loop
  definition:=binding.resolved_definition; kind:=binding.content_type;
  collection:=case kind when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
  if collection is not null and not exists(select 1 from jsonb_array_elements(result->collection) r where r->>'id'=binding.instance_id::text) then continue; end if;
  result:=jsonb_set(result,'{content}',(result->'content')||jsonb_build_array(jsonb_build_object('instance_id',binding.instance_id,'content_type',kind,'catalog_item_id',binding.official_item_id,'origin',case when binding.official_item_id is null then 'CUSTOM' else 'OFFICIAL' end,'version',binding.resolved_version,'definition',definition)));
  if binding.official_item_id is null then continue; end if;
  if kind in ('variant','personality') then result:=jsonb_set(result,array['values',kind],definition->'name');
  else
   select jsonb_agg(case when r->>'id'=binding.instance_id::text then r||jsonb_build_object('name',definition->>'name')||case when kind in ('talent','ability') then jsonb_build_object('description',definition->>'description','source',definition->>'reference') when kind='condition' then jsonb_build_object('effect',definition->>'description') else '{}'::jsonb end else r end) into records from jsonb_array_elements(result->collection) r;
   result:=jsonb_set(result,array[collection],records);
  end if;
 end loop;
 -- Official nested references follow the same current catalog; CUSTOM is an independent snapshot.
 result:=jsonb_set(result,'{techniques}',coalesce((
  select jsonb_agg(case when t->'construction' is null or t->'construction'='null'::jsonb then t else
   jsonb_set(t,'{construction,modifications}',coalesce((
    select jsonb_agg(case when i.id is null then m else m||jsonb_build_object('name',i.definition->>'name','description',i.definition->>'description','category',i.definition->>'category','cost',i.definition->'cost','version',i.version) end order by ord)
    from jsonb_array_elements(t#>'{construction,modifications}') with ordinality ms(m,ord)
    left join content_private.items i on i.id=(m->>'catalog_id')::uuid and i.system_id='individualidades' and i.content_type='modification' and i.owner_id is null and m->>'origin'='OFFICIAL'
   ),'[]'::jsonb)) end order by seq)
  from jsonb_array_elements(result->'techniques') with ordinality ts(t,seq)
 ),'[]'::jsonb));
 return result;
end $$;

create function individualidades_private.save_catalog_sheet(target uuid, expected bigint, command uuid, changes jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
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
end $$;

grant create on schema individualidades_private to sheet_api;
alter function individualidades_private.validate_content(text,jsonb) owner to sheet_api;
alter function individualidades_private.read_catalog(uuid) owner to sheet_api;
alter function individualidades_private.create_content(uuid,uuid,text,jsonb) owner to sheet_api;
alter function individualidades_private.read_catalog_sheet(uuid) owner to sheet_api;
alter function individualidades_private.save_catalog_sheet(uuid,bigint,uuid,jsonb) owner to sheet_api;
revoke all on function individualidades_private.validate_content(text,jsonb),individualidades_private.read_catalog(uuid),individualidades_private.create_content(uuid,uuid,text,jsonb),individualidades_private.read_catalog_sheet(uuid),individualidades_private.save_catalog_sheet(uuid,bigint,uuid,jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.read_catalog(uuid),individualidades_private.create_content(uuid,uuid,text,jsonb),individualidades_private.read_catalog_sheet(uuid),individualidades_private.save_catalog_sheet(uuid,bigint,uuid,jsonb) to authenticated;
create function public.read_individualidades_catalog(sheet_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$ select individualidades_private.read_catalog(sheet_id); $$;
create function public.create_individualidades_content(sheet_id uuid,command_id uuid,content_type text,definition jsonb) returns jsonb language sql volatile security invoker set search_path='' as $$ select individualidades_private.create_content(sheet_id,command_id,content_type,definition); $$;
revoke all on function public.read_individualidades_catalog(uuid),public.create_individualidades_content(uuid,uuid,text,jsonb) from public,anon,service_role;
grant execute on function public.read_individualidades_catalog(uuid),public.create_individualidades_content(uuid,uuid,text,jsonb) to authenticated;
revoke create on schema content_private,individualidades_private from sheet_api;

-- Same role/RLS boundary as save_character; no new callable public operation.
grant create on schema individualidades_private to sheet_api;
create function individualidades_private.validate_technique_sources(target uuid,value jsonb,grade text) returns boolean language plpgsql stable set search_path='' as $$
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
end $$;
alter function individualidades_private.validate_technique_sources(uuid,jsonb,text) owner to sheet_api;
revoke all on function individualidades_private.validate_technique_sources(uuid,jsonb,text) from public,anon,authenticated,service_role;
revoke create on schema individualidades_private from sheet_api;
