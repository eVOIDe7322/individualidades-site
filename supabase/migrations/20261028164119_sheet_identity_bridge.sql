SET local check_function_bodies = off;

DROP POLICY "account_access_sheet_read" ON "app_private"."account_access";

DROP POLICY "authorized_emails_sheet_read" ON "app_private"."authorized_emails";

DROP POLICY "characters_api_insert" ON "individualidades_private"."initial_characters";

DROP POLICY "commands_api_insert" ON "sheet_private"."creation_commands";

DROP POLICY "commands_api_read" ON "sheet_private"."creation_commands";

DROP POLICY "members_api_insert" ON "sheet_private"."sheet_members";

DROP POLICY "sheets_api_insert" ON "sheet_private"."sheets";

CREATE OR REPLACE FUNCTION sheet_composition.available_templates()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(item order by system_name,template_name,published_at desc,id) from (
    select v.id,v.published_at,r.name system_name,t.name template_name,
      jsonb_build_object('templateVersionId',v.id,'templateId',t.id,'systemId',r.id,'systemName',r.name,
        'templateName',t.name,'versionLabel',v.version_label,'publishedAt',v.published_at) item
    from sheet_private.template_grants g join sheet_private.templates t on t.id=g.template_id
    join sheet_private.template_versions v on v.template_id=t.id join sheet_private.rpg_systems r on r.id=t.system_id
    where g.user_id=sheet_private.actor_id() and v.published_at is not null and v.retired_at is null
      and sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash)
  ) q),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.create_sheet (
  command_id          uuid,
  template_version_id uuid,
  name                text
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare
  actor uuid:=sheet_private.actor_id(); normalized text:=sheet_private.normalize_sheet_name(name);
  actor_email text; template uuid; v sheet_private.template_versions%rowtype;
  prior sheet_private.creation_commands%rowtype; new_sheet uuid:=gen_random_uuid();
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if command_id is null or template_version_id is null or normalized is null or normalized='' or sheet_private.name_length_utf16(normalized)>160 then
    raise exception 'Invalid request.' using errcode='22023';
  end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform pg_advisory_xact_lock(hashtextextended(actor::text||':'||command_id::text,715));
  select c.* into prior from sheet_private.creation_commands c where c.actor_id=actor and c.command_id=create_sheet.command_id;
  if found then
    if prior.template_version_id is distinct from template_version_id or prior.normalized_name is distinct from normalized then
      raise exception 'Command conflict.' using errcode='23505';
    end if;
    if not sheet_private.can_read_sheet(prior.sheet_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    return sheet_composition.sheet_result(prior.sheet_id);
  end if;
  select t.template_id into template from sheet_private.template_versions t where t.id=template_version_id;
  if template is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(template);
  select t.* into v from sheet_private.template_versions t
  where t.id=template_version_id and t.published_at is not null and t.retired_at is null
    and exists(select 1 from sheet_private.template_grants g where g.template_id=t.template_id and g.user_id=actor);
  if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  insert into sheet_private.sheets(id,system_id,template_id,template_version_id,name,created_by)
  values(new_sheet,v.system_id,v.template_id,v.id,normalized,actor);
  insert into sheet_private.sheet_members(sheet_id,user_id,role) values(new_sheet,actor,'OWNER');
  -- Static composition dispatch. No supplied RPG data or arbitrary executable definition.
  if v.system_id='individualidades' then
    insert into individualidades_private.initial_characters(sheet_id,character_name) values(new_sheet,normalized);
  else raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.creation_commands(actor_id,command_id,template_version_id,normalized_name,sheet_id)
  values(actor,command_id,v.id,normalized,new_sheet);
  return sheet_composition.sheet_result(new_sheet);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.my_sheets()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(sheet_composition.read_sheet(s.id) order by s.created_at desc,s.id)
    from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
    where m.user_id=sheet_private.actor_id() and s.status='ACTIVE'),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.read_sheet (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare result jsonb; begin
  if not sheet_private.can_read_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select sheet_composition.sheet_result(s.id)||jsonb_build_object('systemName',r.name,'templateName',t.name,
    'versionLabel',v.version_label,'createdAt',s.created_at,'memberRole',m.role) into result
  from sheet_private.sheets s join sheet_private.sheet_members m on m.sheet_id=s.id and m.user_id=sheet_private.actor_id()
  join sheet_private.template_versions v on v.id=s.template_version_id join sheet_private.templates t on t.id=s.template_id
  join sheet_private.rpg_systems r on r.id=s.system_id where s.id=target;
  return result;
end $function$;

CREATE OR REPLACE FUNCTION sheet_private.actor_id()
  RETURNS uuid
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ select auth.uid(); $function$;

CREATE OR REPLACE FUNCTION sheet_private.can_read_sheet (
  target uuid
)
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ select public.current_user_access() and exists(
  select 1 from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
  where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and s.status='ACTIVE'
); $function$;

CREATE POLICY "account_access_sheet_read" ON "app_private"."account_access"
  FOR SELECT
  TO "sheet_api"
  USING ((user_id = ( SELECT sheet_private.actor_id() AS actor_id)));

CREATE POLICY "authorized_emails_sheet_read" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "sheet_api"
  USING ((normalized_email IN ( SELECT a.normalized_email
   FROM app_private.account_access a
  WHERE (a.user_id = ( SELECT sheet_private.actor_id() AS actor_id)))));

CREATE POLICY "characters_api_insert" ON "individualidades_private"."initial_characters"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = initial_characters.sheet_id) AND (s.created_by = ( SELECT sheet_private.actor_id() AS actor_id)) AND (s.system_id = 'individualidades'::text)))));

CREATE POLICY "commands_api_insert" ON "sheet_private"."creation_commands"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((actor_id = ( SELECT sheet_private.actor_id() AS actor_id)) AND (EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = creation_commands.sheet_id) AND (s.created_by = ( SELECT sheet_private.actor_id() AS actor_id)))))));

CREATE POLICY "commands_api_read" ON "sheet_private"."creation_commands"
  FOR SELECT
  TO "sheet_api"
  USING ((actor_id = ( SELECT sheet_private.actor_id() AS actor_id)));

CREATE POLICY "members_api_insert" ON "sheet_private"."sheet_members"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((user_id = ( SELECT sheet_private.actor_id() AS actor_id)) AND (role = 'OWNER'::text) AND (EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = sheet_members.sheet_id) AND (s.created_by = ( SELECT sheet_private.actor_id() AS actor_id)))))));

CREATE POLICY "sheets_api_insert" ON "sheet_private"."sheets"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((created_by = ( SELECT sheet_private.actor_id() AS actor_id)) AND public.current_user_access()));

REVOKE ALL ON FUNCTION "sheet_private"."actor_id"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."actor_id"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."actor_id"() TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."actor_id"() TO "sheet_api";
