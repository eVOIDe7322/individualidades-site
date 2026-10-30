-- RQ-008: System Admin publication independent from Sheet membership.
grant execute on function public.current_user_is_system_admin() to sheet_api;
grant create on schema individualidades_private to sheet_api;
grant update(definition,version,updated_at) on content_private.items to sheet_api;
create policy official_catalog_admin_update on content_private.items for update to sheet_api
 using(owner_id is null and public.current_user_is_system_admin())
 with check(owner_id is null and public.current_user_is_system_admin());

create table content_private.publication_commands (
 command_id uuid primary key, content_id uuid not null references content_private.items(id),
 author_id uuid not null references auth.users(id), previous_version integer not null check(previous_version>0),
 published_version integer not null check(published_version=previous_version+1),
 previous_definition jsonb not null check(jsonb_typeof(previous_definition)='object' and octet_length(previous_definition::text)<=80000),
 published_definition jsonb not null check(jsonb_typeof(published_definition)='object' and octet_length(published_definition::text)<=80000),
 published_at timestamptz not null default now(), unique(content_id,published_version)
);
create index publication_commands_author_idx on content_private.publication_commands(author_id);
alter table content_private.publication_commands enable row level security;
alter table content_private.publication_commands force row level security;
create policy publications_admin_read on content_private.publication_commands for select to sheet_api using(public.current_user_is_system_admin());
create policy publications_admin_insert on content_private.publication_commands for insert to sheet_api with check(public.current_user_is_system_admin() and author_id=(select sheet_private.actor_id()));
revoke all on content_private.publication_commands from public,anon,authenticated,service_role;
grant select,insert on content_private.publication_commands to sheet_api;

create function individualidades_private.list_official_abilities() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin','OFFICIAL','version',version,'definition',definition) order by content_type,definition->>'specialization',(definition->>'minimum_level')::integer,definition->>'name') from content_private.items where system_id='individualidades' and owner_id is null and content_type in ('basic_ability','ability')),'[]'::jsonb);
end $$;

create function individualidades_private.publish_official_ability(target uuid, expected integer, command uuid, value jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; item content_private.items%rowtype; prior content_private.publication_commands%rowtype;
begin
 if actor is null or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if target is null or expected is null or expected<1 or command is null or value is null or jsonb_typeof(value)<>'object' or octet_length(value::text)>80000 then raise exception 'Invalid request.' using errcode='22023'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 if not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into item from content_private.items where id=target and system_id='individualidades' and owner_id is null and content_type in ('basic_ability','ability') for update;
 if not found or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from content_private.publication_commands where command_id=command;
 if found then
  if prior.author_id<>actor or prior.content_id<>target or prior.previous_version<>expected or prior.published_definition<>value then raise exception 'Command conflict.' using errcode='23505'; end if;
  return jsonb_build_object('id',target,'system_id','individualidades','content_type',item.content_type,'origin','OFFICIAL','version',prior.published_version,'definition',prior.published_definition);
 end if;
 if item.version<>expected then raise exception 'Version conflict.' using errcode='40001'; end if;
 if not individualidades_private.validate_content(item.content_type,value) then raise exception 'Invalid definition.' using errcode='22023'; end if;
 if item.content_type='basic_ability' and (value->'minimum_level' is distinct from item.definition->'minimum_level' or value->'specialization' is distinct from item.definition->'specialization' or value->'focus' is distinct from item.definition->'focus') then raise exception 'Structural fields cannot be changed.' using errcode='22023'; end if;
 update content_private.items set definition=value,version=version+1,updated_at=now() where id=target;
 insert into content_private.publication_commands(command_id,content_id,author_id,previous_version,published_version,previous_definition,published_definition) values(command,target,actor,item.version,item.version+1,item.definition,value);
 return jsonb_build_object('id',target,'system_id','individualidades','content_type',item.content_type,'origin','OFFICIAL','version',item.version+1,'definition',value);
end $$;

grant create on schema individualidades_private to sheet_api;
alter function individualidades_private.list_official_abilities() owner to sheet_api;
alter function individualidades_private.publish_official_ability(uuid,integer,uuid,jsonb) owner to sheet_api;
revoke all on function individualidades_private.list_official_abilities(),individualidades_private.publish_official_ability(uuid,integer,uuid,jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.list_official_abilities(),individualidades_private.publish_official_ability(uuid,integer,uuid,jsonb) to authenticated;
create function public.list_individualidades_official_abilities() returns jsonb language sql stable security invoker set search_path='' as $$ select individualidades_private.list_official_abilities(); $$;
create function public.publish_individualidades_official_ability(content_id uuid,expected_version integer,command_id uuid,definition jsonb) returns jsonb language sql volatile security invoker set search_path='' as $$ select individualidades_private.publish_official_ability(content_id,expected_version,command_id,definition); $$;
revoke all on function public.list_individualidades_official_abilities(),public.publish_individualidades_official_ability(uuid,integer,uuid,jsonb) from public,anon,service_role;
grant execute on function public.list_individualidades_official_abilities(),public.publish_individualidades_official_ability(uuid,integer,uuid,jsonb) to authenticated;
revoke create on schema individualidades_private from sheet_api;
