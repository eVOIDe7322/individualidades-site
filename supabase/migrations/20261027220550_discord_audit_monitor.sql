SET local check_function_bodies = off;

CREATE EXTENSION "pg_net" SCHEMA "extensions";

CREATE TABLE "app_private"."access_audit_alert_state" (
  "singleton"          boolean                  NOT NULL DEFAULT true,
  "installed_at"       timestamp with time zone NOT NULL DEFAULT now(),
  "alert_key"          text,
  "request_id"         bigint,
  "request_started_at" timestamp with time zone,
  "attempts"           smallint                 NOT NULL DEFAULT 0,
  "last_http_status"   integer,
  "delivered_at"       timestamp with time zone,
  "updated_at"         timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "access_audit_alert_state_attempts_check" CHECK (((attempts >= 0) AND (attempts <= 3))),
  CONSTRAINT "access_audit_alert_state_pkey" PRIMARY KEY (singleton),
  CONSTRAINT "access_audit_alert_state_singleton_check" CHECK (singleton)
);

ALTER TABLE "app_private"."access_audit_alert_state"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "app_private"."access_audit_alert_state"
  FORCE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION app_private.monitor_access_audit_retention()
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
  if latest_run_id is not null and latest_status <> 'succeeded' then
    current_alert_key := 'purge-failed:' || latest_run_id::text;
  elsif coalesce(latest_started_at,state.installed_at) < now() - interval '26 hours' then
    current_alert_key := 'purge-missing:' || to_char(date_trunc('day', now() at time zone 'UTC'), 'YYYY-MM-DD');
  end if;

  if current_alert_key is null then
    if state.alert_key is null or state.delivered_at is null then return; end if;
    update app_private.access_audit_alert_state set alert_key=null, request_id=null, request_started_at=null,
      attempts=0, last_http_status=null, delivered_at=null, updated_at=now() where singleton;
    return;
  end if;

  if state.alert_key is distinct from current_alert_key then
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
        case when latest_status is distinct from 'succeeded' then 'purge_failed' else 'purge_missing' end,
        coalesce(latest_run_id::text, 'indisponível')),
      'allowed_mentions', jsonb_build_object('parse', jsonb_build_array())
    ),
    timeout_milliseconds := 10000
  );
  update app_private.access_audit_alert_state set request_id=queued_request_id,
    request_started_at=now(), attempts=attempts+1, updated_at=now() where singleton;
end;
$function$;

COMMENT ON EXTENSION "pg_net" IS 'Async HTTP';

REVOKE ALL ON FUNCTION "app_private"."monitor_access_audit_retention"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "app_private"."monitor_access_audit_retention"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "app_private"."monitor_access_audit_retention"() TO "postgres";

SELECT cron.schedule_in_database('monitor-access-audit-retention', '*/5 * * * *', 'select app_private.monitor_access_audit_retention();', 'postgres', NULL, true);
