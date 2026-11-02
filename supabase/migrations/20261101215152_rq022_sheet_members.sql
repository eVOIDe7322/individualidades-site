SET local check_function_bodies = off;

-- The desired schema grants CREATE only while SECURITY DEFINER functions are
-- transferred to sheet_api. The declarative diff omitted this temporary grant.
GRANT CREATE ON SCHEMA sheet_composition TO sheet_api;
GRANT CREATE ON SCHEMA sheet_private TO sheet_api;

CREATE OR REPLACE FUNCTION public.list_sheet_members (
  target_sheet uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.sheet_members(target_sheet); $function$;

REVOKE ALL ON FUNCTION "public"."list_sheet_members"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.manage_sheet_member (
  target_sheet   uuid,
  operation      text,
  target_email   text,
  target_user_id uuid,
  target_role    text
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.manage_sheet_member(target_sheet,operation,target_email,target_user_id,target_role); $function$;

REVOKE ALL ON FUNCTION "public"."manage_sheet_member"(uuid, text, text, uuid, text) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION sheet_composition.manage_sheet_member (
  target       uuid,
  operation    text,
  target_email text,
  target_user  uuid,
  target_role  text
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; normalized text; resolved_user uuid; current_role text;
begin
  if actor is null or not public.current_user_access() or target is null or operation is null
    or operation not in('UPSERT','REMOVE') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if operation='UPSERT' then
    normalized:=app_private.normalize_email(target_email);
    if normalized is null or normalized='' or length(normalized)>320 or target_user is not null
      or target_role is null or target_role not in('EDITOR','VIEWER') then raise exception 'Invalid request.' using errcode='22023'; end if;
    if actor_email<=normalized then perform app_private.lock_email(actor_email); perform app_private.lock_email(normalized);
    else perform app_private.lock_email(normalized); perform app_private.lock_email(actor_email); end if;
  else
    if target_user is null or target_email is not null or target_role is not null or target_user=actor then
      raise exception 'Invalid request.' using errcode='22023'; end if;
    perform app_private.lock_email(actor_email);
  end if;
  perform pg_advisory_xact_lock(hashtextextended(target::text,716));
  if not public.current_user_access() or not sheet_private.can_manage_sheet_members(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.membership_sheet_id',target::text,true);
  if operation='UPSERT' then
    select a.user_id into resolved_user from app_private.account_access a
      join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
      where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
    if resolved_user is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    select m.role into current_role from sheet_private.sheet_members m where m.sheet_id=target and m.user_id=resolved_user;
    if current_role='OWNER' then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    insert into sheet_private.sheet_members(sheet_id,user_id,role) values(target,resolved_user,target_role)
      on conflict(sheet_id,user_id) do update set role=excluded.role;
  else
    select m.role into current_role from sheet_private.sheet_members m where m.sheet_id=target and m.user_id=target_user;
    if current_role is null or current_role='OWNER' then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    delete from sheet_private.sheet_members where sheet_id=target and user_id=target_user and role in('EDITOR','VIEWER');
  end if;
end $function$;

ALTER FUNCTION "sheet_composition"."manage_sheet_member"(uuid, text, text, uuid, text) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.sheet_members (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare result jsonb; begin
  if target is null or not sheet_private.can_manage_sheet_members(target) then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  perform set_config('app.membership_sheet_id',target::text,true);
  select coalesce(jsonb_agg(jsonb_build_object('userId',m.user_id,'email',a.normalized_email,'role',m.role)
    order by case m.role when 'OWNER' then 0 when 'EDITOR' then 1 else 2 end,a.normalized_email),'[]'::jsonb)
    into result from sheet_private.sheet_members m join app_private.account_access a on a.user_id=m.user_id
    where m.sheet_id=target;
  return result;
end $function$;

ALTER FUNCTION "sheet_composition"."sheet_members"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_private.can_manage_sheet_members (
  target uuid
)
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ select target is not null and public.current_user_access() and exists(
  select 1 from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
  where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and m.role='OWNER' and s.status='ACTIVE'
); $function$;

ALTER FUNCTION "sheet_private"."can_manage_sheet_members"(uuid) OWNER TO "sheet_api";

CREATE POLICY "account_access_sheet_member_lookup" ON "app_private"."account_access"
  FOR SELECT
  TO "sheet_api"
  USING
    (((user_id = ( SELECT sheet_private.actor_id() AS actor_id)) OR sheet_private.can_manage_sheet_members((NULLIF(current_setting('app.membership_sheet_id'::text, true),
    ''::text))::uuid)));

CREATE POLICY "authorized_emails_sheet_member_lookup" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "sheet_api"
  USING ((normalized_email IN ( SELECT a.normalized_email
   FROM app_private.account_access a
  WHERE
    ((a.user_id = ( SELECT sheet_private.actor_id() AS actor_id)) OR sheet_private.can_manage_sheet_members((NULLIF(current_setting('app.membership_sheet_id'::text, true),
    ''::text))::uuid)))));

CREATE POLICY "members_api_managed_delete" ON "sheet_private"."sheet_members"
  FOR DELETE
  TO "sheet_api"
  USING (((ROLE = ANY (ARRAY['EDITOR'::text, 'VIEWER'::text])) AND sheet_private.can_manage_sheet_members(sheet_id)));

CREATE POLICY "members_api_managed_insert" ON "sheet_private"."sheet_members"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((role = ANY (ARRAY['EDITOR'::text, 'VIEWER'::text])) AND sheet_private.can_manage_sheet_members(sheet_id) AND (EXISTS ( SELECT 1
   FROM (app_private.account_access a
     JOIN app_private.authorized_emails e ON (((e.normalized_email = a.normalized_email) AND e.is_active)))
  WHERE ((a.user_id = sheet_members.user_id) AND (a.account_state = 'ACTIVE'::text) AND a.can_access_app)))));

CREATE POLICY "members_api_managed_update" ON "sheet_private"."sheet_members"
  FOR UPDATE
  TO "sheet_api"
  USING (((ROLE = ANY (ARRAY['EDITOR'::text, 'VIEWER'::text])) AND sheet_private.can_manage_sheet_members(sheet_id)))
  WITH CHECK (((role = ANY (ARRAY['EDITOR'::text, 'VIEWER'::text])) AND sheet_private.can_manage_sheet_members(sheet_id)));

GRANT EXECUTE ON FUNCTION "public"."list_sheet_members"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_sheet_members"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_sheet_members"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."manage_sheet_member"(uuid, text, text, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."manage_sheet_member"(uuid, text, text, uuid, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."manage_sheet_member"(uuid, text, text, uuid, text) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."manage_sheet_member"(uuid, text, text, uuid, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."manage_sheet_member"(uuid, text, text, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."manage_sheet_member"(uuid, text, text, uuid, text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."manage_sheet_member"(uuid, text, text, uuid, text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."sheet_members"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."sheet_members"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."sheet_members"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."sheet_members"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."can_manage_sheet_members"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."can_manage_sheet_members"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_private"."can_manage_sheet_members"(uuid) TO "sheet_api";

REVOKE ALL ON TABLE "sheet_private"."sheet_members" FROM "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "sheet_private"."sheet_members" TO "sheet_api";

REVOKE CREATE ON SCHEMA sheet_composition FROM sheet_api;
REVOKE CREATE ON SCHEMA sheet_private FROM sheet_api;
