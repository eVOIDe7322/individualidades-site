begin;
create extension if not exists pgtap with schema extensions;
create table public.rq003_access_probe(owner_id uuid not null, marker integer not null);
alter table public.rq003_access_probe enable row level security;
alter table public.rq003_access_probe force row level security;
create policy rq003_probe_select on public.rq003_access_probe for select to authenticated using (public.current_user_access() and owner_id=(select auth.uid()));
create policy rq003_probe_insert on public.rq003_access_probe for insert to authenticated with check (public.current_user_access() and owner_id=(select auth.uid()));
create policy rq003_probe_update on public.rq003_access_probe for update to authenticated using (public.current_user_access() and owner_id=(select auth.uid())) with check (public.current_user_access() and owner_id=(select auth.uid()));
create policy rq003_probe_delete on public.rq003_access_probe for delete to authenticated using (public.current_user_access() and owner_id=(select auth.uid()));
select plan(47);
select ok(not has_table_privilege('anon', 'public.rq003_access_probe', 'SELECT') and not has_table_privilege('authenticated', 'public.rq003_access_probe', 'SELECT'), 'new public tables receive no client grants by default');
grant select, insert, update, delete on public.rq003_access_probe to anon, authenticated;

select ok(not has_schema_privilege('anon', 'app_private', 'USAGE'), 'anon cannot resolve private schema objects');
select ok(not has_schema_privilege('authenticated', 'app_private', 'USAGE'), 'authenticated cannot resolve private schema objects');
select ok(not has_schema_privilege('service_role', 'app_private', 'USAGE'), 'service role has no private schema access');
select ok(not has_table_privilege('anon', 'app_private.authorized_emails', 'SELECT'), 'anon cannot read the allowlist');
select ok(not has_table_privilege('authenticated', 'app_private.account_access', 'UPDATE'), 'authenticated cannot mutate account access directly');
select ok(has_table_privilege('supabase_auth_admin', 'app_private.authorized_emails', 'SELECT'), 'Auth admin can read the allowlist for hooks');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid='app_private.authorized_emails'::regclass), 'allowlist uses forced RLS');
select ok(not has_function_privilege('anon', 'public.current_user_access()', 'EXECUTE'), 'anon cannot call access RPC');
select ok(not has_function_privilege('service_role', 'public.admin_set_email_authorization(text,boolean,text)', 'EXECUTE'), 'service role cannot call browser admin RPCs');
select ok(not has_function_privilege('anon', 'app_private.operator_record_invitation_sent(uuid,text,text,text)', 'EXECUTE'), 'anon cannot record operator invitations');
select ok(not has_function_privilege('authenticated', 'app_private.operator_record_invitation_sent(uuid,text,text,text)', 'EXECUTE'), 'authenticated cannot record operator invitations');
select ok(has_function_privilege('authenticated', 'public.current_user_access()', 'EXECUTE'), 'authenticated can call current access RPC');
select ok(has_schema_privilege('access_operator', 'app_private', 'USAGE'), 'operator group can use private operational APIs');
select ok(has_table_privilege('access_operator', 'app_private.access_audit_events', 'SELECT') and not has_table_privilege('access_operator', 'app_private.access_audit_events', 'INSERT'), 'operator group can read audit but cannot write events directly');
select ok(not has_table_privilege('anon', 'app_private.access_audit_events', 'SELECT') and not has_table_privilege('authenticated', 'app_private.access_audit_events', 'SELECT'), 'app users cannot read the administrative audit trail');
select ok(has_function_privilege('access_operator', 'app_private.operator_authorize_email(text,boolean,text,text,text)', 'EXECUTE') and has_function_privilege('access_operator', 'app_private.operator_set_system_admin(uuid,boolean,text,text,text)', 'EXECUTE') and has_function_privilege('access_operator', 'app_private.operator_record_invitation_sent(uuid,text,text,text)', 'EXECUTE'), 'operator group can execute only the explicit operator procedures');
select ok(exists(select 1 from pg_extension where extname='pg_net'), 'pg_net is available for asynchronous webhook delivery');
select ok(not has_function_privilege('anon', 'app_private.monitor_access_audit_retention()', 'EXECUTE') and not has_function_privilege('authenticated', 'app_private.monitor_access_audit_retention()', 'EXECUTE'), 'client roles cannot invoke the retention monitor');
select ok(not has_table_privilege('access_operator', 'app_private.access_audit_alert_state', 'SELECT') and not has_table_privilege('authenticated', 'app_private.access_audit_alert_state', 'SELECT'), 'monitor delivery state is not readable by application roles or operators');
select ok(exists(select 1 from cron.job where jobname='purge-expired-access-audit') and exists(select 1 from cron.job where jobname='monitor-access-audit-retention'), 'purge and monitor cron jobs are scheduled');

select is(
  app_private.before_user_created(jsonb_build_object('user', jsonb_build_object('email', 'not-allowed@example.test', 'app_metadata', jsonb_build_object('provider', 'email')))) #>> '{error,http_code}',
  '403',
  'before-user-created rejects a non-allowlisted email'
);

select app_private.operator_authorize_email(
  'rq003-auth-test@example.test', true, 'pgTAP fixture', 'individualidades-site',
  'AUTHORIZE rq003-auth-test@example.test'
);
select is(
  app_private.before_user_created(jsonb_build_object('user', jsonb_build_object('email', 'RQ003-Auth-Test@example.test', 'app_metadata', jsonb_build_object('provider', 'email')))) ->> 'error',
  null,
  'before-user-created accepts a case-normalized allowlisted email'
);

insert into auth.users (id, aud, role, email, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values (
  'a3351e1c-5b78-41b5-9d9a-56356ca2f39a', 'authenticated', 'authenticated', 'rq003-auth-test@example.test', now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now()
);
select ok(exists(select 1 from app_private.account_access where user_id='a3351e1c-5b78-41b5-9d9a-56356ca2f39a' and account_state='ACTIVE'), 'Auth user trigger provisions current access state');
select is(
  app_private.custom_access_token(jsonb_build_object('user_id','a3351e1c-5b78-41b5-9d9a-56356ca2f39a','claims',jsonb_build_object('email','rq003-auth-test@example.test'))) -> 'claims' ->> 'email',
  'rq003-auth-test@example.test',
  'token hook permits an active allowlisted account'
);
select throws_ok(
  $q$select app_private.operator_authorize_email('rq003-wrong-project@example.test', true, 'test', 'wrong-project', 'AUTHORIZE rq003-wrong-project@example.test')$q$,
  '42501', null, 'operator procedure rejects the wrong project guard'
);

select app_private.operator_set_system_admin(
  'a3351e1c-5b78-41b5-9d9a-56356ca2f39a', true, 'pgTAP fixture', 'individualidades-site',
  'GRANT SYSTEM ADMIN TO a3351e1c-5b78-41b5-9d9a-56356ca2f39a'
);
select throws_ok(
  $q$select app_private.operator_set_system_admin('a3351e1c-5b78-41b5-9d9a-56356ca2f39a', true, 'duplicate', 'individualidades-site', 'GRANT SYSTEM ADMIN TO a3351e1c-5b78-41b5-9d9a-56356ca2f39a')$q$,
  '22023', null, 'operator procedure rejects a repeated admin grant'
);
select set_config('request.jwt.claim.sub', 'a3351e1c-5b78-41b5-9d9a-56356ca2f39a', true);
set local role authenticated;
select ok(public.current_user_access(), 'authorized active session passes current access check');
select ok(public.current_user_is_system_admin(), 'persisted admin role is recognized');
insert into public.rq003_access_probe values ('a3351e1c-5b78-41b5-9d9a-56356ca2f39a', 1);
select is((select count(*)::integer from public.rq003_access_probe), 1, 'active JWT can SELECT and INSERT an owned protected row');
update public.rq003_access_probe set marker=2 where owner_id=(select auth.uid());
select is((select marker from public.rq003_access_probe limit 1), 2, 'active JWT can UPDATE an owned protected row');
reset role;

select set_config('request.jwt.claim.sub', '', true);
select app_private.operator_authorize_email(
  'rq003-auth-test@example.test', false, 'pgTAP revoke', 'individualidades-site',
  'REVOKE rq003-auth-test@example.test'
);
select throws_ok(
  $q$select app_private.custom_access_token(jsonb_build_object('user_id','a3351e1c-5b78-41b5-9d9a-56356ca2f39a','claims',jsonb_build_object('email','rq003-auth-test@example.test')))$q$,
  '42501', null, 'token hook rejects an existing user after allowlist revocation'
);
set local role authenticated;
select ok(not public.current_user_access(), 'same unexpired JWT loses access after allowlist revocation');
select ok(not public.current_user_is_system_admin(), 'admin role is ineffective after allowlist revocation');
select is((select count(*)::integer from public.rq003_access_probe), 0, 'revoked JWT cannot SELECT a previously visible row');
select throws_ok($q$insert into public.rq003_access_probe values ('a3351e1c-5b78-41b5-9d9a-56356ca2f39a', 3)$q$, '42501', null, 'revoked JWT cannot INSERT');
with changed as (update public.rq003_access_probe set marker=4 returning 1)
select is((select count(*)::integer from changed), 0, 'revoked JWT cannot UPDATE an old row');
with removed as (delete from public.rq003_access_probe returning 1)
select is((select count(*)::integer from removed), 0, 'revoked JWT cannot DELETE an old row');
reset role;

select app_private.operator_authorize_email(
  'rq003-auth-test@example.test', true, 'pgTAP reauthorize', 'individualidades-site',
  'AUTHORIZE rq003-auth-test@example.test'
);
select set_config('request.jwt.claim.sub', 'a3351e1c-5b78-41b5-9d9a-56356ca2f39a', true);
set local role authenticated;
select public.admin_set_account_state('a3351e1c-5b78-41b5-9d9a-56356ca2f39a', 'DISABLED', 'pgTAP disable');
select ok(not public.current_user_access(), 'DISABLED account loses access while its JWT remains valid');
reset role;
select throws_ok(
  $q$select app_private.custom_access_token(jsonb_build_object('user_id','a3351e1c-5b78-41b5-9d9a-56356ca2f39a','claims',jsonb_build_object('email','rq003-auth-test@example.test')))$q$,
  '42501', null, 'token hook rejects a DISABLED account on refresh'
);

select is((select count(*)::integer from app_private.access_audit_events where operation in ('allowlist_added','allowlist_revoked') and target_ref in (
  select id from app_private.authorized_emails where normalized_email='rq003-auth-test@example.test'
)), 3, 'allowlist add, revocation, and reauthorization are atomically audited');
select is((select count(*)::integer from app_private.access_audit_events where operation='system_admin_granted' and target_ref='a3351e1c-5b78-41b5-9d9a-56356ca2f39a'), 1, 'system admin grant is atomically audited');
select is((select count(*)::integer from app_private.access_audit_events where actor_kind='AUTH_OPERATOR' and actor_ref='postgres'), 4, 'operator audit records the authenticated database session principal');
select is((select count(*)::integer from app_private.access_audit_events where operation='account_disabled' and target_ref='a3351e1c-5b78-41b5-9d9a-56356ca2f39a'), 1, 'account disable is atomically audited');
select throws_ok(
  $q$select app_private.operator_record_invitation_sent((select id from app_private.authorized_emails where normalized_email='rq003-auth-test@example.test'), 'test', 'wrong-project', 'wrong confirmation')$q$,
  '42501', null, 'operator cannot record an invitation under a different project guard'
);
select app_private.operator_record_invitation_sent(
  (select id from app_private.authorized_emails where normalized_email='rq003-auth-test@example.test'),
  'pgTAP invite', 'individualidades-site',
  'RECORD INVITATION SENT FOR ' || (select id::text from app_private.authorized_emails where normalized_email='rq003-auth-test@example.test')
);
select is((select count(*)::integer from app_private.access_audit_events where operation='invitation_sent' and actor_ref='postgres' and reason='pgTAP invite'), 1, 'external operator can record a completed invitation with its authenticated session actor');
-- Keep the missing-destination assertion deterministic even when LOCAL Vault has a webhook.
-- This test file runs in a transaction and rolls back, preserving the configured local secret.
delete from vault.secrets where name='discord_access_audit_webhook';
insert into app_private.access_audit_alert_state(singleton) values(true) on conflict(singleton) do nothing;
update app_private.access_audit_alert_state set alert_key='purge-failed:test-fixture', request_id=null,
  request_started_at=null, attempts=0, delivered_at=null where singleton;
select throws_ok(
  $q$select app_private.monitor_access_audit_retention()$q$,
  'P0001', 'Access audit alert destination is not configured.', 'monitor fails visibly instead of silently discarding an alert when Discord is not configured'
);
update app_private.access_audit_alert_state set alert_key=null, request_id=null, request_started_at=null,
  attempts=0, last_http_status=null, delivered_at=null where singleton;

select * from finish();
rollback;
