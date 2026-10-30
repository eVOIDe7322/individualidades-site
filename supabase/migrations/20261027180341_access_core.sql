SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION app_private.operator_record_invitation_sent (
  allowlist_id        uuid,
  reason              text,
  expected_project_id text,
  confirmation        text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
  if current_user <> 'postgres' or expected_project_id <> 'individualidades-site'
    or confirmation <> 'RECORD INVITATION SENT FOR ' || allowlist_id::text
    or nullif(btrim(reason),'') is null
    or not exists(select 1 from app_private.authorized_emails a where a.id=allowlist_id and a.is_active) then
    raise exception 'Operator invitation recording failed.' using errcode='42501';
  end if;
  insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
  values('invitation_sent','AUTH_OPERATOR',session_user,allowlist_id,btrim(reason));
end;
$function$;

REVOKE ALL ON FUNCTION "app_private"."operator_record_invitation_sent"(uuid, text, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."operator_record_invitation_sent"(uuid, text, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."operator_record_invitation_sent"(uuid, text, text, text) TO "postgres";
