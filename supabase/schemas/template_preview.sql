create function individualidades_private.template_catalog_data() returns jsonb language sql stable set search_path='' as $$
 select jsonb_build_object('catalog',coalesce(jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition) order by i.definition->>'name') filter(where i.content_type<>'basic_ability'),'[]'::jsonb),
 'basicAbilities',coalesce(jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition)) filter(where i.content_type='basic_ability'),'[]'::jsonb))
 from content_private.items i where i.system_id='individualidades' and i.owner_id is null;
$$;
revoke all on function individualidades_private.template_catalog_data() from public,anon,authenticated,service_role;
grant execute on function individualidades_private.template_catalog_data() to sheet_api;

create function sheet_composition.template_catalog(target_template uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$ begin
 if not sheet_private.can_manage_template(target_template) or not exists(select 1 from sheet_private.templates t where t.id=target_template and t.system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return individualidades_private.template_catalog_data();
end $$;
create function sheet_composition.template_preview(target_version uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare v sheet_private.template_versions%rowtype; payload jsonb; begin
 if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into v from sheet_private.template_versions t where t.id=target_version and t.system_id='individualidades' and t.published_at is not null and t.retired_at is null
 and exists(select 1 from sheet_private.template_grants g where g.template_id=t.template_id and g.user_id=sheet_private.actor_id());
 if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select d.definition into payload from individualidades_private.template_revision_definitions d where d.revision_id=v.head_revision_id;
 return individualidades_private.template_catalog_data()||jsonb_build_object('definition',coalesce(payload,individualidades_private.empty_template_definition()));
end $$;
create function public.read_individualidades_template_catalog(template_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$ select sheet_composition.template_catalog(template_id); $$;
create function public.read_individualidades_template_preview(version_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$ select sheet_composition.template_preview(version_id); $$;
revoke all on function sheet_composition.template_catalog(uuid),sheet_composition.template_preview(uuid),public.read_individualidades_template_catalog(uuid),public.read_individualidades_template_preview(uuid) from public,anon,service_role;
grant execute on function sheet_composition.template_catalog(uuid),sheet_composition.template_preview(uuid),public.read_individualidades_template_catalog(uuid),public.read_individualidades_template_preview(uuid) to authenticated;
