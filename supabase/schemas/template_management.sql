-- CORE: author-managed Template grants and immutable version lifecycle.
-- Definition payloads are copied unchanged; system-specific editing is out of scope here.
grant create on schema sheet_private,sheet_composition to sheet_api;
create function sheet_private.can_manage_template(target uuid)
returns boolean language sql stable security definer set search_path=''
as $$ select target is not null and public.current_user_access() and exists(
  select 1 from sheet_private.templates t where t.id=target and t.author_user_id=sheet_private.actor_id()
); $$;
alter function sheet_private.can_manage_template(uuid) owner to sheet_api;
revoke all on function sheet_private.can_manage_template(uuid) from public,anon,authenticated,service_role;
grant execute on function sheet_private.can_manage_template(uuid) to sheet_api;

create table sheet_private.template_grant_lookup_limits (
  actor_id uuid primary key references auth.users(id) on delete cascade,
  window_started_at timestamptz not null,
  attempts integer not null check(attempts between 1 and 30)
);
alter table sheet_private.template_grant_lookup_limits enable row level security;
alter table sheet_private.template_grant_lookup_limits force row level security;
create policy template_grant_lookup_actor on sheet_private.template_grant_lookup_limits
  for all to sheet_api using(actor_id=sheet_private.actor_id()) with check(actor_id=sheet_private.actor_id());
revoke all on sheet_private.template_grant_lookup_limits from public,anon,authenticated,service_role;
grant select,insert,update on sheet_private.template_grant_lookup_limits to sheet_api;

create policy templates_author_update on sheet_private.templates for update to sheet_api
  using(sheet_private.can_manage_template(id) or (public.current_user_access() and public.current_user_is_system_admin()))
  with check(sheet_private.can_manage_template(id) or (public.current_user_access() and public.current_user_is_system_admin()));
create policy versions_author_insert on sheet_private.template_versions for insert to sheet_api
  with check(author_user_id=sheet_private.actor_id() and sheet_private.can_manage_template(template_id));
create policy versions_author_update on sheet_private.template_versions for update to sheet_api
  using(sheet_private.can_manage_template(template_id)) with check(sheet_private.can_manage_template(template_id));
create policy versions_author_delete on sheet_private.template_versions for delete to sheet_api
  using(sheet_private.can_manage_template(template_id));
create policy grants_author_insert on sheet_private.template_grants for insert to sheet_api
  with check(sheet_private.can_manage_template(template_id));
create policy grants_author_delete on sheet_private.template_grants for delete to sheet_api
  using(sheet_private.can_manage_template(template_id));
create policy account_access_template_lookup on app_private.account_access for select to sheet_api using(
  sheet_private.can_manage_template(nullif(current_setting('app.template_grant_lookup_id',true),'')::uuid)
);
create policy authorized_emails_template_lookup on app_private.authorized_emails for select to sheet_api using(
  normalized_email in(select a.normalized_email from app_private.account_access a
    where sheet_private.can_manage_template(nullif(current_setting('app.template_grant_lookup_id',true),'')::uuid))
);
create policy account_access_template_recovery on app_private.account_access for select to sheet_api using(
  current_setting('app.template_author_recovery',true)='enabled' and public.current_user_access() and public.current_user_is_system_admin()
);
create policy authorized_emails_template_recovery on app_private.authorized_emails for select to sheet_api using(
  current_setting('app.template_author_recovery',true)='enabled' and public.current_user_access() and public.current_user_is_system_admin()
);
grant update on sheet_private.templates to sheet_api;
grant insert,update,delete on sheet_private.template_versions,sheet_private.template_grants to sheet_api;

create function sheet_private.validate_current_template_version()
returns trigger language plpgsql set search_path=''
as $$ begin
  if new.current_version_id is not null and new.current_version_id is distinct from old.current_version_id and not exists(
    select 1 from sheet_private.template_versions v where v.id=new.current_version_id and v.template_id=new.id
      and v.published_at is not null and v.retired_at is null
  ) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return new;
end $$;
create trigger template_current_version_valid before update of current_version_id on sheet_private.templates
for each row execute function sheet_private.validate_current_template_version();

create function sheet_private.protect_template_version_delete()
returns trigger language plpgsql set search_path=''
as $$ begin
  perform sheet_private.lock_template(old.template_id);
  if old.published_at is not null then raise exception 'Published versions are immutable.' using errcode='23514'; end if;
  return old;
end $$;
create trigger template_version_delete_guard before delete on sheet_private.template_versions
for each row execute function sheet_private.protect_template_version_delete();

create function sheet_composition.managed_templates()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
  if sheet_private.actor_id() is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('templateId',t.id,'systemId',t.system_id,'systemName',r.name,
      'templateName',t.name,'currentVersionId',t.current_version_id,'currentVersionLabel',cv.version_label)
    order by r.name,t.name,t.id)
    from sheet_private.templates t join sheet_private.rpg_systems r on r.id=t.system_id
    left join sheet_private.template_versions cv on cv.id=t.current_version_id
    where t.author_user_id=sheet_private.actor_id()),'[]'::jsonb);
end $$;
alter function sheet_composition.managed_templates() owner to sheet_api;
revoke all on function sheet_composition.managed_templates() from public,anon,service_role;
grant execute on function sheet_composition.managed_templates() to authenticated;

create function sheet_composition.template_grants(target_template uuid)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$ begin
  if not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_grant_lookup_id',target_template::text,true);
  return coalesce((select jsonb_agg(jsonb_build_object('userId',g.user_id,'email',a.normalized_email,
      'eligible',(a.account_state='ACTIVE' and a.can_access_app and e.is_active)) order by a.normalized_email)
    from sheet_private.template_grants g join app_private.account_access a on a.user_id=g.user_id
    left join app_private.authorized_emails e on e.normalized_email=a.normalized_email
    where g.template_id=target_template),'[]'::jsonb);
end $$;
alter function sheet_composition.template_grants(uuid) owner to sheet_api;
revoke all on function sheet_composition.template_grants(uuid) from public,anon,service_role;
grant execute on function sheet_composition.template_grants(uuid) to authenticated;

create function sheet_composition.template_versions(target_template uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
  if not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('versionId',v.id,'versionLabel',v.version_label,
      'status',case when v.published_at is null then 'DRAFT' when v.retired_at is not null then 'RETIRED' else 'PUBLISHED' end,
      'headRevisionId',v.head_revision_id,'sourceVersionId',v.source_version_id,'sourceVersionLabel',source.version_label,'isCurrent',coalesce(t.current_version_id=v.id,false),
      'createdAt',coalesce(v.published_at,v.created_at)) order by v.published_at desc nulls first,v.id)
    from sheet_private.template_versions v join sheet_private.templates t on t.id=v.template_id
    left join sheet_private.template_versions source on source.id=v.source_version_id
    where v.template_id=target_template),'[]'::jsonb);
end $$;
alter function sheet_composition.template_versions(uuid) owner to sheet_api;
revoke all on function sheet_composition.template_versions(uuid) from public,anon,service_role;
grant execute on function sheet_composition.template_versions(uuid) to authenticated;

create function sheet_composition.manage_template_grant(target_template uuid, operation text, target_email text, target_user uuid, reason text)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; normalized text; resolved_user uuid; changed integer;
  throttle sheet_private.template_grant_lookup_limits%rowtype;
begin
  if actor is null or not public.current_user_access()
    or operation not in ('ADD','REMOVE') or reason is null or length(btrim(reason))=0 or length(reason)>500 then
    raise exception 'Resource unavailable.' using errcode='42501';
  end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if operation='ADD' then
    normalized:=app_private.normalize_email(target_email);
    if normalized is null or normalized='' or length(normalized)>320 or target_user is not null then
      raise exception 'Invalid request.' using errcode='22023'; end if;
    if actor_email<=normalized then perform app_private.lock_email(actor_email); perform app_private.lock_email(normalized);
    else perform app_private.lock_email(normalized); perform app_private.lock_email(actor_email); end if;
  else
    if target_user is null or target_email is not null then raise exception 'Invalid request.' using errcode='22023'; end if;
    perform app_private.lock_email(actor_email);
  end if;
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if operation='ADD' then
    perform set_config('app.template_grant_lookup_id',target_template::text,true);
    perform pg_advisory_xact_lock(hashtextextended(actor::text,717));
    select * into throttle from sheet_private.template_grant_lookup_limits where actor_id=actor;
    if found and throttle.window_started_at>now()-interval '1 hour' and throttle.attempts>=30 then
      return jsonb_build_object('completed',false);
    end if;
    insert into sheet_private.template_grant_lookup_limits(actor_id,window_started_at,attempts)
      values(actor,now(),1) on conflict(actor_id) do update set
        window_started_at=case when sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour' then now() else sheet_private.template_grant_lookup_limits.window_started_at end,
        attempts=case when sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour' then 1 else sheet_private.template_grant_lookup_limits.attempts+1 end
      where sheet_private.template_grant_lookup_limits.window_started_at<=now()-interval '1 hour'
        or sheet_private.template_grant_lookup_limits.attempts<30;
    select a.user_id into resolved_user from app_private.account_access a join app_private.authorized_emails e
      on e.normalized_email=a.normalized_email and e.is_active
      where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
    if resolved_user is null then return jsonb_build_object('completed',false); end if;
    insert into sheet_private.template_grants(template_id,user_id) values(target_template,resolved_user) on conflict do nothing;
    get diagnostics changed=row_count;
    if changed=1 then perform app_private.record_template_audit('template_grant_added',resolved_user,target_template,reason); end if;
  else
    delete from sheet_private.template_grants where template_id=target_template and user_id=target_user;
    get diagnostics changed=row_count;
    if changed=1 then perform app_private.record_template_audit('template_grant_removed',target_user,target_template,reason); end if;
  end if;
  return jsonb_build_object('completed',true,'changed',(changed=1));
end $$;
alter function sheet_composition.manage_template_grant(uuid,text,text,uuid,text) owner to sheet_api;
revoke all on function sheet_composition.manage_template_grant(uuid,text,text,uuid,text) from public,anon,service_role;
grant execute on function sheet_composition.manage_template_grant(uuid,text,text,uuid,text) to authenticated;

create function sheet_composition.create_template_draft(target_template uuid, source_version uuid, command uuid)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; source sheet_private.template_versions%rowtype; prior sheet_private.template_versions%rowtype; draft_id uuid:=gen_random_uuid();
begin
  if actor is null or command is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into prior from sheet_private.template_versions v where v.template_id=target_template and v.author_user_id=actor and v.draft_command_id=command;
  if found then
    if prior.source_version_id is distinct from source_version then raise exception 'Command conflict.' using errcode='23505'; end if;
    return jsonb_build_object('versionId',prior.id,'sourceVersionId',prior.source_version_id,'status','DRAFT');
  end if;
  select * into source from sheet_private.template_versions v where v.id=source_version and v.template_id=target_template
    and v.published_at is not null and v.retired_at is null;
  if not found or not sheet_composition.supports_definition(source.system_id,source.format_version,source.definition_key,source.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,source_version_id,draft_command_id,
    definition_key,format_version,source_hash,published_at,retired_at)
  values(draft_id,target_template,source.system_id,actor,null,source.id,command,source.definition_key,source.format_version,source.source_hash,null,null);
  perform individualidades_private.append_template_revision(draft_id,coalesce((select d.definition from individualidades_private.template_revision_definitions d where d.revision_id=source.head_revision_id),individualidades_private.empty_template_definition()));
  return jsonb_build_object('versionId',draft_id,'sourceVersionId',source.id,'status','DRAFT');
end $$;
alter function sheet_composition.create_template_draft(uuid,uuid,uuid) owner to sheet_api;
revoke all on function sheet_composition.create_template_draft(uuid,uuid,uuid) from public,anon,service_role;
grant execute on function sheet_composition.create_template_draft(uuid,uuid,uuid) to authenticated;

create function sheet_composition.publish_template_draft(target_template uuid, target_version uuid)
returns jsonb language plpgsql volatile security definer set search_path=''
as $$ declare actor uuid:=sheet_private.actor_id(); actor_email text; next_label bigint; draft sheet_private.template_versions%rowtype;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into draft from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template;
  if not found or not sheet_composition.supports_definition(draft.system_id,draft.format_version,draft.definition_key,draft.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if draft.head_revision_id is not null and nullif(current_setting('app.template_publish_head',true),'')::uuid is distinct from draft.head_revision_id then raise exception 'Revision conflict.' using errcode='40001'; end if;
  if draft.published_at is not null then return jsonb_build_object('versionId',draft.id,'versionLabel',draft.version_label); end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $$;
alter function sheet_composition.publish_template_draft(uuid,uuid) owner to sheet_api;
revoke all on function sheet_composition.publish_template_draft(uuid,uuid) from public,anon,service_role;
grant execute on function sheet_composition.publish_template_draft(uuid,uuid) to authenticated;

create function sheet_composition.set_current_template_version(target_template uuid, target_version uuid)
returns void language plpgsql volatile security definer set search_path=''
as $$ declare actor uuid:=sheet_private.actor_id(); actor_email text;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if not exists(select 1 from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.published_at is not null and v.retired_at is null) then
    raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set current_version_id=target_version where id=target_template;
end $$;
alter function sheet_composition.set_current_template_version(uuid,uuid) owner to sheet_api;
revoke all on function sheet_composition.set_current_template_version(uuid,uuid) from public,anon,service_role;
grant execute on function sheet_composition.set_current_template_version(uuid,uuid) to authenticated;

create function sheet_composition.retire_template_version(target_template uuid, target_version uuid)
returns void language plpgsql volatile security definer set search_path=''
as $$ declare actor uuid:=sheet_private.actor_id(); actor_email text;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  if exists(select 1 from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template and v.published_at is not null and v.retired_at is not null) then return; end if;
  update sheet_private.template_versions set retired_at=now() where id=target_version and template_id=target_template and published_at is not null and retired_at is null;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set current_version_id=null where id=target_template and current_version_id=target_version;
end $$;
alter function sheet_composition.retire_template_version(uuid,uuid) owner to sheet_api;
revoke all on function sheet_composition.retire_template_version(uuid,uuid) from public,anon,service_role;
grant execute on function sheet_composition.retire_template_version(uuid,uuid) to authenticated;

create function sheet_composition.recover_template_author(target_template uuid, target_email text, reason text)
returns void language plpgsql volatile security definer set search_path=''
as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; normalized text; old_author_email text; normalized_old_author_email text; next_author uuid; old_author uuid; observed_author uuid;
begin
  if actor is null or not public.current_user_access() or not public.current_user_is_system_admin() or reason is null or length(btrim(reason))=0 or length(reason)>500 then
    raise exception 'Resource unavailable.' using errcode='42501'; end if;
  normalized:=app_private.normalize_email(target_email);
  if normalized is null or length(normalized)>320 then raise exception 'Invalid request.' using errcode='22023'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_author_recovery','enabled',true);
  select author_user_id into old_author from sheet_private.templates where id=target_template;
  if old_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into old_author_email from app_private.account_access where user_id=old_author;
  if old_author_email is null then old_author_email:=''; end if;
  for normalized_old_author_email in
    select distinct candidate from unnest(array[actor_email,normalized,old_author_email]) as candidates(candidate) where candidate<>'' order by candidate
  loop perform app_private.lock_email(normalized_old_author_email); end loop;
  if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select author_user_id into observed_author from sheet_private.templates where id=target_template;
  if observed_author is distinct from old_author then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select a.user_id into next_author from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
    where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
  if next_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if next_author=old_author then return; end if;
  if exists(select 1 from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active
      where a.user_id=old_author and a.account_state='ACTIVE' and a.can_access_app) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  update sheet_private.templates set author_user_id=next_author where id=target_template;
  perform app_private.record_template_audit('template_author_recovered',next_author,target_template,reason);
end $$;
alter function sheet_composition.recover_template_author(uuid,text,text) owner to sheet_api;
revoke all on function sheet_composition.recover_template_author(uuid,text,text) from public,anon,service_role;
grant execute on function sheet_composition.recover_template_author(uuid,text,text) to authenticated;

create function sheet_composition.template_author_recovery_candidates()
returns jsonb language plpgsql stable security definer set search_path=''
as $$ begin
  if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform set_config('app.template_author_recovery','enabled',true);
  return coalesce((select jsonb_agg(jsonb_build_object('templateId',t.id,'templateName',t.name,'systemName',r.name,
      'authorEmail',a.normalized_email) order by r.name,t.name,t.id)
    from sheet_private.templates t join sheet_private.rpg_systems r on r.id=t.system_id
    left join app_private.account_access a on a.user_id=t.author_user_id
    where not exists(select 1 from app_private.account_access current_author join app_private.authorized_emails e
      on e.normalized_email=current_author.normalized_email and e.is_active
      where current_author.user_id=t.author_user_id and current_author.account_state='ACTIVE' and current_author.can_access_app)),'[]'::jsonb);
end $$;
alter function sheet_composition.template_author_recovery_candidates() owner to sheet_api;
revoke all on function sheet_composition.template_author_recovery_candidates() from public,anon,service_role;
grant execute on function sheet_composition.template_author_recovery_candidates() to authenticated;

create function public.list_managed_templates()
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.managed_templates(); $$;
create function public.list_template_grants(template_id uuid)
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.template_grants(template_id); $$;
create function public.list_template_versions(template_id uuid)
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.template_versions(template_id); $$;
create function public.manage_template_grant(template_id uuid,operation text,target_email text,target_user_id uuid,reason text)
returns jsonb language sql volatile security invoker set search_path=''
as $$ select sheet_composition.manage_template_grant(template_id,operation,target_email,target_user_id,reason); $$;
create function public.create_template_draft(template_id uuid,source_version_id uuid,command_id uuid)
returns jsonb language sql volatile security invoker set search_path=''
as $$ select sheet_composition.create_template_draft(template_id,source_version_id,command_id); $$;
create function public.publish_template_draft(template_id uuid,version_id uuid)
returns jsonb language sql volatile security invoker set search_path=''
as $$ select sheet_composition.publish_template_draft(template_id,version_id); $$;
create function public.set_current_template_version(template_id uuid,version_id uuid)
returns void language sql volatile security invoker set search_path=''
as $$ select sheet_composition.set_current_template_version(template_id,version_id); $$;
create function public.retire_template_version(template_id uuid,version_id uuid)
returns void language sql volatile security invoker set search_path=''
as $$ select sheet_composition.retire_template_version(template_id,version_id); $$;
create function public.recover_template_author(template_id uuid,target_email text,reason text)
returns void language sql volatile security invoker set search_path=''
as $$ select sheet_composition.recover_template_author(template_id,target_email,reason); $$;
create function public.list_template_author_recovery_candidates()
returns jsonb language sql stable security invoker set search_path=''
as $$ select sheet_composition.template_author_recovery_candidates(); $$;
revoke all on function public.list_managed_templates(),public.list_template_grants(uuid),public.list_template_versions(uuid),
  public.manage_template_grant(uuid,text,text,uuid,text),public.create_template_draft(uuid,uuid,uuid),public.publish_template_draft(uuid,uuid),
  public.set_current_template_version(uuid,uuid),public.retire_template_version(uuid,uuid),public.recover_template_author(uuid,text,text),public.list_template_author_recovery_candidates()
  from public,anon,service_role;
grant execute on function public.list_managed_templates(),public.list_template_grants(uuid),public.list_template_versions(uuid),
  public.manage_template_grant(uuid,text,text,uuid,text),public.create_template_draft(uuid,uuid,uuid),public.publish_template_draft(uuid,uuid),
  public.set_current_template_version(uuid,uuid),public.retire_template_version(uuid,uuid),public.recover_template_author(uuid,text,text),public.list_template_author_recovery_candidates()
  to authenticated;
revoke create on schema sheet_private,sheet_composition from sheet_api;
