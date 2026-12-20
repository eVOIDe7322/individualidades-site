create table if not exists sheet_private.simplified_sheet_characters (
    sheet_id uuid primary key references sheet_private.sheets(id) on delete cascade,
    character jsonb not null check (jsonb_typeof(character)='object')
);

alter table sheet_private.simplified_sheet_characters enable row level security;
alter table sheet_private.simplified_sheet_characters force row level security;
revoke all on table sheet_private.simplified_sheet_characters from public, anon, authenticated, service_role;
grant select, insert, update on table sheet_private.simplified_sheet_characters to sheet_api;
create policy simplified_sheet_read on sheet_private.simplified_sheet_characters for select to sheet_api
    using (sheet_private.can_read_sheet(sheet_id));
create policy simplified_sheet_insert on sheet_private.simplified_sheet_characters for insert to sheet_api
    with check (sheet_private.can_edit_sheet(sheet_id));
create policy simplified_sheet_update on sheet_private.simplified_sheet_characters for update to sheet_api
    using (sheet_private.can_edit_sheet(sheet_id)) with check (sheet_private.can_edit_sheet(sheet_id));

grant create on schema public to sheet_api;

create function public.read_individualidades_simplified_sheet(target_sheet uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $read$
declare result jsonb;
begin
    if not sheet_private.can_read_sheet(target_sheet) then
        raise exception 'Resource unavailable.' using errcode='42501';
    end if;
    select jsonb_build_object('revision',s.revision,'name',s.name,'character',c.character) into result
      from sheet_private.sheets s left join sheet_private.simplified_sheet_characters c on c.sheet_id=s.id
      where s.id=target_sheet and s.template_version_id='49beeba3-cbe6-426b-9d79-f6bac47f798f';
    if result is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
    return result;
end
$read$;
alter function public.read_individualidades_simplified_sheet(uuid) owner to sheet_api;
revoke all on function public.read_individualidades_simplified_sheet(uuid) from public, anon, authenticated, service_role;
grant execute on function public.read_individualidades_simplified_sheet(uuid) to authenticated, sheet_api;

create function public.save_individualidades_simplified_sheet(target_sheet uuid, expected_revision bigint, character_data jsonb)
returns jsonb language plpgsql volatile security definer set search_path=''
as $write$
declare
    current_revision bigint;
    actor uuid := sheet_private.actor_id();
    actor_email text;
begin
    if actor is null or not sheet_private.can_edit_sheet(target_sheet) then
        raise exception 'Resource unavailable.' using errcode='42501';
    end if;
    if (expected_revision>=0 and jsonb_typeof(character_data)='object'
        and octet_length(character_data::text)<=32000000
        and character_data->>'id'=target_sheet::text) is not true then
        raise exception 'Invalid sheet.' using errcode='22023';
    end if;
    select normalized_email into actor_email from app_private.account_access where user_id=actor;
    perform app_private.lock_email(actor_email);
    perform pg_advisory_xact_lock(hashtextextended(target_sheet::text,716));
    select revision into current_revision from sheet_private.sheets
      where id=target_sheet and template_version_id='49beeba3-cbe6-426b-9d79-f6bac47f798f' for update;
    if current_revision is null or not sheet_private.can_edit_sheet(target_sheet) then
        raise exception 'Resource unavailable.' using errcode='42501';
    end if;
    if current_revision<>expected_revision then return jsonb_build_object('conflict',true); end if;
    insert into sheet_private.simplified_sheet_characters(sheet_id,character) values(target_sheet,character_data)
      on conflict(sheet_id) do update set character=excluded.character;
    update sheet_private.sheets set revision=current_revision+1, updated_at=now() where id=target_sheet;
    insert into sheet_private.sheet_revisions(sheet_id,revision,author_id,command_id,change_data)
      values(target_sheet,current_revision+1,actor,gen_random_uuid(),jsonb_build_object('simplified_sheet',true));
    return jsonb_build_object('revision',current_revision+1);
end
$write$;
alter function public.save_individualidades_simplified_sheet(uuid,bigint,jsonb) owner to sheet_api;
revoke all on function public.save_individualidades_simplified_sheet(uuid,bigint,jsonb) from public, anon, authenticated, service_role;
grant execute on function public.save_individualidades_simplified_sheet(uuid,bigint,jsonb) to authenticated;

revoke create on schema public from sheet_api;
