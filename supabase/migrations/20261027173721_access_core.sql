SET local check_function_bodies = off;

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "anon";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "authenticated";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON SEQUENCES FROM "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON TABLES FROM "anon";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON TABLES FROM "authenticated";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" REVOKE ALL ON TABLES FROM "service_role";

REVOKE ALL ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) FROM "service_role";

REVOKE ALL ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) FROM "service_role";

REVOKE ALL ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) FROM "service_role";

REVOKE ALL ON FUNCTION "public"."current_user_access"() FROM "service_role";

REVOKE ALL ON FUNCTION "public"."current_user_is_system_admin"() FROM "service_role";

CREATE EXTENSION "pg_cron";

CREATE OR REPLACE FUNCTION public.admin_record_invitation_sent (
  allowlist_id uuid,
  reason       text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare current_user_id uuid := auth.uid();
begin
  if current_user_id is null or not exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=current_user_id and a.is_system_admin and a.account_state='ACTIVE' and a.can_access_app
  ) then raise exception 'Access is unavailable.' using errcode='42501'; end if;
  if nullif(btrim(reason),'') is null or not exists(
    select 1 from app_private.authorized_emails a where a.id=allowlist_id and a.is_active
  ) then raise exception 'Invalid request.' using errcode='22023'; end if;
  insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
  values('invitation_sent','SYSTEM_ADMIN',current_user_id::text,allowlist_id,btrim(reason));
end;
$function$;

COMMENT ON EXTENSION "pg_cron" IS 'Job scheduler for PostgreSQL';

SELECT cron.schedule_in_database('purge-expired-access-audit', '15 3 * * *', 'select app_private.purge_expired_access_audit();', 'postgres', NULL, true);
