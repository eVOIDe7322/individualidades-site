SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION app_private.purge_expired_access_audit()
  RETURNS bigint
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare removed bigint;
begin
  delete from sheet_private.template_authoring_audit where expires_at <= now();
  delete from app_private.access_audit_events where expires_at <= now();
  get diagnostics removed = row_count;
  return removed;
end;
$function$;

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
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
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
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if draft.head_revision_id is not null and nullif(current_setting('app.template_publish_head',true),'')::uuid is distinct from draft.head_revision_id then raise exception 'Revision conflict.' using errcode='40001'; end if;
  if draft.published_at is not null then return jsonb_build_object('versionId',draft.id,'versionLabel',draft.version_label); end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.supports_definition (
  system     text,
  format     integer,
  definition text,
  source     text
)
  RETURNS boolean
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ select coalesce(system='individualidades' and format=1 and definition in ('blank-character-v1','individualidades-template-v1')
  and source='1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',false); $function$;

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
      'headRevisionId',v.head_revision_id,'sourceVersionId',v.source_version_id,'sourceVersionLabel',source.version_label,'isCurrent',coalesce(t.current_version_id=v.id,false),
      'createdAt',coalesce(v.published_at,v.created_at)) order by v.published_at desc nulls first,v.id)
    from sheet_private.template_versions v join sheet_private.templates t on t.id=v.template_id
    left join sheet_private.template_versions source on source.id=v.source_version_id
    where v.template_id=target_template),'[]'::jsonb);
end $function$;
GRANT USAGE ON SCHEMA extensions TO sheet_api;
GRANT EXECUTE ON FUNCTION extensions.jsonb_matches_schema(json,jsonb) TO sheet_api;
