SET local check_function_bodies = off;
-- Temporary ownership-transfer privilege; revoked after the generated DDL.
GRANT CREATE ON SCHEMA individualidades_private TO sheet_api;

CREATE SCHEMA "content_private";

CREATE TABLE "content_private"."items" (
  "id"           uuid                     NOT NULL,
  "system_id"    text                     NOT NULL,
  "content_type" text                     NOT NULL,
  "owner_id"     uuid,
  "version"      integer                  NOT NULL DEFAULT 1,
  "definition"   jsonb                    NOT NULL,
  "source_hash"  text,
  "source_page"  integer,
  "created_at"   timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "items_check" CHECK ((((owner_id IS NULL) AND (source_hash IS NOT NULL) AND (source_page IS NOT NULL)) OR ((owner_id IS
    NOT NULL) AND (source_hash IS NULL) AND (source_page IS NULL)))),
  CONSTRAINT "items_content_type_check" CHECK (((length(content_type) >= 1) AND (length(content_type) <= 80))),
  CONSTRAINT "items_definition_check" CHECK (((jsonb_typeof(definition) = 'object'::text) AND (octet_length((definition)::text) <= 80000))),
  CONSTRAINT "items_id_system_id_content_type_key" UNIQUE (id, system_id, content_type),
  CONSTRAINT "items_pkey" PRIMARY KEY (id),
  CONSTRAINT "items_source_hash_check" CHECK (((source_hash IS NULL) OR (source_hash ~ '^[a-f0-9]{64}$'::text))),
  CONSTRAINT "items_source_page_check" CHECK ((source_page > 0)),
  CONSTRAINT "items_version_check" CHECK ((version > 0))
);

ALTER TABLE "content_private"."items"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "content_private"."items"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "content_private"."selection_commands" (
  "sheet_id"          uuid   NOT NULL,
  "command_id"        uuid   NOT NULL,
  "author_id"         uuid   NOT NULL,
  "expected_revision" bigint NOT NULL,
  "request"           jsonb  NOT NULL,
  CONSTRAINT "selection_commands_pkey" PRIMARY KEY (sheet_id, command_id),
  CONSTRAINT "selection_commands_request_check" CHECK ((octet_length((request)::text) <= 10000))
);

ALTER TABLE "content_private"."selection_commands"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "content_private"."selection_commands"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "content_private"."sheet_content" (
  "sheet_id"            uuid    NOT NULL,
  "system_id"           text    NOT NULL,
  "instance_id"         uuid    NOT NULL,
  "content_type"        text    NOT NULL,
  "official_item_id"    uuid,
  "definition_snapshot" jsonb,
  "version_snapshot"    integer,
  CONSTRAINT "sheet_content_check" CHECK ((((official_item_id IS
    NOT NULL) AND (definition_snapshot IS NULL) AND (version_snapshot IS NULL)) OR
    ((official_item_id IS NULL) AND (jsonb_typeof(definition_snapshot) = 'object'::text) AND (octet_length((definition_snapshot)::text) <= 80000) AND (version_snapshot > 0)))),
  CONSTRAINT "sheet_content_pkey" PRIMARY KEY (sheet_id, instance_id)
);

ALTER TABLE "content_private"."sheet_content"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "content_private"."sheet_content"
  FORCE ROW LEVEL SECURITY;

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
 if not individualidades_private.validate_content(kind,value) then raise exception 'Invalid content.' using errcode='22023'; end if;
 insert into content_private.items(id,system_id,content_type,owner_id,definition) values(command,'individualidades',kind,actor,value) on conflict do nothing;
 select * into item from content_private.items where id=command;
 if not found or item.owner_id is distinct from actor or item.content_type<>kind or item.definition<>value then raise exception 'Command conflict.' using errcode='23505'; end if;
 return jsonb_build_object('id',item.id,'system_id',item.system_id,'content_type',item.content_type,'origin','CUSTOM','version',item.version,'definition',item.definition);
end $function$;

ALTER FUNCTION "individualidades_private"."create_content"(uuid, uuid, text, jsonb) OWNER TO "sheet_api";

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
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin',case when owner_id is null then 'OFFICIAL' else 'CUSTOM' end,'version',version,'definition',definition) order by definition->>'name') from content_private.items where system_id='individualidades'),'[]'::jsonb);
end $function$;

ALTER FUNCTION "individualidades_private"."read_catalog"(uuid) OWNER TO "sheet_api";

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
 result:=result||jsonb_build_object('content','[]'::jsonb);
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

ALTER FUNCTION "individualidades_private"."read_catalog_sheet"(uuid) OWNER TO "sheet_api";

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
declare item content_private.items%rowtype; selection jsonb; normalized jsonb; record_data jsonb; collection text; instance uuid; actor uuid:=sheet_private.actor_id(); actor_email text; prior content_private.selection_commands%rowtype; current_state jsonb; xp bigint; level integer; result jsonb;
begin
 if not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 perform 1 from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if not changes ? 'catalog' then
  result:=individualidades_private.save_character(target,expected,command,changes);
  if changes ? 'removeId' then delete from content_private.sheet_content where sheet_id=target and instance_id=(changes->>'removeId')::uuid; end if;
  if changes->'values' ? 'variant' then delete from content_private.sheet_content where sheet_id=target and content_type='variant'; end if;
  if changes->'values' ? 'personality' then delete from content_private.sheet_content where sheet_id=target and content_type='personality'; end if;
  return individualidades_private.read_catalog_sheet(target);
 end if;
 select * into prior from content_private.selection_commands where sheet_id=target and command_id=command;
 if found then if prior.author_id<>actor or prior.expected_revision<>expected or prior.request<>changes then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_catalog_sheet(target); end if;
 if (select revision from sheet_private.sheets where id=target)<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 perform individualidades_private.validate_edit_object(changes,array['catalog']); selection:=changes->'catalog';
 perform individualidades_private.validate_edit_object(selection,array['item_id','instance_id','requirements_confirmed','points','source','duration']);
 if not selection ?& array['item_id','instance_id','requirements_confirmed','points','source','duration'] or selection->'requirements_confirmed'<>'true'::jsonb or jsonb_typeof(selection->'points')<>'number' or (selection->>'points')::numeric not between 0 and 2147483647 or trunc((selection->>'points')::numeric)<>(selection->>'points')::numeric or jsonb_typeof(selection->'source')<>'string' or length(selection->>'source')>1000 or jsonb_typeof(selection->'duration')<>'string' or length(selection->>'duration')>1000 then raise exception 'Invalid selection.' using errcode='22023'; end if;
 select * into item from content_private.items where id=(selection->>'item_id')::uuid and system_id='individualidades' for share;
 if not found or not exists(select 1 from sheet_private.sheets where id=target and system_id=item.system_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 instance:=(selection->>'instance_id')::uuid;
 if exists(select 1 from content_private.sheet_content where sheet_id=target and instance_id=instance) then raise exception 'Instance conflict.' using errcode='23505'; end if;
 current_state:=individualidades_private.read_character(target); xp:=(current_state->'values'->>'experience')::bigint;
 select count(*) into level from unnest(array[0,300,1200,3750,8400,18300,38400,80000,162500,325500,660000,1350000]::bigint[]) threshold where xp>=threshold;
 if level<(item.definition->>'minimum_level')::integer or (item.definition->>'specialization' is not null and item.definition->>'specialization' is distinct from current_state->'values'->>'specialization') or (item.definition->>'focus' is not null and item.definition->>'focus' is distinct from current_state->'values'->>'focus') then raise exception 'Requirements not met.' using errcode='22023'; end if;
 if item.content_type='ability' and jsonb_array_length(current_state->'chosen_abilities')>=greatest(0,level-1) then raise exception 'No available choice.' using errcode='22023'; end if;
 if item.content_type='talent' and jsonb_array_length(current_state->'talents') >= 1+level+(select count(*) from unnest(array[3,7,9,11]) n where n<=level) then raise exception 'No available choice.' using errcode='22023'; end if;
 collection:=case item.content_type when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
 if item.content_type in ('variant','personality') then
  normalized:=jsonb_build_object('values',jsonb_build_object(item.content_type,item.definition->>'name'));
  delete from content_private.sheet_content where sheet_id=target and content_type=item.content_type;
 else
  record_data:=jsonb_build_object('id',instance,'name',item.definition->>'name');
  case item.content_type
   when 'talent','ability' then record_data:=record_data||jsonb_build_object('description',item.definition->>'description','source',item.definition->>'reference','remaining_uses',null);
   when 'equipment' then record_data:=record_data||jsonb_build_object('quantity',1,'weight',item.definition->'weight','status','','notes','');
   when 'condition' then record_data:=record_data||jsonb_build_object('effect',item.definition->>'description','source',selection->>'source','duration',selection->>'duration');
   when 'training' then record_data:=record_data||jsonb_build_object('category',item.definition->>'category','points',(selection->>'points')::integer);
   else raise exception 'Invalid selection.' using errcode='22023';
  end case;
  if exists(select 1 from jsonb_array_elements(current_state->collection) r where r->>'id'=instance::text) then raise exception 'Instance conflict.' using errcode='23505'; end if;
  normalized:=jsonb_build_object('collection',collection,'record',record_data);
 end if;
 result:=individualidades_private.save_character(target,expected,command,normalized);
 insert into content_private.sheet_content(sheet_id,system_id,instance_id,content_type,official_item_id,definition_snapshot,version_snapshot) values(target,item.system_id,instance,item.content_type,case when item.owner_id is null then item.id else null end,case when item.owner_id is not null then item.definition else null end,case when item.owner_id is not null then item.version else null end);
 insert into content_private.selection_commands values(target,command,actor,expected,changes);
 return individualidades_private.read_catalog_sheet(target);
end $function$;

ALTER FUNCTION "individualidades_private"."save_catalog_sheet"(uuid, bigint, uuid, jsonb) OWNER TO "sheet_api";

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
 if (select count(*) from jsonb_object_keys(value))<>11 or not value ?& array['name','description','category','requirements','reference','minimum_level','specialization','focus','weight','cost','details'] then return false; end if;
 -- Eleven required fields. No unknown properties accepted.
 for k,v in select * from jsonb_each(value) loop
  if k=any(array['name','description','category','requirements','reference']) then
   if jsonb_typeof(v)<>'string' then return false; end if;
   if length(value->>k)>(case k when 'description' then 20000 when 'requirements' then 4000 when 'reference' then 1000 else 160 end) then return false; end if;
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

ALTER FUNCTION "individualidades_private"."validate_content"(text, jsonb) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION public.create_individualidades_content (
  sheet_id     uuid,
  command_id   uuid,
  content_type text,
  definition   jsonb
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select individualidades_private.create_content(sheet_id,command_id,content_type,definition); $function$;

REVOKE ALL ON FUNCTION "public"."create_individualidades_content"(uuid, uuid, text, jsonb) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_individualidades_catalog (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select individualidades_private.read_catalog(sheet_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_individualidades_catalog"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_individualidades_sheet (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select individualidades_private.read_catalog_sheet(sheet_id); $function$;

CREATE OR REPLACE FUNCTION public.save_individualidades_sheet (
  sheet_id          uuid,
  expected_revision bigint,
  command_id        uuid,
  changes           jsonb
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select individualidades_private.save_catalog_sheet(sheet_id,expected_revision,command_id,changes); $function$;

ALTER TABLE "content_private"."items"
  ADD CONSTRAINT "items_owner_id_fkey" FOREIGN KEY (owner_id) REFERENCES auth.users(id);

ALTER TABLE "content_private"."items"
  ADD CONSTRAINT "items_system_id_fkey" FOREIGN KEY (system_id) REFERENCES sheet_private.rpg_systems(id);

ALTER TABLE "content_private"."selection_commands"
  ADD CONSTRAINT "selection_commands_author_id_fkey" FOREIGN KEY (author_id) REFERENCES auth.users(id);

ALTER TABLE "content_private"."selection_commands"
  ADD CONSTRAINT "selection_commands_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "content_private"."sheet_content"
  ADD CONSTRAINT "sheet_content_official_item_id_system_id_content_type_fkey" FOREIGN KEY (official_item_id, system_id, content_type)
    REFERENCES content_private.items(id, system_id, content_type);

ALTER TABLE "content_private"."sheet_content"
  ADD CONSTRAINT "sheet_content_sheet_id_system_id_fkey" FOREIGN KEY (sheet_id, system_id) REFERENCES sheet_private.sheets(id, system_id);

CREATE INDEX content_items_owner_system_type ON content_private.items USING btree (owner_id, system_id, content_type);

CREATE INDEX sheet_content_official ON content_private.sheet_content USING btree (official_item_id, system_id, content_type);

CREATE POLICY "catalog_create" ON "content_private"."items"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((public.current_user_access() AND (owner_id = ( SELECT sheet_private.actor_id() AS actor_id)) AND (owner_id IS NOT NULL)));

CREATE POLICY "catalog_read" ON "content_private"."items"
  FOR SELECT
  TO "sheet_api"
  USING ((public.current_user_access() AND ((owner_id IS NULL) OR (owner_id = ( SELECT sheet_private.actor_id() AS actor_id)))));

CREATE POLICY "selection_receipts" ON "content_private"."selection_commands"
  FOR ALL
  TO "sheet_api"
  USING ((sheet_private.can_edit_sheet(sheet_id) AND (author_id = ( SELECT sheet_private.actor_id() AS actor_id))))
  WITH CHECK ((sheet_private.can_edit_sheet(sheet_id) AND (author_id = ( SELECT sheet_private.actor_id() AS actor_id))));

CREATE POLICY "snapshot_read" ON "content_private"."sheet_content"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "snapshot_write" ON "content_private"."sheet_content"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

REVOKE ALL ON FUNCTION "individualidades_private"."create_content"(uuid, uuid, text, jsonb) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."create_content"(uuid, uuid, text, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."create_content"(uuid, uuid, text, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."create_content"(uuid, uuid, text, jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."read_catalog"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_catalog"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."read_catalog"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_catalog"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."read_catalog_sheet"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_catalog_sheet"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."read_catalog_sheet"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_catalog_sheet"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."save_catalog_sheet"(uuid, bigint, uuid, jsonb) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."save_catalog_sheet"(uuid, bigint, uuid, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."save_catalog_sheet"(uuid, bigint, uuid, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."save_catalog_sheet"(uuid, bigint, uuid, jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."validate_content"(text, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."validate_content"(text, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_content"(text, jsonb) TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."create_individualidades_content"(uuid, uuid, text, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_individualidades_content"(uuid, uuid, text, jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_individualidades_content"(uuid, uuid, text, jsonb) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_catalog"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_individualidades_catalog"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_catalog"(uuid) TO "postgres";

GRANT USAGE ON SCHEMA "content_private" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "content_private"."items" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "content_private"."selection_commands" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "content_private"."sheet_content" TO "sheet_api";

ALTER TABLE "content_private"."items"
  ADD CONSTRAINT "individualidades_definition" CHECK (((system_id <> 'individualidades'::text) OR individualidades_private.validate_content(content_type, definition)));
REVOKE CREATE ON SCHEMA individualidades_private FROM sheet_api;
