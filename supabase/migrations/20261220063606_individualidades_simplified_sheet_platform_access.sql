-- Reuse the simplified-sheet data already present in the hosted Fichas project.
create table if not exists public.individualidades_sheet_cloud (
    owner_id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
    revision integer not null check (revision > 0),
    snapshot jsonb not null,
    constraint individualidades_sheet_cloud_snapshot check (
        (jsonb_typeof(snapshot) = 'object'
        and snapshot->'version' = '1'::jsonb
        and jsonb_typeof(snapshot->'characters') = 'array') is true
    )
);

alter table public.individualidades_sheet_cloud enable row level security;
revoke all on table public.individualidades_sheet_cloud from public, anon, authenticated;
grant select, insert on table public.individualidades_sheet_cloud to authenticated;
grant update (snapshot, revision) on table public.individualidades_sheet_cloud to authenticated;

do $policies$
begin
    if not exists (
        select from pg_policies where schemaname = 'public'
          and tablename = 'individualidades_sheet_cloud' and policyname = 'individualidades_sheets_read_own'
    ) then
        create policy individualidades_sheets_read_own on public.individualidades_sheet_cloud
            for select to authenticated using ((select auth.uid()) = owner_id);
    end if;
    if not exists (
        select from pg_policies where schemaname = 'public'
          and tablename = 'individualidades_sheet_cloud' and policyname = 'individualidades_sheets_insert_own'
    ) then
        create policy individualidades_sheets_insert_own on public.individualidades_sheet_cloud
            for insert to authenticated with check ((select auth.uid()) = owner_id);
    end if;
    if not exists (
        select from pg_policies where schemaname = 'public'
          and tablename = 'individualidades_sheet_cloud' and policyname = 'individualidades_sheets_update_own'
    ) then
        create policy individualidades_sheets_update_own on public.individualidades_sheet_cloud
            for update to authenticated using ((select auth.uid()) = owner_id)
            with check ((select auth.uid()) = owner_id);
    end if;
    if not exists (
        select from pg_policies where schemaname = 'public'
          and tablename = 'individualidades_sheet_cloud' and policyname = 'individualidades_sheets_platform_access'
    ) then
        create policy individualidades_sheets_platform_access on public.individualidades_sheet_cloud
            as restrictive for all to authenticated using ((select public.current_user_access()))
            with check ((select public.current_user_access()));
    end if;
end
$policies$;

create or replace function app_private.enforce_individualidades_sheet_revision()
returns trigger
language plpgsql
set search_path = ''
as $guard$
begin
    if tg_op = 'INSERT' then
        if new.revision <> 1 then
            raise exception 'An initial sheet revision must be 1.' using errcode = '23514';
        end if;
    elsif new.revision::bigint <> old.revision::bigint + 1 then
        raise exception 'The sheet revision must advance by one.' using errcode = '23514';
    end if;
    return new;
end
$guard$;

revoke all on function app_private.enforce_individualidades_sheet_revision() from public, anon, authenticated;

create or replace trigger individualidades_sheet_revision_guard
before insert or update on public.individualidades_sheet_cloud
for each row execute function app_private.enforce_individualidades_sheet_revision();
