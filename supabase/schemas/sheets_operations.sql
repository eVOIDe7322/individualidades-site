-- CROSS-CUTTING server composition: dispatch compiled initializers. Core has no RPG import.
create schema if not exists sheet_composition;
revoke all on schema sheet_composition from public, anon, authenticated, service_role;
grant usage on schema sheet_composition to sheet_api, authenticated;
grant create on schema sheet_composition to sheet_api;

create function sheet_composition.supports_definition(system text, format integer, definition text, source text)
returns boolean language sql immutable set search_path=''
as $$ select coalesce(system='individualidades' and format=1 and definition='blank-character-v1'
  and source='1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',false); $$;
revoke all on function sheet_composition.supports_definition(text,integer,text,text) from public, anon, authenticated, service_role;
grant execute on function sheet_composition.supports_definition(text,integer,text,text) to sheet_api;

create function sheet_composition.sheet_result(target uuid)
returns jsonb language sql stable set search_path=''
as $$ select jsonb_build_object('sheetId',s.id,'systemId',s.system_id,'templateId',s.template_id,'templateVersionId',s.template_version_id,'name',s.name)
  from sheet_private.sheets s where s.id=target; $$;
revoke all on function sheet_composition.sheet_result(uuid) from public, anon, authenticated, service_role;
grant execute on function sheet_composition.sheet_result(uuid) to sheet_api;

create function sheet_composition.create_sheet(command_id uuid, template_version_id uuid, name text)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$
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
end $$;
alter function sheet_composition.create_sheet(uuid,uuid,text) owner to sheet_api;
revoke all on function sheet_composition.create_sheet(uuid,uuid,text) from public, anon, service_role;
grant execute on function sheet_composition.create_sheet(uuid,uuid,text) to authenticated;

create function sheet_composition.available_templates()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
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
end $$;
alter function sheet_composition.available_templates() owner to sheet_api;
revoke all on function sheet_composition.available_templates() from public, anon, service_role;
grant execute on function sheet_composition.available_templates() to authenticated;

create function sheet_composition.read_sheet(target uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$ declare result jsonb; begin
  if not sheet_private.can_read_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select sheet_composition.sheet_result(s.id)||jsonb_build_object('systemName',r.name,'templateName',t.name,
    'versionLabel',v.version_label,'createdAt',s.created_at,'memberRole',m.role) into result
  from sheet_private.sheets s join sheet_private.sheet_members m on m.sheet_id=s.id and m.user_id=sheet_private.actor_id()
  join sheet_private.template_versions v on v.id=s.template_version_id join sheet_private.templates t on t.id=s.template_id
  join sheet_private.rpg_systems r on r.id=s.system_id where s.id=target;
  return result;
end $$;
alter function sheet_composition.read_sheet(uuid) owner to sheet_api;
revoke all on function sheet_composition.read_sheet(uuid) from public, anon, service_role;
grant execute on function sheet_composition.read_sheet(uuid) to authenticated;

create function sheet_composition.my_sheets()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
  if not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(sheet_composition.read_sheet(s.id) order by s.created_at desc,s.id)
    from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
    where m.user_id=sheet_private.actor_id() and s.status='ACTIVE'),'[]'::jsonb);
end $$;
alter function sheet_composition.my_sheets() owner to sheet_api;
revoke all on function sheet_composition.my_sheets() from public, anon, service_role;
grant execute on function sheet_composition.my_sheets() to authenticated;

create function public.create_sheet_from_template(command_id uuid,template_version_id uuid,name text)
returns jsonb language sql volatile security invoker set search_path=''
as $$ select sheet_composition.create_sheet(command_id,template_version_id,name); $$;
create function public.list_available_templates()
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.available_templates(); $$;
create function public.read_sheet(sheet_id uuid)
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.read_sheet(sheet_id); $$;
create function public.list_my_sheets()
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.my_sheets(); $$;
revoke all on function public.create_sheet_from_template(uuid,uuid,text), public.list_available_templates(), public.read_sheet(uuid), public.list_my_sheets() from public, anon, service_role;
grant execute on function public.create_sheet_from_template(uuid,uuid,text), public.list_available_templates(), public.read_sheet(uuid), public.list_my_sheets() to authenticated;
revoke create on schema sheet_composition from sheet_api;
