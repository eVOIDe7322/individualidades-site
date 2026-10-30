SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION app_private.custom_access_token (
  event jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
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
$function$;
