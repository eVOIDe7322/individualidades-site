SET local check_function_bodies = off;

DROP FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text, text);

DROP FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text, text);

CREATE OR REPLACE FUNCTION app_private.audit_access_mutation()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare
  audit_reason text := nullif(btrim(current_setting('app.access_audit_reason', true)), '');
  actor text;
  actor_type text;
  action text;
begin
  if tg_table_name = 'authorized_emails' then
    if tg_op = 'INSERT' and new.is_active then action := 'allowlist_added';
    elsif tg_op = 'INSERT' then action := 'allowlist_revoked';
    elsif old.is_active is distinct from new.is_active and new.is_active then action := 'allowlist_added';
    elsif old.is_active is distinct from new.is_active and not new.is_active then action := 'allowlist_revoked';
    else return new; end if;
    if audit_reason is null then raise exception 'Administrative reason is required.' using errcode = '22023'; end if;
    actor := coalesce(auth.uid()::text, session_user);
    actor_type := case when auth.uid() is not null then 'SYSTEM_ADMIN' else 'AUTH_OPERATOR' end;
    insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
    values(action,actor_type,actor,new.id,audit_reason);
    return new;
  end if;
  if tg_table_name = 'account_access' then
    if tg_op = 'INSERT' and new.is_system_admin then
      action := 'system_admin_granted';
    elsif tg_op = 'UPDATE' and old.account_state is distinct from new.account_state then
      action := case when new.account_state = 'DISABLED' then 'account_disabled' else 'account_activated' end;
    elsif tg_op = 'UPDATE' and old.is_system_admin is distinct from new.is_system_admin then
      action := case when new.is_system_admin then 'system_admin_granted' else 'system_admin_revoked' end;
    else return new; end if;
    if action is null then return new; end if;
    if audit_reason is null then raise exception 'Administrative reason is required.' using errcode = '22023'; end if;
    actor := coalesce(auth.uid()::text, session_user);
    actor_type := case when auth.uid() is not null then 'SYSTEM_ADMIN' else 'AUTH_OPERATOR' end;
    insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
    values(action,actor_type,actor,new.user_id,audit_reason);
    return new;
  end if;
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.operator_authorize_email (
  email               text,
  allowed             boolean,
  reason              text,
  expected_project_id text,
  confirmation        text
)
  RETURNS uuid
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare normalized text := app_private.normalize_email(email); row_id uuid; expected_confirmation text;
begin
  expected_confirmation := case when allowed then 'AUTHORIZE ' else 'REVOKE ' end || normalized;
  if current_user <> 'postgres' or expected_project_id <> 'individualidades-site' or confirmation <> expected_confirmation
    or normalized is null or normalized='' or nullif(btrim(reason),'') is null then
    raise exception 'Operator authorization failed.' using errcode='42501';
  end if;
  if not allowed and not exists(select 1 from app_private.authorized_emails a where a.normalized_email=normalized) then
    raise exception 'Operator target is not eligible.' using errcode='42501';
  end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform app_private.lock_email(normalized);
  insert into app_private.authorized_emails(normalized_email,is_active) values(normalized,allowed)
  on conflict(normalized_email) do update set is_active=excluded.is_active,updated_at=now()
  returning id into row_id;
  return row_id;
end;
$function$;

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
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform app_private.lock_email(target_email);
  insert into app_private.account_access(user_id,normalized_email,is_system_admin) values(target_user_id,target_email,grant_access)
  on conflict(user_id) do update set is_system_admin=grant_access,updated_at=now();
end;
$function$;

REVOKE ALL ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text) TO "postgres";

REVOKE ALL ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text) TO "postgres";
