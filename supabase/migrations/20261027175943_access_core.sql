SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION app_private.operator_set_system_admin (
  target_user_id      uuid,
  grant_access        boolean,
  reason              text,
  expected_project_id text,
  confirmation        text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare target_email text; expected_confirmation text := case when grant_access then 'GRANT SYSTEM ADMIN TO ' else 'REVOKE SYSTEM ADMIN FROM ' end || target_user_id::text;
begin
  if current_user <> 'postgres' or expected_project_id <> 'individualidades-site' or confirmation <> expected_confirmation
    or nullif(btrim(reason),'') is null then
    raise exception 'Operator authorization failed.' using errcode='42501';
  end if;
  select app_private.normalize_email(u.email) into target_email from auth.users u where u.id=target_user_id and u.email_confirmed_at is not null;
  if target_email is null or not exists(select 1 from app_private.authorized_emails a where a.normalized_email=target_email and a.is_active) then
    raise exception 'Operator target is not eligible.' using errcode='42501';
  end if;
  if exists(select 1 from app_private.account_access a where a.user_id=target_user_id and a.is_system_admin=grant_access) then
    raise exception 'Operator state is unchanged.' using errcode='22023';
  end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform app_private.lock_email(target_email);
  insert into app_private.account_access(user_id,normalized_email,is_system_admin) values(target_user_id,target_email,grant_access)
  on conflict(user_id) do update set is_system_admin=grant_access,updated_at=now();
end;
$function$;
