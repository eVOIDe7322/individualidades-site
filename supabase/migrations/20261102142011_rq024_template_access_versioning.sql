SET local check_function_bodies = off;

-- Temporary ownership-transfer privilege required while assigning the new RPCs to sheet_api.
GRANT CREATE ON SCHEMA sheet_private, sheet_composition TO sheet_api;

ALTER TABLE "app_private"."access_audit_events"
  DROP CONSTRAINT "access_audit_events_actor_kind_check";

ALTER TABLE "app_private"."access_audit_events"
  DROP CONSTRAINT "access_audit_events_operation_check";

ALTER TABLE "sheet_private"."template_versions"
  DROP CONSTRAINT "template_versions_check";

ALTER TABLE "sheet_private"."template_versions"
  DROP CONSTRAINT "template_versions_template_id_author_user_id_fkey";

ALTER TABLE "sheet_private"."template_versions"
  DROP CONSTRAINT "template_versions_version_label_check";

CREATE TABLE "sheet_private"."template_grant_lookup_limits" (
  "actor_id"          uuid                     NOT NULL,
  "window_started_at" timestamp with time zone NOT NULL,
  "attempts"          integer                  NOT NULL,
  CONSTRAINT "template_grant_lookup_limits_attempts_check" CHECK (((attempts >= 1) AND (attempts <= 30))),
  CONSTRAINT "template_grant_lookup_limits_pkey" PRIMARY KEY (actor_id)
);

ALTER TABLE "sheet_private"."template_grant_lookup_limits"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_grant_lookup_limits"
  FORCE ROW LEVEL SECURITY;

ALTER TABLE "app_private"."access_audit_events"
  ADD COLUMN "context_ref" uuid;

ALTER TABLE "sheet_private"."template_versions"
  ADD COLUMN "source_version_id" uuid;

ALTER TABLE "sheet_private"."template_versions"
  ADD COLUMN "created_at" timestamp WITH time zone NOT NULL DEFAULT now();

ALTER TABLE "sheet_private"."templates"
  ADD COLUMN "current_version_id" uuid;

ALTER TABLE "sheet_private"."template_versions"
  ALTER COLUMN "version_label" DROP NOT NULL;

CREATE OR REPLACE FUNCTION app_private.record_template_audit (
  event_operation  text,
  target_user      uuid,
  template_context uuid,
  event_reason     text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid := auth.uid(); actor_kind_value text;
begin
  if actor is null or not public.current_user_access() or target_user is null or template_context is null
    or event_operation not in ('template_grant_added','template_grant_removed','template_author_recovered')
    or event_reason is null or length(btrim(event_reason))=0 or length(event_reason)>500 then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  actor_kind_value := case when event_operation='template_author_recovered' then 'SYSTEM_ADMIN' else 'TEMPLATE_AUTHOR' end;
  if actor_kind_value='SYSTEM_ADMIN' and not public.current_user_is_system_admin() then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,context_ref,reason,result,expires_at)
  values(event_operation,actor_kind_value,actor::text,target_user,template_context,btrim(event_reason),'completed',now()+interval '90 days');
end;
$function$;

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

CREATE OR REPLACE FUNCTION public.create_template_draft (
  template_id       uuid,
  source_version_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.create_template_draft(template_id,source_version_id); $function$;

REVOKE ALL ON FUNCTION "public"."create_template_draft"(uuid, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_managed_templates()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.managed_templates(); $function$;

REVOKE ALL ON FUNCTION "public"."list_managed_templates"() FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_template_author_recovery_candidates()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.template_author_recovery_candidates(); $function$;

REVOKE ALL ON FUNCTION "public"."list_template_author_recovery_candidates"() FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_template_grants (
  template_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.template_grants(template_id); $function$;

REVOKE ALL ON FUNCTION "public"."list_template_grants"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_template_versions (
  template_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.template_versions(template_id); $function$;

REVOKE ALL ON FUNCTION "public"."list_template_versions"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.manage_template_grant (
  template_id    uuid,
  operation      text,
  target_email   text,
  target_user_id uuid,
  reason         text
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.manage_template_grant(template_id,operation,target_email,target_user_id,reason); $function$;

REVOKE ALL ON FUNCTION "public"."manage_template_grant"(uuid, text, text, uuid, text) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.publish_template_draft (
  template_id uuid,
  version_id  uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.publish_template_draft(template_id,version_id); $function$;

REVOKE ALL ON FUNCTION "public"."publish_template_draft"(uuid, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.recover_template_author (
  template_id  uuid,
  target_email text,
  reason       text
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.recover_template_author(template_id,target_email,reason); $function$;

REVOKE ALL ON FUNCTION "public"."recover_template_author"(uuid, text, text) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.retire_template_version (
  template_id uuid,
  version_id  uuid
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.retire_template_version(template_id,version_id); $function$;

REVOKE ALL ON FUNCTION "public"."retire_template_version"(uuid, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.set_current_template_version (
  template_id uuid,
  version_id  uuid
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.set_current_template_version(template_id,version_id); $function$;

REVOKE ALL ON FUNCTION "public"."set_current_template_version"(uuid, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION sheet_composition.available_templates()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(item order by system_name,template_name,published_at desc,id) from (
    select v.id,v.published_at,r.name system_name,t.name template_name,
      jsonb_build_object('templateVersionId',v.id,'templateId',t.id,'systemId',r.id,'systemName',r.name,
        'templateName',t.name,'versionLabel',v.version_label,'publishedAt',v.published_at,'isCurrent',(t.current_version_id=v.id)) item
    from sheet_private.template_grants g join sheet_private.templates t on t.id=g.template_id
    join sheet_private.template_versions v on v.template_id=t.id join sheet_private.rpg_systems r on r.id=t.system_id
    where g.user_id=sheet_private.actor_id() and v.published_at is not null and v.retired_at is null
      and sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash)
  ) q),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.create_template_draft (
  target_template uuid,
  source_version  uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; source sheet_private.template_versions%rowtype; draft_id uuid:=gen_random_uuid();
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into source from sheet_private.template_versions v where v.id=source_version and v.template_id=target_template
    and v.published_at is not null and v.retired_at is null;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,source_version_id,
    definition_key,format_version,source_hash,published_at,retired_at)
  values(draft_id,target_template,source.system_id,actor,null,source.id,source.definition_key,source.format_version,source.source_hash,null,null);
  return jsonb_build_object('versionId',draft_id,'sourceVersionId',source.id,'status','DRAFT');
end $function$;

ALTER FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.manage_template_grant (
  target_template uuid,
  operation       text,
  target_email    text,
  target_user     uuid,
  reason          text
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; normalized text; resolved_user uuid; changed integer;
  throttle sheet_private.template_grant_lookup_limits%rowtype;
begin
  if actor is null or not public.current_user_access()
    or operation not in ('ADD','REMOVE') or reason is null or length(btrim(reason))=0 or length(reason)>500 then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if operation='ADD' then
    normalized:=app_private.normalize_email(target_email);
    if normalized is null or normalized='' or length(normalized)>320 or target_user is not null then
      raise exception 'Invalid request.' using errcode='22023'; end if;
    if actor_email<=normalized then perform app_private.lock_email(actor_email); perform app_private.lock_email(normalized);
    else perform app_private.lock_email(normalized); perform app_private.lock_email(actor_email); end if;
  else
    if target_user is null or target_email is not null then raise exception 'Invalid request.' using errcode='22023'; end if;
    perform app_private.lock_email(actor_email);
  end if;
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if operation='ADD' then
    perform set_config('app.template_grant_lookup_id',target_template::text,true);
    perform pg_advisory_xact_lock(hashtextextended(actor::text,717));
    select * into throttle from sheet_private.template_grant_lookup_limits where actor_id=actor;
    if found and throttle.window_started_at>now()-interval '1 hour' and throttle.attempts>=30 then
      return jsonb_build_object('completed',false);
    end if;
    insert into sheet_private.template_grant_lookup_limits(actor_id,window_started_at,attempts)
      values(actor,now(),1) on conflict(actor_id) do update set
        window_started_at=case when sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour' then now() else sheet_private.template_grant_lookup_limits.window_started_at end,
        attempts=case when sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour' then 1 else sheet_private.template_grant_lookup_limits.attempts+1 end
      where sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour'
        or sheet_private.template_grant_lookup_limits.attempts<30;
    select a.user_id into resolved_user from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
      where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
    if resolved_user is null then return jsonb_build_object('completed',false); end if;
    insert into sheet_private.template_grants(template_id,user_id) values(target_template,resolved_user) on conflict do nothing;
    get diagnostics changed=row_count;
    if changed=1 then perform app_private.record_template_audit('template_grant_added',resolved_user,target_template,reason); end if;
  else
    delete from sheet_private.template_grants where template_id=target_template and user_id=target_user;
    get diagnostics changed=row_count;
    if changed=1 then perform app_private.record_template_audit('template_grant_removed',target_user,target_template,reason); end if;
  end if;
  return jsonb_build_object('completed',true,'changed',(changed=1));
end $function$;

ALTER FUNCTION "sheet_composition"."manage_template_grant"(uuid, text, text, uuid, text) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.managed_templates()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if sheet_private.actor_id() is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('templateId',t.id,'systemId',t.system_id,'systemName',r.name,
      'templateName',t.name,'currentVersionId',t.current_version_id,'currentVersionLabel',cv.version_label)
    order by r.name,t.name,t.id)
    from sheet_private.templates t join sheet_private.rpg_systems r on r.id=t.system_id
    left join sheet_private.template_versions cv on cv.id=t.current_version_id
    where t.author_user_id=sheet_private.actor_id()),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."managed_templates"() OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.publish_template_draft (
  target_template uuid,
  target_version  uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare actor uuid:=sheet_private.actor_id(); actor_email text; next_label bigint;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if not exists(select 1 from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.published_at is null and v.author_user_id=actor and v.source_version_id is not null) then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $function$;

ALTER FUNCTION "sheet_composition"."publish_template_draft"(uuid, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.recover_template_author (
  target_template uuid,
  target_email    text,
  reason          text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; normalized text; old_author_email text; normalized_old_author_email text; next_author uuid; old_author uuid; observed_author uuid;
begin
  if actor is null or not public.current_user_access() or not public.current_user_is_system_admin() or reason is null or length(btrim(reason))=0 or length(reason)>500 then
    raise exception 'Resource unavailable.' using errcode='42501'; end if;
  normalized:=app_private.normalize_email(target_email);
  if normalized is null or length(normalized)>320 then raise exception 'Invalid request.' using errcode='22023'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_author_recovery','enabled',true);
  select author_user_id into old_author from sheet_private.templates where id=target_template;
  if old_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into old_author_email from app_private.account_access where user_id=old_author;
  if old_author_email is null then old_author_email:=''; end if;
  for normalized_old_author_email in
    select distinct candidate from unnest(array[actor_email,normalized,old_author_email]) as candidates(candidate) where candidate<>'' order by candidate
  loop perform app_private.lock_email(normalized_old_author_email); end loop;
  if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select author_user_id into observed_author from sheet_private.templates where id=target_template;
  if observed_author is distinct from old_author then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if exists(select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
      where a.user_id=old_author and a.account_state='ACTIVE' and a.can_access_app) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select a.user_id,a.normalized_email into next_author,next_email from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
    where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
  if next_author is null or next_author=old_author then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set author_user_id=next_author where id=target_template;
  perform app_private.record_template_audit('template_author_recovered',next_author,target_template,reason);
end $function$;

ALTER FUNCTION "sheet_composition"."recover_template_author"(uuid, text, text) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.retire_template_version (
  target_template uuid,
  target_version  uuid
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare actor uuid:=sheet_private.actor_id(); actor_email text;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  update sheet_private.template_versions set retired_at=now() where id=target_version and template_id=target_template and published_at is not null and retired_at is null;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set current_version_id=null where id=target_template and current_version_id=target_version;
end $function$;

ALTER FUNCTION "sheet_composition"."retire_template_version"(uuid, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.set_current_template_version (
  target_template uuid,
  target_version  uuid
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare actor uuid:=sheet_private.actor_id(); actor_email text;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if not exists(select 1 from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.published_at is not null and v.retired_at is null) then
    raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set current_version_id=target_version where id=target_template;
end $function$;

ALTER FUNCTION "sheet_composition"."set_current_template_version"(uuid, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.template_author_recovery_candidates()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_author_recovery','enabled',true);
  return coalesce((select jsonb_agg(jsonb_build_object('templateId',t.id,'templateName',t.name,'systemName',r.name,
      'authorEmail',a.normalized_email) order by r.name,t.name,t.id)
    from sheet_private.templates t join sheet_private.rpg_systems r on r.id=t.system_id
    left join app_private.account_access a on a.user_id=t.author_user_id
    where not exists(select 1 from app_private.account_access current_author join app_private.authorized_emails e
      on e.normalized_email=current_author.normalized_email and e.is_active
      where current_author.user_id=t.author_user_id and current_author.account_state='ACTIVE' and current_author.can_access_app)),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."template_author_recovery_candidates"() OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.template_grants (
  target_template uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_grant_lookup_id',target_template::text,true);
  return coalesce((select jsonb_agg(jsonb_build_object('userId',g.user_id,'email',a.normalized_email,
      'eligible',(a.account_state='ACTIVE' and a.can_access_app and e.is_active)) order by a.normalized_email)
    from sheet_private.template_grants g join app_private.account_access a on a.user_id=g.user_id
    left join app_private.authorized_emails e on e.normalized_email=a.normalized_email
    where g.template_id=target_template),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."template_grants"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.template_versions (
  target_template uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('versionId',v.id,'versionLabel',v.version_label,
      'status',case when v.published_at is null then 'DRAFT' when v.retired_at is not null then 'RETIRED' else 'PUBLISHED' end,
      'sourceVersionId',v.source_version_id,'sourceVersionLabel',source.version_label,'isCurrent',(t.current_version_id=v.id),
      'createdAt',coalesce(v.published_at,v.created_at)) order by v.published_at desc nulls first,v.id)
    from sheet_private.template_versions v join sheet_private.templates t on t.id=v.template_id
    left join sheet_private.template_versions source on source.id=v.source_version_id
    where v.template_id=target_template),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."template_versions"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_private.can_manage_template (
  target uuid
)
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ select target is not null and public.current_user_access() and exists(
  select 1 from sheet_private.templates t where t.id=target and t.author_user_id=sheet_private.actor_id()
); $function$;

ALTER FUNCTION "sheet_private"."can_manage_template"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_private.protect_template_version_delete()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$ begin
  perform sheet_private.lock_template(old.template_id);
  if old.published_at is not null then raise exception 'Published versions are immutable.' using errcode='23514'; end if;
  return old;
end $function$;

CREATE OR REPLACE FUNCTION sheet_private.validate_current_template_version()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$ begin
  if new.current_version_id is not null and new.current_version_id is distinct from old.current_version_id and not exists(
    select 1 from sheet_private.template_versions v where v.id=new.current_version_id and v.template_id=new.id
      and v.published_at is not null and v.retired_at is null
  ) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return new;
end $function$;

ALTER TABLE "app_private"."access_audit_events"
  ADD CONSTRAINT "access_audit_events_actor_kind_check" CHECK ((actor_kind = ANY (ARRAY['SYSTEM_ADMIN'::text, 'AUTH_OPERATOR'::text, 'TEMPLATE_AUTHOR'::text])));

ALTER TABLE "app_private"."access_audit_events"
  ADD CONSTRAINT "access_audit_events_operation_check"
    CHECK
    ((operation = ANY (ARRAY['allowlist_added'::text, 'allowlist_revoked'::text, 'account_disabled'::text, 'account_activated'::text, 'system_admin_granted'::text,
    'system_admin_revoked'::text, 'invitation_sent'::text, 'template_grant_added'::text, 'template_grant_removed'::text, 'template_author_recovered'::text])));

ALTER TABLE "sheet_private"."template_grant_lookup_limits"
  ADD CONSTRAINT "template_grant_lookup_limits_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_check1" CHECK (((published_at IS NOT NULL) OR (source_version_id IS NOT NULL)));

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_check" CHECK ((((published_at IS NULL) AND (version_label IS NULL) AND (retired_at IS NULL)) OR ((published_at IS
    NOT NULL) AND (version_label IS NOT NULL) AND ((retired_at IS NULL) OR (retired_at >= published_at)))));

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_id_template_id_key" UNIQUE (id, template_id);

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_source_version_id_template_id_fkey" FOREIGN KEY (source_version_id, template_id) REFERENCES sheet_private.template_versions(id, template_id)
    DEFERRABLE;

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_template_id_id_key" UNIQUE (template_id, id);

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_version_label_check" CHECK (((version_label IS NULL) OR (version_label <> ''::text)));

ALTER TABLE "sheet_private"."templates"
  ADD CONSTRAINT "templates_current_version_fk" FOREIGN KEY (id, current_version_id) REFERENCES sheet_private.template_versions(template_id, id) DEFERRABLE;

CREATE TRIGGER template_version_delete_guard
  BEFORE DELETE ON sheet_private.template_versions
  FOR EACH ROW
  EXECUTE FUNCTION sheet_private.protect_template_version_delete();

CREATE TRIGGER template_current_version_valid
  BEFORE UPDATE OF current_version_id ON sheet_private.templates
  FOR EACH ROW
  EXECUTE FUNCTION sheet_private.validate_current_template_version();

CREATE POLICY "account_access_template_lookup" ON "app_private"."account_access"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_manage_template((NULLIF(current_setting('app.template_grant_lookup_id'::text, true), ''::text))::uuid));

CREATE POLICY "account_access_template_recovery" ON "app_private"."account_access"
  FOR SELECT
  TO "sheet_api"
  USING (((current_setting('app.template_author_recovery'::text, true) = 'enabled'::text) AND public.current_user_access() AND public.current_user_is_system_admin()));

CREATE POLICY "authorized_emails_template_lookup" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "sheet_api"
  USING ((normalized_email IN ( SELECT a.normalized_email
   FROM app_private.account_access a
  WHERE sheet_private.can_manage_template((NULLIF(current_setting('app.template_grant_lookup_id'::text, true), ''::text))::uuid))));

CREATE POLICY "authorized_emails_template_recovery" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "sheet_api"
  USING (((current_setting('app.template_author_recovery'::text, true) = 'enabled'::text) AND public.current_user_access() AND public.current_user_is_system_admin()));

CREATE POLICY "template_grant_lookup_actor" ON "sheet_private"."template_grant_lookup_limits"
  FOR ALL
  TO "sheet_api"
  USING ((actor_id = sheet_private.actor_id()))
  WITH CHECK ((actor_id = sheet_private.actor_id()));

CREATE POLICY "grants_author_delete" ON "sheet_private"."template_grants"
  FOR DELETE
  TO "sheet_api"
  USING (sheet_private.can_manage_template(template_id));

CREATE POLICY "grants_author_insert" ON "sheet_private"."template_grants"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (sheet_private.can_manage_template(template_id));

CREATE POLICY "versions_author_delete" ON "sheet_private"."template_versions"
  FOR DELETE
  TO "sheet_api"
  USING (sheet_private.can_manage_template(template_id));

CREATE POLICY "versions_author_insert" ON "sheet_private"."template_versions"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((author_user_id = sheet_private.actor_id()) AND sheet_private.can_manage_template(template_id)));

CREATE POLICY "versions_author_update" ON "sheet_private"."template_versions"
  FOR UPDATE
  TO "sheet_api"
  USING (sheet_private.can_manage_template(template_id))
  WITH CHECK (sheet_private.can_manage_template(template_id));

CREATE POLICY "templates_author_update" ON "sheet_private"."templates"
  FOR UPDATE
  TO "sheet_api"
  USING ((sheet_private.can_manage_template(id) OR (public.current_user_access() AND public.current_user_is_system_admin())))
  WITH CHECK ((sheet_private.can_manage_template(id) OR (public.current_user_access() AND public.current_user_is_system_admin())));

REVOKE ALL ON FUNCTION "app_private"."record_template_audit"(text, uuid, uuid, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."record_template_audit"(text, uuid, uuid, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."record_template_audit"(text, uuid, uuid, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."record_template_audit"(text, uuid, uuid, text) TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."create_template_draft"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_template_draft"(uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_template_draft"(uuid, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_managed_templates"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_managed_templates"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_managed_templates"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_author_recovery_candidates"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_template_author_recovery_candidates"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_author_recovery_candidates"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_grants"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_template_grants"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_grants"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_versions"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_template_versions"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_template_versions"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."manage_template_grant"(uuid, text, text, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."manage_template_grant"(uuid, text, text, uuid, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."manage_template_grant"(uuid, text, text, uuid, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_template_draft"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."publish_template_draft"(uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_template_draft"(uuid, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."recover_template_author"(uuid, text, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."recover_template_author"(uuid, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."recover_template_author"(uuid, text, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."retire_template_version"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."retire_template_version"(uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."retire_template_version"(uuid, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."set_current_template_version"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."set_current_template_version"(uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."set_current_template_version"(uuid, uuid) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."manage_template_grant"(uuid, text, text, uuid, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."manage_template_grant"(uuid, text, text, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."manage_template_grant"(uuid, text, text, uuid, text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."manage_template_grant"(uuid, text, text, uuid, text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."managed_templates"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."managed_templates"() TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."managed_templates"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."managed_templates"() TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."publish_template_draft"(uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."publish_template_draft"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."publish_template_draft"(uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."publish_template_draft"(uuid, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."recover_template_author"(uuid, text, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."recover_template_author"(uuid, text, text) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."recover_template_author"(uuid, text, text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."recover_template_author"(uuid, text, text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."retire_template_version"(uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."retire_template_version"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."retire_template_version"(uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."retire_template_version"(uuid, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."set_current_template_version"(uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."set_current_template_version"(uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."set_current_template_version"(uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."set_current_template_version"(uuid, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."template_author_recovery_candidates"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_author_recovery_candidates"() TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_author_recovery_candidates"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_author_recovery_candidates"() TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."template_grants"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_grants"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_grants"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_grants"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."template_versions"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_versions"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_versions"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_versions"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."can_manage_template"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."can_manage_template"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_private"."can_manage_template"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."protect_template_version_delete"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."protect_template_version_delete"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."protect_template_version_delete"() TO "postgres";

REVOKE ALL ON FUNCTION "sheet_private"."validate_current_template_version"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."validate_current_template_version"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."validate_current_template_version"() TO "postgres";

GRANT INSERT, SELECT, UPDATE ON TABLE "sheet_private"."template_grant_lookup_limits" TO "sheet_api";

REVOKE ALL ON TABLE "sheet_private"."template_grants" FROM "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "sheet_private"."template_grants" TO "sheet_api";

REVOKE ALL ON TABLE "sheet_private"."template_versions" FROM "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "sheet_private"."template_versions" TO "sheet_api";

REVOKE ALL ON TABLE "sheet_private"."templates" FROM "sheet_api";

GRANT SELECT, UPDATE ON TABLE "sheet_private"."templates" TO "sheet_api";

REVOKE CREATE ON SCHEMA sheet_private, sheet_composition FROM sheet_api;
