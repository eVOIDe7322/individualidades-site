SET local check_function_bodies = off;

-- Temporary privilege required to transfer the replacement RPC to sheet_api.
GRANT CREATE ON SCHEMA sheet_private, sheet_composition TO sheet_api;

ALTER TABLE "sheet_private"."template_versions"
  DROP CONSTRAINT "template_versions_check1";

DROP FUNCTION "public"."create_template_draft"(uuid, uuid);

DROP FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid);

ALTER TABLE "sheet_private"."template_versions"
  ADD COLUMN "draft_command_id" uuid;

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
    or event_reason is null or length(btrim(event_reason))=0 or length(event_reason)>500
    or event_reason ~* '[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}' then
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

CREATE OR REPLACE FUNCTION public.create_template_draft (
  template_id       uuid,
  source_version_id uuid,
  command_id        uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.create_template_draft(template_id,source_version_id,command_id); $function$;

REVOKE ALL ON FUNCTION "public"."create_template_draft"(uuid, uuid, uuid) FROM PUBLIC, "anon", "service_role";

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
  return jsonb_build_object('versionId',draft_id,'sourceVersionId',source.id,'status','DRAFT');
end $function$;

ALTER FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid, uuid) OWNER TO "sheet_api";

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
  select * into draft from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.source_version_id is not null;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if draft.published_at is not null then return jsonb_build_object('versionId',draft.id,'versionLabel',draft.version_label); end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $function$;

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
  select a.user_id into next_author from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
    where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
  if next_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if next_author=old_author then return; end if;
  if exists(select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
      where a.user_id=old_author and a.account_state='ACTIVE' and a.can_access_app) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set author_user_id=next_author where id=target_template;
  perform app_private.record_template_audit('template_author_recovered',next_author,target_template,reason);
end $function$;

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
  if exists(select 1 from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.published_at is not null and v.retired_at is not null) then return; end if;
  update sheet_private.template_versions set retired_at=now() where id=target_version and template_id=target_template and published_at is not null and retired_at is null;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set current_version_id=null where id=target_template and current_version_id=target_version;
end $function$;

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_check1" CHECK (((published_at IS NOT NULL) OR ((source_version_id IS NOT NULL) AND (draft_command_id IS NOT NULL))));

CREATE UNIQUE INDEX template_draft_command_unique ON sheet_private.template_versions USING btree (template_id, author_user_id, draft_command_id)
  WHERE (draft_command_id IS NOT NULL);

GRANT EXECUTE ON FUNCTION "public"."create_template_draft"(uuid, uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_template_draft"(uuid, uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_template_draft"(uuid, uuid, uuid) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template_draft"(uuid, uuid, uuid) TO "sheet_api";

REVOKE CREATE ON SCHEMA sheet_private, sheet_composition FROM sheet_api;
