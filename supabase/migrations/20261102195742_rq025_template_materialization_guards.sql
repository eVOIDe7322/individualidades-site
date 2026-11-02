SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION individualidades_private.materialize_template()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare payload jsonb; entry jsonb; k text; tab text; defaults jsonb; values_data jsonb; begin
 select d.definition into payload from sheet_private.sheets s join sheet_private.template_versions v on v.id=s.template_version_id
 join individualidades_private.template_revision_definitions d on d.revision_id=v.head_revision_id where s.id=new.sheet_id;
 if payload is null then return new; end if;
 if not individualidades_private.valid_template_definition(payload) then raise exception 'Invalid definition.' using errcode='22023'; end if;
 values_data:=individualidades_private.read_character(new.sheet_id)->'values';
 values_data:=values_data||(payload->'values')||jsonb_build_object('sheet_id',new.sheet_id,'character_name',new.character_name,'calculation_formulas','[]'::jsonb);
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,values_data)).*;
 foreach k in array array['skills','qualities','defects','equipment','techniques','talents','chosenAbilities','trainingEntries','damageDefenses'] loop
 tab:=case k when 'skills' then 'skill_entries' when 'chosenAbilities' then 'chosen_abilities' when 'trainingEntries' then 'training_entries' when 'damageDefenses' then 'damage_defenses' else k end;
 select coalesce(jsonb_object_agg(a.attname,''::text),'{}'::jsonb) into defaults from pg_catalog.pg_attribute a join pg_catalog.pg_type t on t.oid=a.atttypid where a.attrelid=to_regclass('individualidades_private.'||tab) and a.attnotnull and t.typcategory='S' and a.attnum>0 and not a.attisdropped;
 for entry in select * from jsonb_array_elements(payload->k) loop
 -- Only omit top-level SQL NULL fields; nested module JSON must keep its exact schema.
 select coalesce(jsonb_object_agg(field.key,field.value) filter(where field.value<>'null'::jsonb),'{}'::jsonb) into entry from jsonb_each(entry) field;
 entry:=defaults||entry||jsonb_build_object('sheet_id',new.sheet_id,'created_at',now(),'remaining_uses',null);
 execute format('insert into individualidades_private.%I select (jsonb_populate_record(null::individualidades_private.%I,$1)).*',tab,tab) using entry;
 end loop;
 end loop;
 for entry in select * from jsonb_array_elements(payload->'officialContent') loop
 if not exists(select 1 from content_private.items i where i.id=(entry->>'catalogItemId')::uuid and i.owner_id is null and i.system_id='individualidades' and i.content_type=entry->>'contentType') then raise exception 'Invalid catalog reference.' using errcode='22023'; end if;
 insert into content_private.sheet_content(sheet_id,system_id,instance_id,content_type,official_item_id)
 values(new.sheet_id,'individualidades',(entry->>'instanceId')::uuid,entry->>'contentType',(entry->>'catalogItemId')::uuid);
 if entry->>'contentType' in ('variant','personality') then
 execute format('update individualidades_private.character_sheets set %I=(select definition->>''name'' from content_private.items where id=$1) where sheet_id=$2',entry->>'contentType') using (entry->>'catalogItemId')::uuid,new.sheet_id;
 end if;
 end loop;
 return new;
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.create_template_draft (
  target_template uuid,
  source_version  uuid,
  command         uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; source sheet_private.template_versions%rowtype; prior sheet_private.template_versions%rowtype; draft_id uuid:=gen_random_uuid();
begin
  if actor is null or command is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into prior from sheet_private.template_versions v where v.template_id=target_template and v.author_user_id=actor and v.draft_command_id=command;
  if found then
    if prior.source_version_id is distinct from source_version then raise exception 'Command conflict.' using errcode='23505'; end if;
    return jsonb_build_object('versionId',prior.id,'sourceVersionId',prior.source_version_id,'status','DRAFT');
  end if;
  select * into source from sheet_private.template_versions v where v.id=source_version and v.template_id=target_template
    and v.published_at is not null and v.retired_at is null;
  if not found or not sheet_composition.supports_definition(source.system_id,source.format_version,source.definition_key,source.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,source_version_id,draft_command_id,
    definition_key,format_version,source_hash,published_at,retired_at)
  values(draft_id,target_template,source.system_id,actor,null,source.id,command,source.definition_key,source.format_version,source.source_hash,null,null);
  perform individualidades_private.append_template_revision(draft_id,coalesce((select d.definition from individualidades_private.template_revision_definitions d where d.revision_id=source.head_revision_id),individualidades_private.empty_template_definition()));
  return jsonb_build_object('versionId',draft_id,'sourceVersionId',source.id,'status','DRAFT');
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.publish_template_draft (
  target_template uuid,
  target_version  uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare actor uuid:=sheet_private.actor_id(); actor_email text; next_label bigint; draft sheet_private.template_versions%rowtype;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into draft from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template;
  if not found or not sheet_composition.supports_definition(draft.system_id,draft.format_version,draft.definition_key,draft.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if draft.head_revision_id is not null and nullif(current_setting('app.template_publish_head',true),'')::uuid is distinct from draft.head_revision_id then raise exception 'Revision conflict.' using errcode='40001'; end if;
  if draft.published_at is not null then return jsonb_build_object('versionId',draft.id,'versionLabel',draft.version_label); end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.template_authoring (
  operation         text,
  template_id       uuid,
  version_id        uuid,
  command_id        uuid  DEFAULT NULL::uuid,
  expected_revision uuid  DEFAULT NULL::uuid,
  definition        jsonb DEFAULT NULL::jsonb,
  source_revision   uuid  DEFAULT NULL::uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); v sheet_private.template_versions%rowtype; receipt sheet_private.template_authoring_commands%rowtype;
 payload jsonb; rid uuid; result jsonb; fingerprint text; email text; begin
 if actor is null or not public.current_user_access() or not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into email from app_private.account_access where user_id=actor; perform app_private.lock_email(email);
 perform sheet_private.lock_template(template_id);
 if not public.current_user_access() or not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(operation,template_id,version_id,expected_revision,definition,source_revision)::text,'UTF8')),'hex');
 if command_id is not null then
 select * into receipt from sheet_private.template_authoring_commands c where c.actor_id=actor and c.command_id=template_authoring.command_id;
 if found then if receipt.request_hash<>fingerprint then raise exception 'Command conflict.' using errcode='23505'; end if; return receipt.result; end if;
 end if;
 select * into v from sheet_private.template_versions t where t.id=version_id and t.template_id=template_authoring.template_id and t.system_id='individualidades' for update;
 if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if operation='READ' then
 select d.definition into payload from individualidades_private.template_revision_definitions d where d.revision_id=v.head_revision_id;
 return jsonb_build_object('versionId',v.id,'revisionId',v.head_revision_id,'definition',coalesce(payload,individualidades_private.empty_template_definition()));
 elsif operation='HISTORY' then
 return coalesce((select jsonb_agg(jsonb_build_object('revisionId',r.id,'sequence',r.sequence,'authorId',r.author_id,'createdAt',r.created_at,'checksum',r.checksum) order by r.sequence desc) from sheet_private.template_editorial_revisions r where r.version_id=v.id),'[]'::jsonb);
 elsif operation='READ_REVISION' then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return jsonb_build_object('revisionId',source_revision,'definition',payload);
 end if;
 if operation='COPY_REVISION' and command_id is not null and v.published_at is not null and v.retired_at is null then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 rid:=gen_random_uuid();
 insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,definition_key,format_version,source_hash,source_version_id,source_origin,draft_command_id)
 values(rid,v.template_id,v.system_id,actor,v.definition_key,v.format_version,v.source_hash,v.id,'EDITORIAL_REVISION',command_id);
 result:=jsonb_build_object('versionId',rid,'revisionId',individualidades_private.append_template_revision(rid,payload));
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,operation,fingerprint,result);
 return result;
 end if;
 if command_id is null or operation not in ('SAVE','RESTORE','DISCARD') or v.published_at is not null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if v.head_revision_id is distinct from expected_revision then raise exception 'Revision conflict.' using errcode='40001'; end if;
 if operation='DISCARD' then
 insert into sheet_private.template_authoring_audit(actor_id,version_id,operation) values(actor,v.id,'discarded');
 -- Break the deferred head link before cascading revision deletion.
 update sheet_private.template_versions set head_revision_id=null where id=v.id;
 delete from sheet_private.template_versions where id=v.id;
 result:=jsonb_build_object('versionId',v.id,'discarded',true);
 else
 payload:=definition;
 if operation='RESTORE' then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 end if;
 rid:=individualidades_private.append_template_revision(v.id,payload);
 result:=jsonb_build_object('versionId',v.id,'revisionId',rid);
 end if;
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,operation,fingerprint,result);
 return result;
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.template_preview (
  target_version uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare v sheet_private.template_versions%rowtype; payload jsonb; begin
 if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into v from sheet_private.template_versions t where t.id=target_version and t.system_id='individualidades' and t.published_at is not null and t.retired_at is null
 and exists(select 1 from sheet_private.template_grants g where g.template_id=t.template_id and g.user_id=sheet_private.actor_id());
 if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select d.definition into payload from individualidades_private.template_revision_definitions d where d.revision_id=v.head_revision_id;
 return individualidades_private.template_catalog_data()||jsonb_build_object('definition',coalesce(payload,individualidades_private.empty_template_definition()));
end $function$;
