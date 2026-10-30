SET local check_function_bodies = off;

CREATE SCHEMA "individualidades_private";

CREATE SCHEMA "sheet_composition";

CREATE SCHEMA "sheet_private";

-- Reviewed pg-delta ownership prerequisite: temporary CREATE is required by
-- ALTER FUNCTION OWNER even for the migration applier's NOLOGIN member role.
GRANT CREATE ON SCHEMA individualidades_private, sheet_composition, sheet_private TO sheet_api;

CREATE TABLE "individualidades_private"."initial_characters" (
  "sheet_id"                 uuid     NOT NULL,
  "system_id"                text     NOT NULL DEFAULT 'individualidades'::text,
  "format_version"           integer  NOT NULL DEFAULT 1,
  "character_name"           text     NOT NULL,
  "experience"               bigint   NOT NULL DEFAULT 0,
  "strength"                 smallint NOT NULL DEFAULT 1,
  "speed"                    smallint NOT NULL DEFAULT 1,
  "intelligence"             smallint NOT NULL DEFAULT 1,
  "charisma"                 smallint NOT NULL DEFAULT 1,
  "constitution"             smallint NOT NULL DEFAULT 1,
  "technique"                smallint NOT NULL DEFAULT 1,
  "power"                    smallint NOT NULL DEFAULT 1,
  "training_points_received" integer  NOT NULL DEFAULT 25,
  CONSTRAINT "initial_characters_charisma_check" CHECK ((charisma = 1)),
  CONSTRAINT "initial_characters_constitution_check" CHECK ((constitution = 1)),
  CONSTRAINT "initial_characters_experience_check" CHECK ((experience = 0)),
  CONSTRAINT "initial_characters_format_version_check" CHECK ((format_version = 1)),
  CONSTRAINT "initial_characters_intelligence_check" CHECK ((intelligence = 1)),
  CONSTRAINT "initial_characters_pkey" PRIMARY KEY (sheet_id),
  CONSTRAINT "initial_characters_power_check" CHECK ((power = 1)),
  CONSTRAINT "initial_characters_speed_check" CHECK ((speed = 1)),
  CONSTRAINT "initial_characters_strength_check" CHECK ((strength = 1)),
  CONSTRAINT "initial_characters_system_id_check" CHECK ((system_id = 'individualidades'::text)),
  CONSTRAINT "initial_characters_technique_check" CHECK ((technique = 1)),
  CONSTRAINT "initial_characters_training_points_received_check" CHECK ((training_points_received = 25))
);

ALTER TABLE "individualidades_private"."initial_characters"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."initial_characters"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."creation_commands" (
  "actor_id"            uuid                     NOT NULL,
  "command_id"          uuid                     NOT NULL,
  "template_version_id" uuid                     NOT NULL,
  "normalized_name"     text                     NOT NULL,
  "sheet_id"            uuid                     NOT NULL,
  "created_at"          timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "creation_commands_pkey" PRIMARY KEY (actor_id, command_id),
  CONSTRAINT "creation_commands_sheet_id_key" UNIQUE (sheet_id)
);

ALTER TABLE "sheet_private"."creation_commands"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."creation_commands"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."rpg_systems" (
  "id"   text NOT NULL,
  "name" text NOT NULL,
  CONSTRAINT "rpg_systems_id_check" CHECK ((id <> ''::text)),
  CONSTRAINT "rpg_systems_name_check" CHECK ((name <> ''::text)),
  CONSTRAINT "rpg_systems_pkey" PRIMARY KEY (id)
);

ALTER TABLE "sheet_private"."rpg_systems"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."rpg_systems"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."sheet_members" (
  "sheet_id" uuid NOT NULL,
  "user_id"  uuid NOT NULL,
  "role"     text NOT NULL,
  CONSTRAINT "sheet_members_pkey" PRIMARY KEY (sheet_id, user_id),
  CONSTRAINT "sheet_members_role_check" CHECK ((role = ANY (ARRAY['OWNER'::text, 'EDITOR'::text, 'VIEWER'::text])))
);

ALTER TABLE "sheet_private"."sheet_members"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."sheet_members"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."sheets" (
  "id"                  uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "system_id"           text                     NOT NULL,
  "template_id"         uuid                     NOT NULL,
  "template_version_id" uuid                     NOT NULL,
  "name"                text                     NOT NULL,
  "created_by"          uuid                     NOT NULL,
  "created_at"          timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"          timestamp with time zone NOT NULL DEFAULT now(),
  "status"              text                     NOT NULL DEFAULT 'ACTIVE'::text,
  CONSTRAINT "sheets_id_system_id_key" UNIQUE (id, system_id),
  CONSTRAINT "sheets_pkey" PRIMARY KEY (id),
  CONSTRAINT "sheets_status_check" CHECK ((status = 'ACTIVE'::text))
);

ALTER TABLE "sheet_private"."sheets"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."sheets"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_grants" (
  "template_id" uuid NOT NULL,
  "user_id"     uuid NOT NULL,
  CONSTRAINT "template_grants_pkey" PRIMARY KEY (template_id, user_id)
);

ALTER TABLE "sheet_private"."template_grants"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_grants"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_versions" (
  "id"             uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "template_id"    uuid                     NOT NULL,
  "system_id"      text                     NOT NULL,
  "author_user_id" uuid                     NOT NULL,
  "version_label"  text                     NOT NULL,
  "definition_key" text                     NOT NULL,
  "format_version" integer                  NOT NULL,
  "source_hash"    text                     NOT NULL,
  "published_at"   timestamp with time zone,
  "retired_at"     timestamp with time zone,
  CONSTRAINT "template_versions_check" CHECK (((retired_at IS NULL) OR ((published_at IS NOT NULL) AND (retired_at >= published_at)))),
  CONSTRAINT "template_versions_format_version_check" CHECK ((format_version > 0)),
  CONSTRAINT "template_versions_id_template_id_system_id_key" UNIQUE (id, template_id, system_id),
  CONSTRAINT "template_versions_pkey" PRIMARY KEY (id),
  CONSTRAINT "template_versions_source_hash_check" CHECK ((source_hash ~ '^[a-f0-9]{64}$'::text)),
  CONSTRAINT "template_versions_template_id_version_label_key" UNIQUE (template_id, version_label),
  CONSTRAINT "template_versions_version_label_check" CHECK ((version_label <> ''::text))
);

ALTER TABLE "sheet_private"."template_versions"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_versions"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."templates" (
  "id"             uuid NOT NULL DEFAULT gen_random_uuid(),
  "system_id"      text NOT NULL,
  "author_user_id" uuid NOT NULL,
  "name"           text NOT NULL,
  CONSTRAINT "templates_id_author_user_id_key" UNIQUE (id, author_user_id),
  CONSTRAINT "templates_id_system_id_key" UNIQUE (id, system_id),
  CONSTRAINT "templates_name_check" CHECK ((length(btrim(name)) > 0)),
  CONSTRAINT "templates_pkey" PRIMARY KEY (id)
);

ALTER TABLE "sheet_private"."templates"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."templates"
  FORCE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION individualidades_private.read_initial_character (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare c individualidades_private.initial_characters%rowtype; begin
  if not sheet_private.can_read_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select * into c from individualidades_private.initial_characters where sheet_id=target;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return jsonb_build_object(
    'schemaVersion',c.format_version,'sheetType','character',
    'rulesetSourceHash','1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',
    'characterName',c.character_name,'campaign',null,'experience',c.experience,
    'attributes',jsonb_build_object('strength',c.strength,'speed',c.speed,'intelligence',c.intelligence,'charisma',c.charisma,'constitution',c.constitution,'technique',c.technique,'power',c.power),
    'trainingPointsReceived',c.training_points_received,
    'resources',jsonb_build_object('health',jsonb_build_object('current',null,'temporary',0),'stamina',jsonb_build_object('current',null,'temporary',0),'individuality',jsonb_build_object('current',null,'maximum',null,'reserved',0,'temporary',0)),
    'combatBonuses',jsonb_build_object('passiveDefense',0,'movement',0,'dodge',0,'block',0,'maxHealth',0,'maxStamina',0),
    'choices',jsonb_build_object('variantId',null,'personalityId',null,'specializationId',null,'focusId',null),
    'base',jsonb_build_object('concept',null,'limits',null,'source',null,'recovery',null,'conversion',null,'attackAttribute',null,'dcAttribute',null,'attackBonus',0,'dcBonus',0,'qualities','[]'::jsonb,'defects','[]'::jsonb),
    'skills','[]'::jsonb,'talents','[]'::jsonb,'chosenAbilities','[]'::jsonb,'basicAbilityChoices','[]'::jsonb,'techniques','[]'::jsonb,'conditions','[]'::jsonb,'damageDefenses','[]'::jsonb,'trainingEntries','[]'::jsonb,'equipment','[]'::jsonb,
    'personalityRelationship',null,'notes',null,'money',null,'popularity',null,'successPoints',null
  );
end $function$;

ALTER FUNCTION "individualidades_private"."read_initial_character"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION public.create_sheet_from_template (
  command_id          uuid,
  template_version_id uuid,
  name                text
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.create_sheet(command_id,template_version_id,name); $function$;

REVOKE ALL ON FUNCTION "public"."create_sheet_from_template"(uuid, uuid, text) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_available_templates()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.available_templates(); $function$;

REVOKE ALL ON FUNCTION "public"."list_available_templates"() FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.list_my_sheets()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.my_sheets(); $function$;

REVOKE ALL ON FUNCTION "public"."list_my_sheets"() FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_individualidades_initial_sheet (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select individualidades_private.read_initial_character(sheet_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_individualidades_initial_sheet"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_sheet (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.read_sheet(sheet_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_sheet"(uuid) FROM PUBLIC, "anon", "service_role";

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
    where g.user_id=auth.uid() and v.published_at is not null and v.retired_at is null
      and sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash)
  ) q),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."available_templates"() OWNER TO "sheet_api";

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
  actor uuid:=auth.uid(); normalized text:=sheet_private.normalize_sheet_name(name);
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

ALTER FUNCTION "sheet_composition"."create_sheet"(uuid, uuid, text) OWNER TO "sheet_api";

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
    where m.user_id=auth.uid() and s.status='ACTIVE'),'[]'::jsonb);
end $function$;

ALTER FUNCTION "sheet_composition"."my_sheets"() OWNER TO "sheet_api";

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
  from sheet_private.sheets s join sheet_private.sheet_members m on m.sheet_id=s.id and m.user_id=auth.uid()
  join sheet_private.template_versions v on v.id=s.template_version_id join sheet_private.templates t on t.id=s.template_id
  join sheet_private.rpg_systems r on r.id=s.system_id where s.id=target;
  return result;
end $function$;

ALTER FUNCTION "sheet_composition"."read_sheet"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.sheet_result (
  target uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select jsonb_build_object('sheetId',s.id,'systemId',s.system_id,'templateId',s.template_id,'templateVersionId',s.template_version_id,'name',s.name)
  from sheet_private.sheets s where s.id=target; $function$;

CREATE OR REPLACE FUNCTION sheet_composition.supports_definition (
  system     text,
  format     integer,
  definition text,
  source     text
)
  RETURNS boolean
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ select coalesce(system='individualidades' and format=1 and definition='blank-character-v1'
  and source='1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',false); $function$;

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
  where m.sheet_id=target and m.user_id=(select auth.uid()) and s.status='ACTIVE'
); $function$;

ALTER FUNCTION "sheet_private"."can_read_sheet"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_private.lock_template (
  template uuid
)
  RETURNS void
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select pg_advisory_xact_lock(hashtextextended(template::text,714)); $function$;

CREATE OR REPLACE FUNCTION sheet_private.name_length_utf16 (
  value text
)
  RETURNS integer
  LANGUAGE sql
  IMMUTABLE
  STRICT
  SET search_path TO ''
  AS $function$ select (length(value)+(select count(*) from regexp_split_to_table(value,'') c where ascii(c)>65535))::integer; $function$;

CREATE OR REPLACE FUNCTION sheet_private.normalize_sheet_name (
  value text
)
  RETURNS text
  LANGUAGE sql
  IMMUTABLE
  STRICT
  SET search_path TO ''
  AS $function$ select btrim(value,chr(9)||chr(10)||chr(11)||chr(12)||chr(13)||chr(32)||chr(160)||chr(5760)
  ||(select string_agg(chr(n),'') from generate_series(8192,8202) n)
  ||chr(8232)||chr(8233)||chr(8239)||chr(8287)||chr(12288)||chr(65279)); $function$;

CREATE OR REPLACE FUNCTION sheet_private.protect_template_version()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$ begin
  perform sheet_private.lock_template(old.template_id);
  if old.published_at is not null and (
    (to_jsonb(new)-'retired_at') is distinct from (to_jsonb(old)-'retired_at')
    or (old.retired_at is not null and new.retired_at is distinct from old.retired_at)
  ) then raise exception 'Published versions are immutable.' using errcode='23514'; end if;
  return new;
end $function$;

CREATE OR REPLACE FUNCTION sheet_private.serialize_template_grant()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$ begin
  if tg_op='UPDATE' and (new.template_id,new.user_id) is distinct from (old.template_id,old.user_id) then
    raise exception 'Replace a grant explicitly.' using errcode='23514';
  end if;
  if tg_op='DELETE' then perform sheet_private.lock_template(old.template_id); return old; end if;
  perform sheet_private.lock_template(new.template_id); return new;
end $function$;

ALTER TABLE "sheet_private"."creation_commands"
  ADD CONSTRAINT "creation_commands_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."sheet_members"
  ADD CONSTRAINT "sheet_members_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."sheets"
  ADD CONSTRAINT "sheets_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id);

ALTER TABLE "individualidades_private"."initial_characters"
  ADD CONSTRAINT "initial_characters_sheet_id_system_id_fkey" FOREIGN KEY (sheet_id, system_id) REFERENCES sheet_private.sheets(id, system_id);

ALTER TABLE "sheet_private"."creation_commands"
  ADD CONSTRAINT "creation_commands_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "sheet_private"."sheet_members"
  ADD CONSTRAINT "sheet_members_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "sheet_private"."template_grants"
  ADD CONSTRAINT "template_grants_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."sheets"
  ADD CONSTRAINT "sheets_template_version_id_template_id_system_id_fkey" FOREIGN KEY (template_version_id, template_id, system_id)
    REFERENCES sheet_private.template_versions(id, template_id, system_id);

ALTER TABLE "sheet_private"."creation_commands"
  ADD CONSTRAINT "creation_commands_template_version_id_fkey" FOREIGN KEY (template_version_id) REFERENCES sheet_private.template_versions(id);

ALTER TABLE "sheet_private"."templates"
  ADD CONSTRAINT "templates_author_user_id_fkey" FOREIGN KEY (author_user_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_template_id_author_user_id_fkey" FOREIGN KEY (template_id, author_user_id) REFERENCES sheet_private.templates(id, author_user_id);

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_template_id_system_id_fkey" FOREIGN KEY (template_id, system_id) REFERENCES sheet_private.templates(id, system_id);

ALTER TABLE "sheet_private"."template_grants"
  ADD CONSTRAINT "template_grants_template_id_fkey" FOREIGN KEY (template_id) REFERENCES sheet_private.templates(id);

ALTER TABLE "sheet_private"."templates"
  ADD CONSTRAINT "templates_system_id_fkey" FOREIGN KEY (system_id) REFERENCES sheet_private.rpg_systems(id);

CREATE INDEX creation_commands_version_idx ON sheet_private.creation_commands USING btree (template_version_id);

CREATE INDEX sheet_members_user_idx ON sheet_private.sheet_members USING btree (user_id, sheet_id);

CREATE INDEX sheets_creator_idx ON sheet_private.sheets USING btree (created_by);

CREATE INDEX sheets_origin_idx ON sheet_private.sheets USING btree (template_version_id, template_id, system_id);

CREATE INDEX template_grants_user_idx ON sheet_private.template_grants USING btree (user_id, template_id);

CREATE INDEX templates_author_idx ON sheet_private.templates USING btree (author_user_id);

CREATE TRIGGER template_grant_serialization
  BEFORE INSERT OR DELETE OR UPDATE ON sheet_private.template_grants
  FOR EACH ROW
  EXECUTE FUNCTION sheet_private.serialize_template_grant();

CREATE TRIGGER template_version_immutable
  BEFORE UPDATE ON sheet_private.template_versions
  FOR EACH ROW
  EXECUTE FUNCTION sheet_private.protect_template_version();

CREATE POLICY "account_access_sheet_read" ON "app_private"."account_access"
  FOR SELECT
  TO "sheet_api"
  USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "authorized_emails_sheet_read" ON "app_private"."authorized_emails"
  FOR SELECT
  TO "sheet_api"
  USING ((normalized_email IN ( SELECT a.normalized_email
   FROM app_private.account_access a
  WHERE (a.user_id = ( SELECT auth.uid() AS uid)))));

CREATE POLICY "characters_api_insert" ON "individualidades_private"."initial_characters"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = initial_characters.sheet_id) AND (s.created_by = ( SELECT auth.uid() AS uid)) AND (s.system_id = 'individualidades'::text)))));

CREATE POLICY "characters_api_read" ON "individualidades_private"."initial_characters"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "commands_api_insert" ON "sheet_private"."creation_commands"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((actor_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = creation_commands.sheet_id) AND (s.created_by = ( SELECT auth.uid() AS uid)))))));

CREATE POLICY "commands_api_read" ON "sheet_private"."creation_commands"
  FOR SELECT
  TO "sheet_api"
  USING ((actor_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "systems_api_read" ON "sheet_private"."rpg_systems"
  FOR SELECT
  TO "sheet_api"
  USING (true);

CREATE POLICY "members_api_insert" ON "sheet_private"."sheet_members"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (role = 'OWNER'::text) AND (EXISTS ( SELECT 1
   FROM sheet_private.sheets s
  WHERE ((s.id = sheet_members.sheet_id) AND (s.created_by = ( SELECT auth.uid() AS uid)))))));

CREATE POLICY "members_api_read" ON "sheet_private"."sheet_members"
  FOR SELECT
  TO "sheet_api"
  USING (true);

CREATE POLICY "sheets_api_insert" ON "sheet_private"."sheets"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK (((created_by = ( SELECT auth.uid() AS uid)) AND public.current_user_access()));

CREATE POLICY "sheets_api_read" ON "sheet_private"."sheets"
  FOR SELECT
  TO "sheet_api"
  USING (true);

CREATE POLICY "grants_api_read" ON "sheet_private"."template_grants"
  FOR SELECT
  TO "sheet_api"
  USING (true);

CREATE POLICY "versions_api_read" ON "sheet_private"."template_versions"
  FOR SELECT
  TO "sheet_api"
  USING (true);

CREATE POLICY "templates_api_read" ON "sheet_private"."templates"
  FOR SELECT
  TO "sheet_api"
  USING (true);

REVOKE ALL ON FUNCTION "app_private"."lock_email"(text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "app_private"."lock_email"(text) TO "sheet_api";

REVOKE ALL ON FUNCTION "app_private"."normalize_email"(text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "app_private"."normalize_email"(text) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."read_initial_character"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_initial_character"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."read_initial_character"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_initial_character"(uuid) TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."create_sheet_from_template"(uuid, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_sheet_from_template"(uuid, uuid, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_sheet_from_template"(uuid, uuid, text) TO "postgres";

REVOKE ALL ON FUNCTION "public"."current_user_access"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."current_user_access"() TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."list_available_templates"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_available_templates"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_available_templates"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_my_sheets"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_my_sheets"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_my_sheets"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_initial_sheet"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_individualidades_initial_sheet"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_initial_sheet"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_sheet"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_sheet"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_sheet"(uuid) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."available_templates"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."available_templates"() TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."available_templates"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."available_templates"() TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."create_sheet"(uuid, uuid, text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_sheet"(uuid, uuid, text) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."create_sheet"(uuid, uuid, text) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_sheet"(uuid, uuid, text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."my_sheets"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."my_sheets"() TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."my_sheets"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."my_sheets"() TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."read_sheet"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."read_sheet"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."read_sheet"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."read_sheet"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."sheet_result"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_composition"."sheet_result"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_composition"."sheet_result"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_composition"."sheet_result"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."supports_definition"(text, integer, text, text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_composition"."supports_definition"(text, integer, text, text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_composition"."supports_definition"(text, integer, text, text) TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_composition"."supports_definition"(text, integer, text, text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."can_read_sheet"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."can_read_sheet"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_private"."can_read_sheet"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."lock_template"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."lock_template"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."lock_template"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."lock_template"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."name_length_utf16"(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."name_length_utf16"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."name_length_utf16"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."name_length_utf16"(text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."normalize_sheet_name"(text) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."normalize_sheet_name"(text) FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."normalize_sheet_name"(text) TO "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."normalize_sheet_name"(text) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."protect_template_version"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."protect_template_version"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."protect_template_version"() TO "postgres";

REVOKE ALL ON FUNCTION "sheet_private"."serialize_template_grant"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."serialize_template_grant"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "sheet_private"."serialize_template_grant"() TO "postgres";

REVOKE ALL ON SCHEMA "app_private" FROM "sheet_api";

GRANT USAGE ON SCHEMA "app_private" TO "sheet_api";

GRANT USAGE ON SCHEMA "individualidades_private" TO "authenticated", "sheet_api";

REVOKE ALL ON SCHEMA "public" FROM "sheet_api";

GRANT USAGE ON SCHEMA "public" TO "sheet_api";

GRANT USAGE ON SCHEMA "sheet_composition" TO "authenticated", "sheet_api";

GRANT USAGE ON SCHEMA "sheet_private" TO "sheet_api";

REVOKE ALL ON TABLE "app_private"."account_access" FROM "sheet_api";

GRANT SELECT ON TABLE "app_private"."account_access" TO "sheet_api";

REVOKE ALL ON TABLE "app_private"."authorized_emails" FROM "sheet_api";

GRANT SELECT ON TABLE "app_private"."authorized_emails" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "individualidades_private"."initial_characters" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "sheet_private"."creation_commands" TO "sheet_api";

GRANT SELECT ON TABLE "sheet_private"."rpg_systems" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "sheet_private"."sheet_members" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "sheet_private"."sheets" TO "sheet_api";

GRANT SELECT ON TABLE "sheet_private"."template_grants" TO "sheet_api";

GRANT SELECT ON TABLE "sheet_private"."template_versions" TO "sheet_api";

GRANT SELECT ON TABLE "sheet_private"."templates" TO "sheet_api";

ALTER TABLE "individualidades_private"."initial_characters"
  ADD CONSTRAINT "initial_characters_character_name_check"
    CHECK (((character_name = sheet_private.normalize_sheet_name(character_name)) AND (character_name <> ''::text) AND (sheet_private.name_length_utf16(character_name) <= 160)));

ALTER TABLE "sheet_private"."sheets"
  ADD CONSTRAINT "sheets_name_check" CHECK (((name = sheet_private.normalize_sheet_name(name)) AND (name <> ''::text) AND (sheet_private.name_length_utf16(name) <= 160)));

REVOKE CREATE ON SCHEMA individualidades_private, sheet_composition, sheet_private FROM sheet_api;
