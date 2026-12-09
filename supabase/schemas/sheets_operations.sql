-- CROSS-CUTTING server composition: dispatch compiled initializers. Core has no RPG import.
create schema if not exists sheet_composition;
revoke all on schema sheet_composition from public, anon, authenticated, service_role;
grant usage on schema sheet_composition to sheet_api, authenticated;
grant create on schema sheet_composition to sheet_api;

create function sheet_composition.supports_definition(system text, format integer, definition text, source text)
returns boolean language sql immutable set search_path=''
as $$ select coalesce(system='individualidades' and format=1 and definition in ('blank-character-v1','individualidades-template-v1')
  and source in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43'),false); $$;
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
    insert into individualidades_private.initial_characters(sheet_id,character_name,ruleset_source_hash) values(new_sheet,normalized,v.source_hash);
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
          'templateName',t.name,'versionLabel',v.version_label,'publishedAt',v.published_at,'isCurrent',coalesce(t.current_version_id=v.id,false)) item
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
-- CORE membership management: only an active Sheet Owner can manage Editor/Viewer.
-- Internal account lookup is scoped to the Sheet ID set by the two guarded RPCs below.
create policy account_access_sheet_member_lookup on app_private.account_access for select to sheet_api using(
  user_id=(select sheet_private.actor_id())
  or sheet_private.can_manage_sheet_members(nullif(current_setting('app.membership_sheet_id',true),'')::uuid)
);
create policy authorized_emails_sheet_member_lookup on app_private.authorized_emails for select to sheet_api using(
  normalized_email in(select a.normalized_email from app_private.account_access a
    where a.user_id=(select sheet_private.actor_id())
      or sheet_private.can_manage_sheet_members(nullif(current_setting('app.membership_sheet_id',true),'')::uuid))
);

create policy members_api_managed_insert on sheet_private.sheet_members for insert to sheet_api with check(
  role in('EDITOR','VIEWER')
  and sheet_private.can_manage_sheet_members(sheet_id)
  and exists(select 1 from app_private.account_access a join app_private.authorized_emails e
    on e.normalized_email=a.normalized_email and e.is_active
    where a.user_id=sheet_members.user_id and a.account_state='ACTIVE' and a.can_access_app)
);
create policy members_api_managed_update on sheet_private.sheet_members for update to sheet_api
  using(role in('EDITOR','VIEWER') and sheet_private.can_manage_sheet_members(sheet_id))
  with check(role in('EDITOR','VIEWER') and sheet_private.can_manage_sheet_members(sheet_id));
create policy members_api_managed_delete on sheet_private.sheet_members for delete to sheet_api
  using(role in('EDITOR','VIEWER') and sheet_private.can_manage_sheet_members(sheet_id));
grant insert,update,delete on sheet_private.sheet_members to sheet_api;

create function sheet_composition.sheet_members(target uuid)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$ declare result jsonb; begin
  if target is null or not sheet_private.can_manage_sheet_members(target) then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  perform set_config('app.membership_sheet_id',target::text,true);
  select coalesce(jsonb_agg(jsonb_build_object('userId',m.user_id,'email',a.normalized_email,'role',m.role)
    order by case m.role when 'OWNER' then 0 when 'EDITOR' then 1 else 2 end,a.normalized_email),'[]'::jsonb)
    into result from sheet_private.sheet_members m join app_private.account_access a on a.user_id=m.user_id
    where m.sheet_id=target;
  return result;
end $$;
alter function sheet_composition.sheet_members(uuid) owner to sheet_api;
revoke all on function sheet_composition.sheet_members(uuid) from public,anon,service_role;
grant execute on function sheet_composition.sheet_members(uuid) to authenticated;

create function sheet_composition.manage_sheet_member(target uuid, operation text, target_email text, target_user uuid, target_role text)
returns void language plpgsql volatile security definer set search_path=''
as $$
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
end $$;
alter function sheet_composition.manage_sheet_member(uuid,text,text,uuid,text) owner to sheet_api;
revoke all on function sheet_composition.manage_sheet_member(uuid,text,text,uuid,text) from public,anon,service_role;
grant execute on function sheet_composition.manage_sheet_member(uuid,text,text,uuid,text) to authenticated;

create function public.list_sheet_members(target_sheet uuid)
returns jsonb language sql volatile security invoker set search_path=''
as $$ select sheet_composition.sheet_members(target_sheet); $$;
create function public.manage_sheet_member(target_sheet uuid,operation text,target_email text,target_user_id uuid,target_role text)
returns void language sql volatile security invoker set search_path=''
as $$ select sheet_composition.manage_sheet_member(target_sheet,operation,target_email,target_user_id,target_role); $$;
revoke all on function public.list_sheet_members(uuid),public.manage_sheet_member(uuid,text,text,uuid,text) from public,anon,service_role;
grant execute on function public.list_sheet_members(uuid),public.manage_sheet_member(uuid,text,text,uuid,text) to authenticated;
revoke create on schema sheet_composition from sheet_api;
