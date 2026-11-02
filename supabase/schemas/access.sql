create schema if not exists app_private;
create extension if not exists pg_cron with schema pg_catalog;
create extension if not exists pg_net with schema extensions;
create extension if not exists supabase_vault with schema vault;
do $$
begin
  if not exists (select 1 from pg_catalog.pg_roles where rolname = 'access_operator') then
    create role access_operator nologin;
  end if;
end;
$$;
revoke all on schema app_private from public, anon, authenticated, service_role;
grant usage on schema app_private to supabase_auth_admin;

create table app_private.authorized_emails (
  id uuid primary key default gen_random_uuid(),
  normalized_email text not null unique check (normalized_email = lower(btrim(normalized_email)) and normalized_email <> ''),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table app_private.account_access (
  user_id uuid primary key references auth.users(id) on delete cascade,
  normalized_email text not null check (normalized_email = lower(btrim(normalized_email)) and normalized_email <> ''),
  account_state text not null default 'ACTIVE' check (account_state in ('ACTIVE', 'DISABLED')),
  can_access_app boolean not null default true,
  can_use_ai boolean not null default false,
  is_system_admin boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index account_access_email_idx on app_private.account_access (normalized_email);

create table app_private.access_audit_events (
  id uuid primary key default gen_random_uuid(),
  occurred_at timestamptz not null default now(),
  operation text not null check (operation in ('allowlist_added','allowlist_revoked','account_disabled','account_activated','system_admin_granted','system_admin_revoked','invitation_sent','template_grant_added','template_grant_removed','template_author_recovered')),
  actor_kind text not null check (actor_kind in ('SYSTEM_ADMIN','AUTH_OPERATOR','TEMPLATE_AUTHOR')),
  actor_ref text not null,
  target_ref uuid not null,
  context_ref uuid,
  reason text not null check (length(btrim(reason)) > 0),
  result text not null default 'completed' check (result = 'completed'),
  expires_at timestamptz not null default (now() + interval '90 days')
);
create index access_audit_expiration_idx on app_private.access_audit_events (expires_at);

alter table app_private.authorized_emails enable row level security;
alter table app_private.authorized_emails force row level security;
create policy authorized_emails_auth_read on app_private.authorized_emails for select to supabase_auth_admin using (true);
alter table app_private.account_access enable row level security;
alter table app_private.account_access force row level security;
create policy account_access_auth_read on app_private.account_access for select to supabase_auth_admin using (true);
alter table app_private.access_audit_events enable row level security;
alter table app_private.access_audit_events force row level security;
create policy access_audit_operator_read on app_private.access_audit_events
for select to access_operator using (true);

revoke all on all tables in schema app_private from public, anon, authenticated, service_role;
revoke all on all sequences in schema app_private from public, anon, authenticated, service_role;
grant select on app_private.authorized_emails, app_private.account_access to supabase_auth_admin;
grant usage on schema app_private to access_operator;
grant select on app_private.access_audit_events to access_operator;
alter default privileges for role postgres in schema app_private revoke all on tables from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema app_private revoke all on sequences from public, anon, authenticated, service_role;
alter default privileges for role postgres revoke execute on functions from public;
alter default privileges for role postgres in schema public revoke all on tables from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public revoke all on sequences from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema public revoke execute on functions from public, anon, authenticated, service_role;

create function app_private.normalize_email(value text)
returns text language sql immutable strict set search_path = ''
as $$ select lower(btrim(value)); $$;

create function app_private.lock_email(value text)
returns void language sql volatile set search_path = ''
as $$ select pg_advisory_xact_lock(hashtextextended(app_private.normalize_email(value), 913)); $$;

create function app_private.audit_access_mutation()
returns trigger language plpgsql set search_path = ''
as $$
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
$$;
create trigger authorized_emails_audit after insert or update on app_private.authorized_emails
for each row execute function app_private.audit_access_mutation();
create trigger account_access_audit after insert or update on app_private.account_access
for each row execute function app_private.audit_access_mutation();

create function app_private.record_template_audit(event_operation text, target_user uuid, template_context uuid, event_reason text)
returns void language plpgsql volatile security definer set search_path = ''
as $$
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
$$;
revoke all on function app_private.record_template_audit(text,uuid,uuid,text) from public,anon,authenticated,service_role,access_operator;
grant execute on function app_private.record_template_audit(text,uuid,uuid,text) to sheet_api;

create function app_private.provision_account_access()
returns trigger language plpgsql security definer set search_path = ''
as $$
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
$$;
create trigger auth_user_access_provision after insert on auth.users
for each row execute function app_private.provision_account_access();

create function app_private.authorize_google_identity()
returns trigger language plpgsql set search_path = ''
as $$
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
$$;
create trigger auth_google_identity_guard before insert or update on auth.identities
for each row execute function app_private.authorize_google_identity();

create function app_private.before_user_created(event jsonb)
returns jsonb language plpgsql set search_path = ''
as $$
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
$$;

create function app_private.custom_access_token(event jsonb)
returns jsonb language plpgsql volatile set search_path = ''
as $$
declare event_user_id uuid := nullif(event ->> 'user_id','')::uuid; token_email text := app_private.normalize_email(event #>> '{claims,email}');
begin
  if event_user_id is null or token_email is null then raise exception 'Access is unavailable.' using errcode = '42501'; end if;
  perform app_private.lock_email(token_email);
  if not exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=event_user_id and a.normalized_email=token_email and a.account_state='ACTIVE' and a.can_access_app
  ) then raise exception 'Access is unavailable.' using errcode = '42501'; end if;
  return jsonb_build_object('claims',event -> 'claims');
end;
$$;

create function public.current_user_access()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=(select auth.uid()) and a.account_state='ACTIVE' and a.can_access_app
  );
$$;

create function public.current_user_is_system_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists(
    select 1 from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=(select auth.uid()) and a.account_state='ACTIVE' and a.can_access_app and a.is_system_admin
  );
$$;

create function public.admin_list_authorized_emails()
returns table (
  email text,
  authorization_active boolean,
  has_active_account boolean,
  has_disabled_account boolean,
  authorized_at timestamptz
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if auth.uid() is null or not public.current_user_is_system_admin() then
    raise exception 'Access is unavailable.' using errcode = '42501';
  end if;

  return query
    select
      a.normalized_email,
      a.is_active,
      coalesce(bool_or(aa.account_state = 'ACTIVE' and aa.can_access_app), false),
      coalesce(bool_or(aa.account_state = 'DISABLED' or not aa.can_access_app), false),
      a.created_at
    from app_private.authorized_emails a
    left join app_private.account_access aa on aa.normalized_email = a.normalized_email
    group by a.id, a.normalized_email, a.is_active, a.created_at
    order by a.normalized_email;
end;
$$;

create function public.admin_set_email_authorization(email text, allowed boolean, reason text)
returns uuid language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function public.admin_set_account_state(target_user_id uuid, state text, reason text)
returns void language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function app_private.operator_set_system_admin(target_user_id uuid, grant_access boolean, reason text, expected_project_id text, confirmation text)
returns void language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function public.admin_record_invitation_sent(allowlist_id uuid, reason text)
returns void language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function app_private.operator_authorize_email(email text, allowed boolean, reason text, expected_project_id text, confirmation text)
returns uuid language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function app_private.operator_record_invitation_sent(allowlist_id uuid, reason text, expected_project_id text, confirmation text)
returns void language plpgsql volatile security definer set search_path = ''
as $$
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
$$;

create function app_private.purge_expired_access_audit()
returns bigint language plpgsql volatile security definer set search_path = ''
as $$
declare removed bigint;
begin
  delete from sheet_private.template_authoring_audit where expires_at <= now();
  delete from app_private.access_audit_events where expires_at <= now();
  get diagnostics removed = row_count;
  return removed;
end;
$$;

create table app_private.access_audit_alert_state (
  singleton boolean primary key default true check (singleton),
  installed_at timestamptz not null default now(),
  alert_key text,
  request_id bigint,
  request_started_at timestamptz,
  attempts smallint not null default 0 check (attempts between 0 and 3),
  last_http_status integer,
  delivered_at timestamptz,
  updated_at timestamptz not null default now()
);
alter table app_private.access_audit_alert_state enable row level security;
alter table app_private.access_audit_alert_state force row level security;

create function app_private.monitor_access_audit_retention()
returns void language plpgsql volatile security definer set search_path = ''
as $$
declare
  purge_job_id bigint;
  latest_run_id bigint;
  latest_status text;
  latest_started_at timestamptz;
  current_alert_key text;
  state app_private.access_audit_alert_state%rowtype;
  response_status integer;
  response_timed_out boolean;
  webhook_url text;
  queued_request_id bigint;
begin
  insert into app_private.access_audit_alert_state(singleton) values(true) on conflict(singleton) do nothing;
  select jobid into purge_job_id from cron.job where jobname = 'purge-expired-access-audit';
  if purge_job_id is null then
    raise exception 'Access audit retention job is unavailable.';
  end if;

  select runid, status, start_time into latest_run_id, latest_status, latest_started_at
  from cron.job_run_details where jobid = purge_job_id
  order by start_time desc limit 1;

  select * into state from app_private.access_audit_alert_state where singleton for update;
  if latest_run_id is not null and latest_status not in ('succeeded', 'running') then
    current_alert_key := 'purge-failed:' || latest_run_id::text;
  elsif coalesce(latest_started_at,state.installed_at) < now() - interval '26 hours' then
    current_alert_key := 'purge-missing:' || to_char(date_trunc('day', now() at time zone 'UTC'), 'YYYY-MM-DD');
  end if;

  if current_alert_key is null then
    if state.alert_key is null then return; end if;
    if state.delivered_at is not null then
      update app_private.access_audit_alert_state set alert_key=null, request_id=null, request_started_at=null,
        attempts=0, last_http_status=null, delivered_at=null, updated_at=now() where singleton;
      return;
    end if;
  end if;

  if current_alert_key is not null and state.alert_key is distinct from current_alert_key then
    update app_private.access_audit_alert_state set alert_key=current_alert_key, request_id=null,
      request_started_at=null, attempts=0, last_http_status=null, delivered_at=null, updated_at=now()
    where singleton returning * into state;
  end if;
  if state.delivered_at is not null then return; end if;

  if state.request_id is not null then
    select status_code, timed_out into response_status, response_timed_out
    from net._http_response where id=state.request_id;
    if not found and state.request_started_at > now() - interval '2 minutes' then return; end if;
    if found and response_status between 200 and 299 and coalesce(response_timed_out,false)=false then
      update app_private.access_audit_alert_state set delivered_at=now(), last_http_status=response_status,
        request_id=null, request_started_at=null, updated_at=now() where singleton;
      return;
    end if;
    update app_private.access_audit_alert_state set last_http_status=response_status,
      request_id=null, request_started_at=null, updated_at=now() where singleton returning * into state;
  end if;

  if state.attempts >= 3 then
    raise exception 'Access audit alert delivery failed after retries.';
  end if;

  select decrypted_secret into webhook_url
  from vault.decrypted_secrets where name='discord_access_audit_webhook';
  if webhook_url is null or webhook_url !~ '^https://discord\.com/api/webhooks/[0-9]+/[^[:space:]]+$' then
    raise exception 'Access audit alert destination is not configured.';
  end if;

  queued_request_id := net.http_post(
    url := webhook_url,
    body := jsonb_build_object(
      'content', format('Falha na retenção da auditoria de acesso. Evento: %s. Execução: %s.',
        case when state.alert_key like 'purge-failed:%' then 'purge_failed' else 'purge_missing' end,
        case when state.alert_key like 'purge-failed:%' then split_part(state.alert_key, ':', 2) else 'sem execução recente' end),
      'allowed_mentions', jsonb_build_object('parse', jsonb_build_array())
    ),
    timeout_milliseconds := 10000
  );
  update app_private.access_audit_alert_state set request_id=queued_request_id,
    request_started_at=now(), attempts=attempts+1, updated_at=now() where singleton;
end;
$$;

select cron.schedule('purge-expired-access-audit', '15 3 * * *', 'select app_private.purge_expired_access_audit();');
select cron.schedule('monitor-access-audit-retention', '*/5 * * * *', 'select app_private.monitor_access_audit_retention();');

revoke all on all functions in schema app_private from public, anon, authenticated, service_role;
revoke all on table app_private.access_audit_alert_state from public, anon, authenticated, service_role, access_operator;
revoke all on function public.current_user_access() from public, anon, service_role;
revoke all on function public.current_user_is_system_admin() from public, anon, service_role;
revoke all on function public.admin_list_authorized_emails() from public, anon, service_role;
revoke all on function public.admin_set_email_authorization(text,boolean,text) from public, anon, service_role;
revoke all on function public.admin_set_account_state(uuid,text,text) from public, anon, service_role;
revoke all on function public.admin_record_invitation_sent(uuid,text) from public, anon, service_role;
grant execute on function public.current_user_access() to authenticated;
grant execute on function public.current_user_is_system_admin() to authenticated;
grant execute on function public.admin_list_authorized_emails() to authenticated;
grant execute on function public.admin_set_email_authorization(text,boolean,text) to authenticated;
grant execute on function public.admin_set_account_state(uuid,text,text) to authenticated;
grant execute on function public.admin_record_invitation_sent(uuid,text) to authenticated;
grant execute on function app_private.before_user_created(jsonb) to supabase_auth_admin;
grant execute on function app_private.custom_access_token(jsonb) to supabase_auth_admin;
grant execute on function app_private.authorize_google_identity() to supabase_auth_admin;
grant execute on function app_private.provision_account_access() to supabase_auth_admin;
grant execute on function app_private.operator_set_system_admin(uuid,boolean,text,text,text) to postgres;
grant execute on function app_private.operator_authorize_email(text,boolean,text,text,text) to postgres;
grant execute on function app_private.operator_record_invitation_sent(uuid,text,text,text) to postgres;
grant execute on function app_private.operator_set_system_admin(uuid,boolean,text,text,text) to access_operator;
grant execute on function app_private.operator_authorize_email(text,boolean,text,text,text) to access_operator;
grant execute on function app_private.operator_record_invitation_sent(uuid,text,text,text) to access_operator;
grant execute on function app_private.normalize_email(text), app_private.lock_email(text) to supabase_auth_admin;
grant execute on function app_private.purge_expired_access_audit() to postgres;
grant execute on function app_private.monitor_access_audit_retention() to postgres;
