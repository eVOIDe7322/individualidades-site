SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION public.admin_list_authorized_emails()
  RETURNS TABLE (
    email                text,
    authorization_active boolean,
    has_active_account   boolean,
    has_disabled_account boolean,
    authorized_at        timestamp with time zone
  )
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
$function$;

REVOKE ALL ON FUNCTION "public"."admin_list_authorized_emails"() FROM PUBLIC, "anon", "service_role";

GRANT EXECUTE ON FUNCTION "public"."admin_list_authorized_emails"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."admin_list_authorized_emails"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."admin_list_authorized_emails"() TO "postgres";
