-- Register the simplified presentation as its own published version of the existing Ficha template.
do $register$
declare
    variant constant uuid := '49beeba3-cbe6-426b-9d79-f6bac47f798f';
    origin sheet_private.template_versions%rowtype;
    next_label text;
begin
    if exists(select 1 from sheet_private.template_versions where id=variant) then return; end if;
    select v.* into origin
    from sheet_private.templates t join sheet_private.template_versions v on v.id=t.current_version_id
    where t.system_id='individualidades' and t.name='Ficha'
      and v.published_at is not null and v.retired_at is null;
    if not found then return; end if;
    perform sheet_private.lock_template(origin.template_id);
    select (coalesce(max(case when v.version_label ~ '^[0-9]{1,8}$' then v.version_label::integer end),0)+1)::text
      into next_label from sheet_private.template_versions v where v.template_id=origin.template_id;
    -- The simplified sheet begins with an empty character and follows the published system initializer.
    insert into sheet_private.template_versions
      (id,template_id,system_id,author_user_id,version_label,definition_key,format_version,source_hash,published_at,source_version_id,source_origin)
    values
      (variant,origin.template_id,origin.system_id,origin.author_user_id,next_label,origin.definition_key,
       origin.format_version,origin.source_hash,now(),origin.id,'COMPILED_EMPTY_INITIALIZER');
end
$register$;

