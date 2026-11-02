-- CORE: file metadata, immutable template provenance and membership. No RPG mechanics.
create schema if not exists sheet_private;
-- Cluster-global role preparation lives in supabase/roles.sql and its bootstrap migration.
revoke all on schema sheet_private from public, anon, authenticated, service_role;
grant usage on schema sheet_private, app_private, public to sheet_api;
grant create on schema sheet_private to sheet_api;
grant execute on function public.current_user_access() to sheet_api;
grant execute on function app_private.normalize_email(text), app_private.lock_email(text) to sheet_api;
grant select on app_private.account_access, app_private.authorized_emails to sheet_api;
-- Identity-only bridge to the managed Auth schema; no data access or mutation.
create function sheet_private.actor_id()
returns uuid language sql stable security definer set search_path=''
as $$ select auth.uid(); $$;
revoke all on function sheet_private.actor_id() from public, anon, authenticated, service_role;
grant execute on function sheet_private.actor_id() to sheet_api;
create policy account_access_sheet_read on app_private.account_access for select to sheet_api using(user_id=(select sheet_private.actor_id()));
create policy authorized_emails_sheet_read on app_private.authorized_emails for select to sheet_api using(
  normalized_email in(select a.normalized_email from app_private.account_access a where a.user_id=(select sheet_private.actor_id()))
);

create function sheet_private.normalize_sheet_name(value text)
returns text language sql immutable strict set search_path=''
as $$ select btrim(value,chr(9)||chr(10)||chr(11)||chr(12)||chr(13)||chr(32)||chr(160)||chr(5760)
  ||(select string_agg(chr(n),'') from generate_series(8192,8202) n)
  ||chr(8232)||chr(8233)||chr(8239)||chr(8287)||chr(12288)||chr(65279)); $$;
create function sheet_private.name_length_utf16(value text)
returns integer language sql immutable strict set search_path=''
as $$ select (length(value)+(select count(*) from regexp_split_to_table(value,'') c where ascii(c)>65535))::integer; $$;

create table sheet_private.rpg_systems (
  id text primary key check(id<>''), name text not null check(name<>'')
);
create table sheet_private.templates (
  id uuid primary key default gen_random_uuid(),
  system_id text not null references sheet_private.rpg_systems(id),
  author_user_id uuid not null references auth.users(id),
  name text not null check(length(btrim(name))>0),
  unique(id,system_id), unique(id,author_user_id)
);
create index templates_author_idx on sheet_private.templates(author_user_id);
create table sheet_private.template_versions (
  id uuid primary key default gen_random_uuid(),
  template_id uuid not null, system_id text not null, author_user_id uuid not null,
  version_label text check(version_label is null or version_label<>''),
  source_version_id uuid,
  draft_command_id uuid,
  definition_key text not null, format_version integer not null check(format_version>0),
  source_hash text not null check(source_hash ~ '^[a-f0-9]{64}$'),
  created_at timestamptz not null default now(), published_at timestamptz, retired_at timestamptz,
  foreign key(template_id,system_id) references sheet_private.templates(id,system_id),
  foreign key(source_version_id,template_id) references sheet_private.template_versions(id,template_id) deferrable initially immediate,
  check((published_at is null and version_label is null and retired_at is null) or
    (published_at is not null and version_label is not null and (retired_at is null or retired_at>=published_at))),
  check(published_at is not null or (source_version_id is not null and draft_command_id is not null)),
  unique(template_id,version_label), unique(id,template_id), unique(id,template_id,system_id), unique(template_id,id)
);
create unique index template_draft_command_unique on sheet_private.template_versions(template_id,author_user_id,draft_command_id) where draft_command_id is not null;
alter table sheet_private.templates add column current_version_id uuid;
alter table sheet_private.templates add constraint templates_current_version_fk
  foreign key(id,current_version_id) references sheet_private.template_versions(template_id,id)
  deferrable initially immediate;
create table sheet_private.template_grants (
  template_id uuid not null references sheet_private.templates(id),
  user_id uuid not null references auth.users(id),
  primary key(template_id,user_id)
);
create index template_grants_user_idx on sheet_private.template_grants(user_id,template_id);
create table sheet_private.sheets (
  id uuid primary key default gen_random_uuid(),
  system_id text not null, template_id uuid not null, template_version_id uuid not null,
  name text not null check(name=sheet_private.normalize_sheet_name(name) and name<>'' and sheet_private.name_length_utf16(name)<=160),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  status text not null default 'ACTIVE' check(status='ACTIVE'),
  foreign key(template_version_id,template_id,system_id) references sheet_private.template_versions(id,template_id,system_id),
  unique(id,system_id)
);
create index sheets_origin_idx on sheet_private.sheets(template_version_id,template_id,system_id);
create index sheets_creator_idx on sheet_private.sheets(created_by);
create table sheet_private.sheet_members (
  sheet_id uuid not null references sheet_private.sheets(id),
  user_id uuid not null references auth.users(id),
  role text not null check(role in('OWNER','EDITOR','VIEWER')),
  primary key(sheet_id,user_id)
);
create index sheet_members_user_idx on sheet_private.sheet_members(user_id,sheet_id);
create table sheet_private.creation_commands (
  actor_id uuid not null references auth.users(id), command_id uuid not null,
  template_version_id uuid not null references sheet_private.template_versions(id),
  normalized_name text not null,
  sheet_id uuid not null unique references sheet_private.sheets(id),
  created_at timestamptz not null default now(),
  primary key(actor_id,command_id)
);
create index creation_commands_version_idx on sheet_private.creation_commands(template_version_id);

create function sheet_private.lock_template(template uuid)
returns void language sql volatile set search_path=''
as $$ select pg_advisory_xact_lock(hashtextextended(template::text,714)); $$;

create function sheet_private.protect_template_version()
returns trigger language plpgsql set search_path=''
as $$ begin
  perform sheet_private.lock_template(old.template_id);
  if old.published_at is not null and (
    (to_jsonb(new)-'retired_at') is distinct from (to_jsonb(old)-'retired_at')
    or (old.retired_at is not null and new.retired_at is distinct from old.retired_at)
  ) then raise exception 'Published versions are immutable.' using errcode='23514'; end if;
  return new;
end $$;
create trigger template_version_immutable before update on sheet_private.template_versions
for each row execute function sheet_private.protect_template_version();
create function sheet_private.serialize_template_grant()
returns trigger language plpgsql set search_path=''
as $$ begin
  if tg_op='UPDATE' and (new.template_id,new.user_id) is distinct from (old.template_id,old.user_id) then
    raise exception 'Replace a grant explicitly.' using errcode='23514';
  end if;
  if tg_op='DELETE' then perform sheet_private.lock_template(old.template_id); return old; end if;
  perform sheet_private.lock_template(new.template_id); return new;
end $$;
create trigger template_grant_serialization before insert or update or delete on sheet_private.template_grants
for each row execute function sheet_private.serialize_template_grant();

alter table sheet_private.rpg_systems enable row level security;
alter table sheet_private.rpg_systems force row level security;
alter table sheet_private.templates enable row level security;
alter table sheet_private.templates force row level security;
alter table sheet_private.template_versions enable row level security;
alter table sheet_private.template_versions force row level security;
alter table sheet_private.template_grants enable row level security;
alter table sheet_private.template_grants force row level security;
alter table sheet_private.sheets enable row level security;
alter table sheet_private.sheets force row level security;
alter table sheet_private.sheet_members enable row level security;
alter table sheet_private.sheet_members force row level security;
alter table sheet_private.creation_commands enable row level security;
alter table sheet_private.creation_commands force row level security;
create policy systems_api_read on sheet_private.rpg_systems for select to sheet_api using(true);
create policy templates_api_read on sheet_private.templates for select to sheet_api using(true);
create policy versions_api_read on sheet_private.template_versions for select to sheet_api using(true);
create policy grants_api_read on sheet_private.template_grants for select to sheet_api using(true);
create policy sheets_api_read on sheet_private.sheets for select to sheet_api using(true);
create policy members_api_read on sheet_private.sheet_members for select to sheet_api using(true);
create policy commands_api_read on sheet_private.creation_commands for select to sheet_api using(actor_id=(select sheet_private.actor_id()));
create policy sheets_api_insert on sheet_private.sheets for insert to sheet_api with check(created_by=(select sheet_private.actor_id()) and public.current_user_access());
create policy members_api_insert on sheet_private.sheet_members for insert to sheet_api with check(
  user_id=(select sheet_private.actor_id()) and role='OWNER' and exists(select 1 from sheet_private.sheets s where s.id=sheet_id and s.created_by=(select sheet_private.actor_id()))
);
create policy commands_api_insert on sheet_private.creation_commands for insert to sheet_api with check(
  actor_id=(select sheet_private.actor_id()) and exists(select 1 from sheet_private.sheets s where s.id=sheet_id and s.created_by=(select sheet_private.actor_id()))
);
revoke all on all tables in schema sheet_private from public, anon, authenticated, service_role;
revoke all on all functions in schema sheet_private from public, anon, authenticated, service_role;
grant select on all tables in schema sheet_private to sheet_api;
grant insert on sheet_private.sheets, sheet_private.sheet_members, sheet_private.creation_commands to sheet_api;
grant execute on function sheet_private.lock_template(uuid), sheet_private.actor_id() to sheet_api;
grant execute on function sheet_private.normalize_sheet_name(text), sheet_private.name_length_utf16(text) to sheet_api;

create function sheet_private.can_read_sheet(target uuid)
returns boolean language sql stable security definer set search_path=''
as $$ select public.current_user_access() and exists(
  select 1 from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
  where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and s.status='ACTIVE'
); $$;
alter function sheet_private.can_read_sheet(uuid) owner to sheet_api;
revoke all on function sheet_private.can_read_sheet(uuid) from public, anon, authenticated, service_role;
create function sheet_private.can_manage_sheet_members(target uuid)
returns boolean language sql stable security definer set search_path=''
as $$ select target is not null and public.current_user_access() and exists(
  select 1 from sheet_private.sheet_members m join sheet_private.sheets s on s.id=m.sheet_id
  where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and m.role='OWNER' and s.status='ACTIVE'
); $$;
alter function sheet_private.can_manage_sheet_members(uuid) owner to sheet_api;
revoke all on function sheet_private.can_manage_sheet_members(uuid) from public, anon, authenticated, service_role;
grant execute on function sheet_private.can_manage_sheet_members(uuid) to sheet_api;
revoke create on schema sheet_private from sheet_api;
