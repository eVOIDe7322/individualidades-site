SET local check_function_bodies = off;
GRANT CREATE ON SCHEMA sheet_composition TO sheet_api;

CREATE OR REPLACE FUNCTION individualidades_private.template_catalog_data()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$
 select jsonb_build_object('catalog',coalesce(jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition) order by i.definition->>'name') filter(where i.content_type<>'basic_ability'),'[]'::jsonb),
 'basicAbilities',coalesce(jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition)) filter(where i.content_type='basic_ability'),'[]'::jsonb))
 from content_private.items i where i.system_id='individualidades' and i.owner_id is null;
$function$;

CREATE OR REPLACE FUNCTION public.read_individualidades_template_catalog (
  template_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.template_catalog(template_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_individualidades_template_catalog"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_individualidades_template_preview (
  version_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_composition.template_preview(version_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_individualidades_template_preview"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION sheet_composition.template_catalog (
  target_template uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin
 if not sheet_private.can_manage_template(target_template) or not exists(select 1 from sheet_private.templates t where t.id=target_template and t.system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return individualidades_private.template_catalog_data();
end $function$;

ALTER FUNCTION "sheet_composition"."template_catalog"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.template_preview (
  target_version uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare v sheet_private.template_versions%rowtype; payload jsonb; begin
 if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into v from sheet_private.template_versions t where t.id=target_version and t.system_id='individualidades' and t.published_at is not null and t.retired_at is null
 and exists(select 1 from sheet_private.template_grants g where g.template_id=t.template_id and g.user_id=sheet_private.actor_id());
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select d.definition into payload from individualidades_private.template_revision_definitions d where d.revision_id=v.head_revision_id;
 return individualidades_private.template_catalog_data()||jsonb_build_object('definition',coalesce(payload,individualidades_private.empty_template_definition()));
end $function$;

ALTER FUNCTION "sheet_composition"."template_preview"(uuid) OWNER TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."template_catalog_data"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."template_catalog_data"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."template_catalog_data"() TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."template_catalog_data"() TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_template_catalog"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_individualidades_template_catalog"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_template_catalog"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_template_preview"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_individualidades_template_preview"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_template_preview"(uuid) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."template_catalog"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_catalog"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_catalog"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_catalog"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."template_preview"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_preview"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_preview"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_preview"(uuid) TO "sheet_api";

REVOKE CREATE ON SCHEMA sheet_composition FROM sheet_api;
