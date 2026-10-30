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
declare item content_private.items%rowtype; selection jsonb; normalized jsonb; record_data jsonb; collection text; instance uuid; actor uuid:=sheet_private.actor_id(); actor_email text; prior content_private.selection_commands%rowtype; current_state jsonb; xp bigint; level integer; result jsonb; was_replay boolean;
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
 if not selection ?& array['item_id','instance_id','requirements_confirmed','points','source','duration'] or selection->'requirements_confirmed'<>'true'::jsonb or jsonb_typeof(selection->'points')<>'number' or (selection->>'points')::numeric not between 0 and 2147483647 or trunc((selection->>'points')::numeric)<>(selection->>'points')::numeric or jsonb_typeof(selection->'source')<>'string' or length(selection->>'source')>1000 or jsonb_typeof(selection->'duration')<>'string' or length(selection->>'duration')>1000 then raise exception 'Invalid selection.' using errcode='22023'; end if;
 select * into item from content_private.items where id=(selection->>'item_id')::uuid and system_id='individualidades';
 if not found or not exists(select 1 from sheet_private.sheets where id=target and system_id=item.system_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 instance:=(selection->>'instance_id')::uuid;
 if exists(select 1 from content_private.sheet_content where sheet_id=target and instance_id=instance and content_type<>item.content_type) then raise exception 'Instance conflict.' using errcode='23505'; end if;
 current_state:=individualidades_private.read_character(target); xp:=(current_state->'values'->>'experience')::bigint;
 select count(*) into level from unnest(array[0,300,1200,3750,8400,18300,38400,80000,162500,325500,660000,1350000]::bigint[]) threshold where xp>=threshold;
 if level<(item.definition->>'minimum_level')::integer or (item.definition->>'specialization' is not null and item.definition->>'specialization' is distinct from current_state->'values'->>'specialization') or (item.definition->>'focus' is not null and item.definition->>'focus' is distinct from current_state->'values'->>'focus') then raise exception 'Requirements not met.' using errcode='22023'; end if;
 if item.content_type='ability' and jsonb_array_length(current_state->'chosen_abilities')>=greatest(0,level-1) then raise exception 'No available choice.' using errcode='22023'; end if;
 if item.content_type='talent' and jsonb_array_length(current_state->'talents') >= 1+level+(select count(*) from unnest(array[3,7,9,11]) n where n<=level) then raise exception 'No available choice.' using errcode='22023'; end if;
 collection:=case item.content_type when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
 if collection is not null and not (item.definition->>'repeatable')::boolean and exists(select 1 from jsonb_array_elements(individualidades_private.read_catalog_sheet(target)->collection) r where r->>'name'=item.definition->>'name' and r->>'id'<>instance::text) then raise exception 'Already acquired.' using errcode='22023'; end if;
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
 if kind not in ('variant','personality','talent','ability','equipment','condition','training') or value is null or jsonb_typeof(value)<>'object' or octet_length(value::text)>80000 then return false; end if;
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
 return length(btrim(value->>'name'))>0 and value->>'name'=sheet_private.normalize_sheet_name(value->>'name') and sheet_private.name_length_utf16(value->>'name')<=160 and length(btrim(value->>'description'))>0;
exception when others then return false;
end $function$;
