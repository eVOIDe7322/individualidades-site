SET local check_function_bodies = off;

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
          'templateName',t.name,'versionLabel',v.version_label,'publishedAt',v.published_at,'isCurrent',coalesce(t.current_version_id=v.id,false)) item
    from sheet_private.template_grants g join sheet_private.templates t on t.id=g.template_id
    join sheet_private.template_versions v on v.template_id=t.id join sheet_private.rpg_systems r on r.id=t.system_id
    where g.user_id=sheet_private.actor_id() and v.published_at is not null and v.retired_at is null
      and sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash)
  ) q),'[]'::jsonb);
end $function$;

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
      'sourceVersionId',v.source_version_id,'sourceVersionLabel',source.version_label,'isCurrent',coalesce(t.current_version_id=v.id,false),
      'createdAt',coalesce(v.published_at,v.created_at)) order by v.published_at desc nulls first,v.id)
    from sheet_private.template_versions v join sheet_private.templates t on t.id=v.template_id
    left join sheet_private.template_versions source on source.id=v.source_version_id
    where v.template_id=target_template),'[]'::jsonb);
end $function$;
