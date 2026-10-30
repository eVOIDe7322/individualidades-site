SET local check_function_bodies = off;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'access_operator') THEN
    CREATE ROLE access_operator NOLOGIN;
  END IF;
END;
$$;

CREATE SCHEMA "app_private";

CREATE TABLE "app_private"."access_audit_events" (
  "id"          uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "occurred_at" timestamp with time zone NOT NULL DEFAULT now(),
  "operation"   text                     NOT NULL,
  "actor_kind"  text                     NOT NULL,
  "actor_ref"   text                     NOT NULL,
  "target_ref"  uuid                     NOT NULL,
  "reason"      text                     NOT NULL,
  "result"      text                     NOT NULL DEFAULT 'completed'::text,
  "expires_at"  timestamp with time zone NOT NULL DEFAULT (now() + '90 days'::interval),
  CONSTRAINT "access_audit_events_actor_kind_check" CHECK ((actor_kind = ANY (ARRAY['SYSTEM_ADMIN'::text, 'AUTH_OPERATOR'::text]))),
  CONSTRAINT "access_audit_events_operation_check"
    CHECK
    ((operation = ANY (ARRAY['allowlist_added'::text, 'allowlist_revoked'::text, 'account_disabled'::text, 'account_activated'::text, 'system_admin_granted'::text,
    'system_admin_revoked'::text, 'invitation_sent'::text]))),
  CONSTRAINT "access_audit_events_pkey" PRIMARY KEY (id),
  CONSTRAINT "access_audit_events_reason_check" CHECK ((length(btrim(reason)) > 0)),
  CONSTRAINT "access_audit_events_result_check" CHECK ((result = 'completed'::text))
);

ALTER TABLE "app_private"."access_audit_events"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "app_private"."access_audit_events"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "app_private"."account_access" (
  "user_id"          uuid                     NOT NULL,
  "normalized_email" text                     NOT NULL,
  "account_state"    text                     NOT NULL DEFAULT 'ACTIVE'::text,
  "can_access_app"   boolean                  NOT NULL DEFAULT true,
  "can_use_ai"       boolean                  NOT NULL DEFAULT false,
  "is_system_admin"  boolean                  NOT NULL DEFAULT false,
  "created_at"       timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"       timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "account_access_account_state_check" CHECK ((account_state = ANY (ARRAY['ACTIVE'::text, 'DISABLED'::text]))),
  CONSTRAINT "account_access_normalized_email_check" CHECK (((normalized_email = lower(btrim(normalized_email))) AND (normalized_email <> ''::text))),
  CONSTRAINT "account_access_pkey" PRIMARY KEY (user_id)
);

ALTER TABLE "app_private"."account_access"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "app_private"."account_access"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "app_private"."authorized_emails" (
  "id"               uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "normalized_email" text                     NOT NULL,
  "is_active"        boolean                  NOT NULL DEFAULT true,
  "created_at"       timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"       timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "authorized_emails_normalized_email_check" CHECK (((normalized_email = lower(btrim(normalized_email))) AND (normalized_email <> ''::text))),
  CONSTRAINT "authorized_emails_normalized_email_key" UNIQUE (normalized_email),
  CONSTRAINT "authorized_emails_pkey" PRIMARY KEY (id)
);

ALTER TABLE "app_private"."authorized_emails"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "app_private"."authorized_emails"
  FORCE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION app_private.audit_access_mutation()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare
  audit_reason text := nullif(btrim(current_setting('app.access_audit_reason', true)), '');
  operator_identity text := nullif(btrim(current_setting('app.operator_principal', true)), '');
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
    actor := coalesce(auth.uid()::text, operator_identity, current_user);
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
    actor := coalesce(auth.uid()::text, operator_identity, current_user);
    actor_type := case when auth.uid() is not null then 'SYSTEM_ADMIN' else 'AUTH_OPERATOR' end;
    insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
    values(action,actor_type,actor,new.user_id,audit_reason);
    return new;
  end if;
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.authorize_google_identity()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare identity_email text := app_private.normalize_email(new.identity_data ->> 'email');
begin
  if new.provider = 'google' then
    if identity_email is null or new.identity_data -> 'email_verified' is distinct from 'true'::jsonb then
      raise exception 'Identity is not authorized.' using errcode = '42501';
    end if;
    perform app_private.lock_email(identity_email);
    if not exists(select 1 from app_private.authorized_emails a where a.normalized_email=identity_email and a.is_active) then
      raise exception 'Identity is not authorized.' using errcode = '42501';
    end if;
  end if;
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.before_user_created (
  event jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare
  user_email text := app_private.normalize_email(event #>> '{user,email}');
  provider text := event #>> '{user,app_metadata,provider}';
begin
  if user_email is null then return jsonb_build_object('error',jsonb_build_object('http_code',403,'message','This account cannot be created.')); end if;
  perform app_private.lock_email(user_email);
  if provider = 'google' and event #>> '{user,user_metadata,email_verified}' is distinct from 'true' then
    return jsonb_build_object('error',jsonb_build_object('http_code',403,'message','This account cannot be created.'));
  end if;
  if not exists(select 1 from app_private.authorized_emails a where a.normalized_email=user_email and a.is_active) then
    return jsonb_build_object('error',jsonb_build_object('http_code',403,'message','This account cannot be created.'));
  end if;
  return '{}'::jsonb;
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.custom_access_token (
  event jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
declare user_id uuid := nullif(event ->> 'user_id','')::uuid; token_email text := app_private.normalize_email(event #>> '{claims,email}');
begin
  if user_id is null or token_email is null then raise exception 'Access is unavailable.' using errcode = '42501'; end if;
  perform app_private.lock_email(token_email);
  if not exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=user_id and a.normalized_email=token_email and a.account_state='ACTIVE' and a.can_access_app
  ) then raise exception 'Access is unavailable.' using errcode = '42501'; end if;
  return jsonb_build_object('claims',event -> 'claims');
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.lock_email (
  value text
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select pg_advisory_xact_lock(hashtextextended(app_private.normalize_email(value), 913)); $function$;

CREATE OR REPLACE FUNCTION app_private.normalize_email (
  value text
)
  RETURNS text
  LANGUAGE sql
  IMMUTABLE
  STRICT
  SET search_path TO ''
  AS $function$ select lower(btrim(value)); $function$;

CREATE OR REPLACE FUNCTION app_private.operator_authorize_email (
  email               text,
  allowed             boolean,
  reason              text,
  expected_project_id text,
  confirmation        text,
  operator_principal  text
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
    or normalized is null or normalized='' or nullif(btrim(reason),'') is null or nullif(btrim(operator_principal),'') is null then
    raise exception 'Operator authorization failed.' using errcode='42501';
  end if;
  if not allowed and not exists(select 1 from app_private.authorized_emails a where a.normalized_email=normalized) then
    raise exception 'Operator target is not eligible.' using errcode='42501';
  end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform set_config('app.operator_principal',btrim(operator_principal),true);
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
  confirmation        text,
  operator_principal  text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare target_email text; expected_confirmation text := case when grant_access then 'GRANT SYSTEM ADMIN TO ' else 'REVOKE SYSTEM ADMIN FROM ' end || target_user_id::text;
begin
  if current_user <> 'postgres' or expected_project_id <> 'individualidades-site' or confirmation <> expected_confirmation
    or nullif(btrim(reason),'') is null or nullif(btrim(operator_principal),'') is null then
    raise exception 'Operator authorization failed.' using errcode='42501';
  end if;
  select app_private.normalize_email(u.email) into target_email from auth.users u where u.id=target_user_id and u.email_confirmed_at is not null;
  if target_email is null or not exists(select 1 from app_private.authorized_emails a where a.normalized_email=target_email and a.is_active) then
    raise exception 'Operator target is not eligible.' using errcode='42501';
  end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform set_config('app.operator_principal',btrim(operator_principal),true);
  perform app_private.lock_email(target_email);
  insert into app_private.account_access(user_id,normalized_email,is_system_admin) values(target_user_id,target_email,grant_access)
  on conflict(user_id) do update set is_system_admin=grant_access,updated_at=now();
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.provision_account_access()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare normalized text := app_private.normalize_email(new.email);
begin
  perform app_private.lock_email(normalized);
  if normalized is null or not exists(select 1 from app_private.authorized_emails a where a.normalized_email=normalized and a.is_active) then
    raise exception 'User authorization is unavailable.' using errcode = '42501';
  end if;
  insert into app_private.account_access(user_id,normalized_email) values(new.id,normalized)
  on conflict(user_id) do update set normalized_email=excluded.normalized_email,updated_at=now();
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app_private.purge_expired_access_audit()
  RETURNS bigint
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare removed bigint;
begin
  delete from app_private.access_audit_events where expires_at <= now();
  get diagnostics removed = row_count;
  return removed;
end;
$function$;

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
    select 1 from app_private.account_access a
    where a.user_id=current_user_id and a.is_system_admin and a.account_state='ACTIVE' and a.can_access_app
  ) then raise exception 'Access is unavailable.' using errcode='42501'; end if;
  if nullif(btrim(reason),'') is null or not exists(
    select 1 from app_private.authorized_emails a where a.id=allowlist_id and a.is_active
  ) then raise exception 'Invalid request.' using errcode='22023'; end if;
  insert into app_private.access_audit_events(operation,actor_kind,actor_ref,target_ref,reason)
  values('invitation_sent','SYSTEM_ADMIN',current_user_id::text,allowlist_id,btrim(reason));
end;
$function$;

REVOKE ALL ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.admin_set_account_state (
  target_user_id uuid,
  state          text,
  reason         text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare current_user_id uuid := auth.uid(); target_email text;
begin
  if current_user_id is null or not exists(select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active where a.user_id=current_user_id and a.is_system_admin and a.account_state='ACTIVE' and a.can_access_app) then
    raise exception 'Access is unavailable.' using errcode = '42501';
  end if;
  if state not in ('ACTIVE','DISABLED') or nullif(btrim(reason),'') is null then raise exception 'Invalid request.' using errcode='22023'; end if;
  select normalized_email into target_email from app_private.account_access where user_id=target_user_id;
  if target_email is null then raise exception 'Invalid request.' using errcode='22023'; end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform app_private.lock_email(target_email);
  update app_private.account_access set account_state=state,updated_at=now() where user_id=target_user_id;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.admin_set_email_authorization (
  email   text,
  allowed boolean,
  reason  text
)
  RETURNS uuid
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare current_user_id uuid := auth.uid(); normalized text := app_private.normalize_email(email); row_id uuid;
begin
  if current_user_id is null or not exists(select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active where a.user_id=current_user_id and a.is_system_admin and a.account_state='ACTIVE' and a.can_access_app) then
    raise exception 'Access is unavailable.' using errcode = '42501';
  end if;
  if normalized is null or normalized='' or nullif(btrim(reason),'') is null then raise exception 'Invalid request.' using errcode='22023'; end if;
  perform set_config('app.access_audit_reason',btrim(reason),true);
  perform app_private.lock_email(normalized);
  insert into app_private.authorized_emails(normalized_email,is_active) values(normalized,allowed)
  on conflict(normalized_email) do update set is_active=excluded.is_active,updated_at=now()
  returning id into row_id;
  return row_id;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.current_user_access()
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
  select exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=(select auth.uid()) and a.account_state='ACTIVE' and a.can_access_app
  );
$function$;

REVOKE ALL ON FUNCTION "public"."current_user_access"() FROM PUBLIC, "anon";

CREATE OR REPLACE FUNCTION public.current_user_is_system_admin()
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
  select exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=(select auth.uid()) and a.account_state='ACTIVE' and a.can_access_app and a.is_system_admin
  );
$function$;

REVOKE ALL ON FUNCTION "public"."current_user_is_system_admin"() FROM PUBLIC, "anon";

ALTER TABLE "app_private"."account_access"
  ADD CONSTRAINT "account_access_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE INDEX access_audit_expiration_idx ON app_private.access_audit_events USING btree (expires_at);

CREATE INDEX account_access_email_idx ON app_private.account_access USING btree (normalized_email);

CREATE TRIGGER account_access_audit
  AFTER INSERT OR UPDATE ON app_private.account_access
  FOR EACH ROW
  EXECUTE FUNCTION app_private.audit_access_mutation();

CREATE TRIGGER authorized_emails_audit
  AFTER INSERT OR UPDATE ON app_private.authorized_emails
  FOR EACH ROW
  EXECUTE FUNCTION app_private.audit_access_mutation();

CREATE TRIGGER auth_google_identity_guard
  BEFORE INSERT OR UPDATE ON auth.identities
  FOR EACH ROW
  EXECUTE FUNCTION app_private.authorize_google_identity();

CREATE TRIGGER auth_user_access_provision
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION app_private.provision_account_access();

CREATE POLICY "account_access_auth_read" ON "app_private"."account_access"
  FOR SELECT
  TO "supabase_auth_admin"
  USING (true);

CREATE POLICY "authorized_emails_auth_read" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "supabase_auth_admin"
  USING (true);

REVOKE ALL ON FUNCTION "app_private"."audit_access_mutation"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."audit_access_mutation"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."audit_access_mutation"() TO "postgres";

REVOKE ALL ON FUNCTION "app_private"."authorize_google_identity"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."authorize_google_identity"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."authorize_google_identity"() TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."authorize_google_identity"() TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."before_user_created"(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."before_user_created"(jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."before_user_created"(jsonb) TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."before_user_created"(jsonb) TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."custom_access_token"(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."custom_access_token"(jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."custom_access_token"(jsonb) TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."custom_access_token"(jsonb) TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."lock_email"(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."lock_email"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."lock_email"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."lock_email"(text) TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."normalize_email"(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."normalize_email"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."normalize_email"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."normalize_email"(text) TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text, text) TO "postgres";

REVOKE ALL ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text, text) TO "postgres";

REVOKE ALL ON FUNCTION "app_private"."provision_account_access"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."provision_account_access"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."provision_account_access"() TO "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."provision_account_access"() TO "supabase_auth_admin";

REVOKE ALL ON FUNCTION "app_private"."purge_expired_access_audit"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."purge_expired_access_audit"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."purge_expired_access_audit"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_record_invitation_sent"(uuid, text) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_set_account_state"(uuid, text, text) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_set_email_authorization"(text, boolean, text) TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."current_user_access"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."current_user_access"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."current_user_access"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."current_user_access"() TO "service_role";

GRANT EXECUTE ON FUNCTION "public"."current_user_is_system_admin"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."current_user_is_system_admin"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."current_user_is_system_admin"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."current_user_is_system_admin"() TO "service_role";

GRANT USAGE ON SCHEMA "app_private" TO "supabase_auth_admin";

GRANT SELECT ON TABLE "app_private"."account_access" TO "supabase_auth_admin";

GRANT SELECT ON TABLE "app_private"."authorized_emails" TO "supabase_auth_admin";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" REVOKE ALL ON FUNCTIONS FROM PUBLIC;
