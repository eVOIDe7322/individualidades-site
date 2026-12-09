-- RQ-025: relational lifecycle, immutable module revisions and metadata-only audit.
grant create on schema sheet_composition to sheet_api;
alter table sheet_private.templates add column created_by uuid references auth.users(id);
alter table sheet_private.template_versions add column source_origin text not null default 'PUBLISHED_VERSION'
  check(source_origin in ('PUBLISHED_VERSION','COMPILED_EMPTY_INITIALIZER','EDITORIAL_REVISION'));
alter table sheet_private.template_versions add column head_revision_id uuid;

create function individualidades_private.valid_template_definition(value jsonb) returns boolean
language plpgsql stable set search_path='' as $$
declare k text; r jsonb; begin
 if value is null or octet_length(value::text)>1048576 or not extensions.jsonb_matches_schema(individualidades_private.template_definition_schema(),value) then return false; end if;
 if value->>'rulesetSourceHash' not in ('1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57','8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43') then return false; end if;
 foreach k in array array['skills','officialContent','qualities','defects','equipment','techniques','talents','chosenAbilities','trainingEntries','damageDefenses'] loop
   if (select count(distinct coalesce(e->>'id',e->>'instanceId')) from jsonb_array_elements(value->k)e)<>jsonb_array_length(value->k) then return false; end if;
 end loop;
 if exists(select 1 from jsonb_array_elements(value->'officialContent') e where e->>'contentType' in ('variant','personality') group by e->>'contentType' having count(*)>1) then return false; end if;
 if value#>>'{values,focus}' is not null and not (
   (value#>>'{values,specialization}'='ofensiva' and value#>>'{values,focus}' in ('vanguarda','duelista','artilheiro')) or
   (value#>>'{values,specialization}'='tatica' and value#>>'{values,focus}' in ('atirador','escaramucador','controlador')) or
   (value#>>'{values,specialization}'='suporte' and value#>>'{values,focus}' in ('guardiao','amparador','estrategista'))) then return false; end if;
 for r in select * from jsonb_array_elements(value->'officialContent') loop
   k:=case r->>'contentType' when 'talent' then 'talents' when 'ability' then 'chosenAbilities' when 'training' then 'trainingEntries' when 'equipment' then 'equipment' else null end;
   if k is not null and not exists(select 1 from jsonb_array_elements(value->k) e where e->>'id'=r->>'instanceId') then return false; end if;
 end loop;
 for r in select * from jsonb_array_elements(value->'techniques') loop
   if r#>'{configuration,reserve_active}'='true'::jsonb then return false; end if;
   if not individualidades_private.validate_technique_configuration(r->'configuration') or not individualidades_private.validate_technique_construction(r->'construction') then return false; end if;
   if exists(select 1 from jsonb_array_elements(r#>'{construction,modifications}') m where m->>'origin'='CUSTOM') then return false; end if;
 end loop;
 return true;
exception when others then return false;
end $$;
revoke all on function individualidades_private.valid_template_definition(jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.valid_template_definition(jsonb) to sheet_api;

create table sheet_private.template_editorial_revisions (
 id uuid primary key default gen_random_uuid(), version_id uuid not null references sheet_private.template_versions(id) on delete cascade,
 author_id uuid not null references auth.users(id), sequence bigint not null check(sequence>0),
 checksum text not null check(checksum ~ '^[a-f0-9]{64}$'),
 created_at timestamptz not null default now(), unique(version_id,sequence), unique(version_id,id)
);
alter table sheet_private.template_versions add constraint template_head_revision_fk foreign key(id,head_revision_id)
 references sheet_private.template_editorial_revisions(version_id,id) deferrable initially deferred;
create table individualidades_private.template_revision_definitions (
 revision_id uuid primary key references sheet_private.template_editorial_revisions(id) on delete cascade,
 definition jsonb not null check(individualidades_private.valid_template_definition(definition))
);
alter table individualidades_private.template_revision_definitions enable row level security;
alter table individualidades_private.template_revision_definitions force row level security;
create policy template_definition_api on individualidades_private.template_revision_definitions to sheet_api using(public.current_user_access()) with check(public.current_user_access());
revoke all on individualidades_private.template_revision_definitions from public,anon,authenticated,service_role;
grant select,insert,delete on individualidades_private.template_revision_definitions to sheet_api;
create table sheet_private.template_revision_content (
 revision_id uuid not null references sheet_private.template_editorial_revisions(id) on delete cascade,
 instance_id uuid not null, system_id text not null check(system_id='individualidades'), content_type text not null, item_id uuid not null,
 primary key(revision_id,instance_id), foreign key(item_id,system_id,content_type) references content_private.items(id,system_id,content_type)
);
create index template_revision_content_item on sheet_private.template_revision_content(item_id,system_id,content_type);
create table sheet_private.template_authoring_commands (
 actor_id uuid not null references auth.users(id), command_id uuid not null, operation text not null,
 request_hash text not null, result jsonb not null, created_at timestamptz not null default now(), primary key(actor_id,command_id)
);
create table sheet_private.template_authoring_audit (
 id uuid primary key default gen_random_uuid(), actor_id uuid not null references auth.users(id), version_id uuid not null,
 operation text not null, revision_id uuid, checksum text, occurred_at timestamptz not null default now(),
 expires_at timestamptz not null default now()+interval '90 days'
);
create index template_authoring_audit_expiry on sheet_private.template_authoring_audit(expires_at);
alter table sheet_private.template_editorial_revisions enable row level security;
alter table sheet_private.template_editorial_revisions force row level security;
alter table sheet_private.template_revision_content enable row level security;
alter table sheet_private.template_revision_content force row level security;
alter table sheet_private.template_authoring_commands enable row level security;
alter table sheet_private.template_authoring_commands force row level security;
alter table sheet_private.template_authoring_audit enable row level security;
alter table sheet_private.template_authoring_audit force row level security;
-- The API role is non-login and functions below perform authorization before every operation.
create policy editorial_api on sheet_private.template_editorial_revisions to sheet_api using(public.current_user_access()) with check(public.current_user_access());
create policy revision_content_api on sheet_private.template_revision_content to sheet_api using(public.current_user_access()) with check(public.current_user_access());
create policy authoring_receipt_actor on sheet_private.template_authoring_commands to sheet_api using(actor_id=sheet_private.actor_id()) with check(actor_id=sheet_private.actor_id());
create policy authoring_audit_insert on sheet_private.template_authoring_audit for insert to sheet_api with check(actor_id=sheet_private.actor_id());
create policy authoring_audit_operator on sheet_private.template_authoring_audit for select to access_operator using(true);
create policy authoring_audit_cleanup on sheet_private.template_authoring_audit for delete to access_operator using(expires_at<=now());
revoke all on sheet_private.template_editorial_revisions,sheet_private.template_revision_content,sheet_private.template_authoring_commands,sheet_private.template_authoring_audit from public,anon,authenticated,service_role;
grant select,insert,delete on sheet_private.template_editorial_revisions,sheet_private.template_revision_content to sheet_api;
grant select,insert on sheet_private.template_authoring_commands to sheet_api;
grant insert on sheet_private.template_authoring_audit to sheet_api;
grant usage on schema sheet_private to access_operator;
grant select,delete on sheet_private.template_authoring_audit to access_operator;
create policy template_admin_create on sheet_private.templates for insert to sheet_api with check(public.current_user_access() and public.current_user_is_system_admin() and created_by=sheet_private.actor_id());
create policy version_admin_initialize on sheet_private.template_versions for insert to sheet_api with check(public.current_user_access() and public.current_user_is_system_admin() and source_origin='COMPILED_EMPTY_INITIALIZER' and published_at is null);
grant insert on sheet_private.templates to sheet_api;

create function individualidades_private.append_template_revision(target uuid,payload jsonb) returns uuid language plpgsql volatile set search_path='' as $$
declare rid uuid:=gen_random_uuid(); ref jsonb; seq bigint; technique jsonb; begin
 if not individualidades_private.valid_template_definition(payload) then raise exception 'Invalid definition.' using errcode='22023'; end if;
 for ref in select * from jsonb_array_elements(payload->'officialContent') loop
   if not exists(select 1 from content_private.items i where i.id=(ref->>'catalogItemId')::uuid and i.system_id='individualidades' and i.content_type=ref->>'contentType' and i.owner_id is null) then raise exception 'Invalid catalog reference.' using errcode='22023'; end if;
 end loop;
 select coalesce(max(sequence),0)+1 into seq from sheet_private.template_editorial_revisions where version_id=target;
 insert into sheet_private.template_editorial_revisions(id,version_id,author_id,sequence,checksum) values(rid,target,sheet_private.actor_id(),seq,encode(sha256(convert_to(payload::text,'UTF8')),'hex'));
 insert into individualidades_private.template_revision_definitions(revision_id,definition) values(rid,payload);
 insert into sheet_private.template_revision_content(revision_id,instance_id,system_id,content_type,item_id)
 select rid,(e->>'instanceId')::uuid,'individualidades',e->>'contentType',(e->>'catalogItemId')::uuid from jsonb_array_elements(payload->'officialContent')e;
 for technique in select * from jsonb_array_elements(payload->'techniques') loop
 for ref in select * from jsonb_array_elements(technique#>'{construction,modifications}') loop
   if not exists(select 1 from content_private.items i where i.id=(ref->>'catalog_id')::uuid and i.system_id='individualidades' and i.content_type='modification' and i.owner_id is null) then raise exception 'Invalid catalog reference.' using errcode='22023'; end if;
   insert into sheet_private.template_revision_content values(rid,(ref->>'id')::uuid,'individualidades','modification',(ref->>'catalog_id')::uuid);
 end loop;
 end loop;
 update sheet_private.template_versions set head_revision_id=rid,definition_key='individualidades-template-v1' where id=target;
 insert into sheet_private.template_authoring_audit(actor_id,version_id,operation,revision_id,checksum)
 select sheet_private.actor_id(),target,'saved',id,checksum from sheet_private.template_editorial_revisions where id=rid;
 return rid;
end $$;
revoke all on function individualidades_private.append_template_revision(uuid,jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.append_template_revision(uuid,jsonb) to sheet_api;

create function sheet_composition.template_authoring(operation text,template_id uuid,version_id uuid,command_id uuid default null,expected_revision uuid default null,definition jsonb default null,source_revision uuid default null)
returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); v sheet_private.template_versions%rowtype; receipt sheet_private.template_authoring_commands%rowtype;
 payload jsonb; rid uuid; result jsonb; fingerprint text; email text; begin
 if actor is null or not public.current_user_access() or not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into email from app_private.account_access where user_id=actor; perform app_private.lock_email(email);
 perform sheet_private.lock_template(template_id);
 if not public.current_user_access() or not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(operation,template_id,version_id,expected_revision,definition,source_revision)::text,'UTF8')),'hex');
 if command_id is not null then
 select * into receipt from sheet_private.template_authoring_commands c where c.actor_id=actor and c.command_id=template_authoring.command_id;
 if found then if receipt.request_hash<>fingerprint then raise exception 'Command conflict.' using errcode='23505'; end if; return receipt.result; end if;
 end if;
 select * into v from sheet_private.template_versions t where t.id=version_id and t.template_id=template_authoring.template_id and t.system_id='individualidades' for update;
 if not found or not sheet_composition.supports_definition(v.system_id,v.format_version,v.definition_key,v.source_hash) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if operation='READ' then
 select d.definition into payload from individualidades_private.template_revision_definitions d where d.revision_id=v.head_revision_id;
 return jsonb_build_object('versionId',v.id,'revisionId',v.head_revision_id,'definition',coalesce(payload,individualidades_private.empty_template_definition()));
 elsif operation='HISTORY' then
 return coalesce((select jsonb_agg(jsonb_build_object('revisionId',r.id,'sequence',r.sequence,'authorId',r.author_id,'createdAt',r.created_at,'checksum',r.checksum) order by r.sequence desc) from sheet_private.template_editorial_revisions r where r.version_id=v.id),'[]'::jsonb);
 elsif operation='READ_REVISION' then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return jsonb_build_object('revisionId',source_revision,'definition',payload);
 end if;
 if operation='COPY_REVISION' and command_id is not null and v.published_at is not null and v.retired_at is null then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 rid:=gen_random_uuid();
 insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,definition_key,format_version,source_hash,source_version_id,source_origin,draft_command_id)
 values(rid,v.template_id,v.system_id,actor,v.definition_key,v.format_version,v.source_hash,v.id,'EDITORIAL_REVISION',command_id);
 result:=jsonb_build_object('versionId',rid,'revisionId',individualidades_private.append_template_revision(rid,payload));
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,operation,fingerprint,result);
 return result;
 end if;
 if command_id is null or operation not in ('SAVE','RESTORE','DISCARD') or v.published_at is not null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if v.head_revision_id is distinct from expected_revision then raise exception 'Revision conflict.' using errcode='40001'; end if;
 if operation='DISCARD' then
 insert into sheet_private.template_authoring_audit(actor_id,version_id,operation) values(actor,v.id,'discarded');
 -- Break the deferred head link before cascading revision deletion.
 update sheet_private.template_versions set head_revision_id=null where id=v.id;
 delete from sheet_private.template_versions where id=v.id;
 result:=jsonb_build_object('versionId',v.id,'discarded',true);
 else
 payload:=definition;
 if operation='RESTORE' then
 select d.definition into payload from sheet_private.template_editorial_revisions r join individualidades_private.template_revision_definitions d on d.revision_id=r.id where r.id=source_revision and r.version_id=v.id;
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 end if;
 rid:=individualidades_private.append_template_revision(v.id,payload);
 result:=jsonb_build_object('versionId',v.id,'revisionId',rid);
 end if;
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,operation,fingerprint,result);
 return result;
end $$;
revoke all on function sheet_composition.template_authoring(text,uuid,uuid,uuid,uuid,jsonb,uuid) from public,anon,service_role;
grant execute on function sheet_composition.template_authoring(text,uuid,uuid,uuid,uuid,jsonb,uuid) to authenticated;

create policy versions_admin_initialize_update on sheet_private.template_versions for update to sheet_api
 using(public.current_user_access() and public.current_user_is_system_admin() and published_at is null and source_origin='COMPILED_EMPTY_INITIALIZER')
 with check(public.current_user_access() and public.current_user_is_system_admin() and published_at is null and source_origin='COMPILED_EMPTY_INITIALIZER');

create function sheet_composition.create_template(template_name text,author_email text,command_id uuid) returns jsonb
language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); target_author uuid; t uuid:=gen_random_uuid(); v uuid:=gen_random_uuid(); rid uuid;
 normalized text:=app_private.normalize_email(author_email); fingerprint text; prior sheet_private.template_authoring_commands%rowtype; result jsonb; lock_email text; begin
 if actor is null or command_id is null or not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if template_name is null or template_name<>sheet_private.normalize_sheet_name(template_name) or sheet_private.name_length_utf16(template_name) not between 1 and 160 then raise exception 'Invalid name.' using errcode='22023'; end if;
 perform set_config('app.template_author_recovery','enabled',true);
 for lock_email in select distinct e from unnest(array[normalized,(select normalized_email from app_private.account_access where user_id=actor)])e order by e loop perform app_private.lock_email(lock_email); end loop;
 if not public.current_user_access() or not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 perform pg_advisory_xact_lock(hashtextextended(actor::text||command_id::text,725));
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(template_name,normalized)::text,'UTF8')),'hex');
 select * into prior from sheet_private.template_authoring_commands c where c.actor_id=actor and c.command_id=create_template.command_id;
 if found then if prior.operation<>'CREATE' or prior.request_hash<>fingerprint then raise exception 'Command conflict.' using errcode='23505'; end if; return prior.result; end if;
 select a.user_id into target_author from app_private.account_access a join app_private.authorized_emails e on e.normalized_email=a.normalized_email and e.is_active where a.normalized_email=normalized and a.account_state='ACTIVE' and a.can_access_app;
 if target_author is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 insert into sheet_private.templates(id,system_id,author_user_id,name,created_by) values(t,'individualidades',target_author,template_name,actor);
 insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,definition_key,format_version,source_hash,source_origin,draft_command_id)
 values(v,t,'individualidades',target_author,'individualidades-template-v1',1,'8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43','COMPILED_EMPTY_INITIALIZER',command_id);
 rid:=individualidades_private.append_template_revision(v,individualidades_private.empty_template_definition());
 result:=jsonb_build_object('templateId',t,'versionId',v,'revisionId',rid);
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,'CREATE',fingerprint,result);
 return result;
end $$;
revoke all on function sheet_composition.create_template(text,text,uuid) from public,anon,service_role;
grant execute on function sheet_composition.create_template(text,text,uuid) to authenticated;

create function sheet_composition.publish_template_revision(template_id uuid,version_id uuid,expected_revision uuid) returns jsonb
language plpgsql volatile security definer set search_path='' as $$
declare v sheet_private.template_versions%rowtype; actor_email text; begin
 if not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=sheet_private.actor_id();
 perform app_private.lock_email(actor_email);
 perform sheet_private.lock_template(template_id);
 select * into v from sheet_private.template_versions t where t.id=version_id and t.template_id=publish_template_revision.template_id;
 if not found or v.head_revision_id is distinct from expected_revision or expected_revision is null then raise exception 'Revision conflict.' using errcode='40001'; end if;
 perform set_config('app.template_publish_head',expected_revision::text,true);
 return sheet_composition.publish_template_draft(template_id,version_id);
end $$;
revoke all on function sheet_composition.publish_template_revision(uuid,uuid,uuid) from public,anon,service_role;
grant execute on function sheet_composition.publish_template_revision(uuid,uuid,uuid) to authenticated;

-- Module materialization runs after the Core has created the Sheet and its first Owner.
create function individualidades_private.materialize_template() returns trigger language plpgsql set search_path='' as $$
declare payload jsonb; entry jsonb; k text; tab text; defaults jsonb; values_data jsonb; begin
 select d.definition into payload from sheet_private.sheets s join sheet_private.template_versions v on v.id=s.template_version_id
 join individualidades_private.template_revision_definitions d on d.revision_id=v.head_revision_id where s.id=new.sheet_id;
 if payload is null then return new; end if;
 if not individualidades_private.valid_template_definition(payload) then raise exception 'Invalid definition.' using errcode='22023'; end if;
 values_data:=individualidades_private.read_character(new.sheet_id)->'values';
 values_data:=values_data||(payload->'values')||jsonb_build_object('sheet_id',new.sheet_id,'character_name',new.character_name,'calculation_formulas','[]'::jsonb);
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,values_data)).*;
 foreach k in array array['skills','qualities','defects','equipment','techniques','talents','chosenAbilities','trainingEntries','damageDefenses'] loop
 tab:=case k when 'skills' then 'skill_entries' when 'chosenAbilities' then 'chosen_abilities' when 'trainingEntries' then 'training_entries' when 'damageDefenses' then 'damage_defenses' else k end;
 select coalesce(jsonb_object_agg(a.attname,''::text),'{}'::jsonb) into defaults from pg_catalog.pg_attribute a join pg_catalog.pg_type t on t.oid=a.atttypid where a.attrelid=to_regclass('individualidades_private.'||tab) and a.attnotnull and t.typcategory='S' and a.attnum>0 and not a.attisdropped;
 for entry in select * from jsonb_array_elements(payload->k) loop
 -- Only omit top-level SQL NULL fields; nested module JSON must keep its exact schema.
 select coalesce(jsonb_object_agg(field.key,field.value) filter(where field.value<>'null'::jsonb),'{}'::jsonb) into entry from jsonb_each(entry) field;
 entry:=defaults||entry||jsonb_build_object('sheet_id',new.sheet_id,'created_at',now(),'remaining_uses',null);
 execute format('insert into individualidades_private.%I select (jsonb_populate_record(null::individualidades_private.%I,$1)).*',tab,tab) using entry;
 end loop;
 end loop;
 for entry in select * from jsonb_array_elements(payload->'officialContent') loop
 if not exists(select 1 from content_private.items i where i.id=(entry->>'catalogItemId')::uuid and i.owner_id is null and i.system_id='individualidades' and i.content_type=entry->>'contentType') then raise exception 'Invalid catalog reference.' using errcode='22023'; end if;
 insert into content_private.sheet_content(sheet_id,system_id,instance_id,content_type,official_item_id)
 values(new.sheet_id,'individualidades',(entry->>'instanceId')::uuid,entry->>'contentType',(entry->>'catalogItemId')::uuid);
 if entry->>'contentType' in ('variant','personality') then
 execute format('update individualidades_private.character_sheets set %I=(select definition->>''name'' from content_private.items where id=$1) where sheet_id=$2',entry->>'contentType') using (entry->>'catalogItemId')::uuid,new.sheet_id;
 end if;
 end loop;
 return new;
end $$;
revoke all on function individualidades_private.materialize_template() from public,anon,authenticated,service_role;
create trigger materialize_authored_template after insert on individualidades_private.initial_characters for each row execute function individualidades_private.materialize_template();

create function public.template_authoring(operation text,template_id uuid,version_id uuid,command_id uuid default null,expected_revision uuid default null,definition jsonb default null,source_revision uuid default null) returns jsonb language sql volatile security invoker set search_path='' as $$ select sheet_composition.template_authoring(operation,template_id,version_id,command_id,expected_revision,definition,source_revision); $$;
create function public.create_template(template_name text,author_email text,command_id uuid) returns jsonb language sql volatile security invoker set search_path='' as $$ select sheet_composition.create_template(template_name,author_email,command_id); $$;
create function public.publish_template_revision(template_id uuid,version_id uuid,expected_revision uuid) returns jsonb language sql volatile security invoker set search_path='' as $$ select sheet_composition.publish_template_revision(template_id,version_id,expected_revision); $$;
revoke all on function public.template_authoring(text,uuid,uuid,uuid,uuid,jsonb,uuid),public.create_template(text,text,uuid),public.publish_template_revision(uuid,uuid,uuid) from public,anon,service_role;
grant execute on function public.template_authoring(text,uuid,uuid,uuid,uuid,jsonb,uuid),public.create_template(text,text,uuid),public.publish_template_revision(uuid,uuid,uuid) to authenticated;
revoke create on schema sheet_composition from sheet_api;
