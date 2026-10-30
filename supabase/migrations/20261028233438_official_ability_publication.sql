GRANT CREATE ON SCHEMA individualidades_private TO sheet_api;
SET local check_function_bodies = off;

CREATE TABLE "content_private"."publication_commands" (
  "command_id"           uuid                     NOT NULL,
  "content_id"           uuid                     NOT NULL,
  "author_id"            uuid                     NOT NULL,
  "previous_version"     integer                  NOT NULL,
  "published_version"    integer                  NOT NULL,
  "previous_definition"  jsonb                    NOT NULL,
  "published_definition" jsonb                    NOT NULL,
  "published_at"         timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "publication_commands_check" CHECK ((published_version = (previous_version + 1))),
  CONSTRAINT "publication_commands_content_id_published_version_key" UNIQUE (content_id, published_version),
  CONSTRAINT "publication_commands_pkey" PRIMARY KEY (command_id),
  CONSTRAINT "publication_commands_previous_definition_check"
    CHECK (((jsonb_typeof(previous_definition) = 'object'::text) AND (octet_length((previous_definition)::text) <= 80000))),
  CONSTRAINT "publication_commands_previous_version_check" CHECK ((previous_version > 0)),
  CONSTRAINT "publication_commands_published_definition_check"
    CHECK (((jsonb_typeof(published_definition) = 'object'::text) AND (octet_length((published_definition)::text) <= 80000)))
);

ALTER TABLE "content_private"."publication_commands"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "content_private"."publication_commands"
  FORCE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION individualidades_private.create_content (
  target  uuid,
  command uuid,
  kind    text,
  value   jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare item content_private.items%rowtype; actor uuid:=sheet_private.actor_id(); actor_email text;
begin
 if command is null or not sheet_private.can_edit_sheet(target) or not exists(select 1 from sheet_private.sheets where id=target and system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 if kind='basic_ability' or not individualidades_private.validate_content(kind,value) then raise exception 'Invalid content.' using errcode='22023'; end if;
 insert into content_private.items(id,system_id,content_type,owner_id,definition) values(command,'individualidades',kind,actor,value) on conflict do nothing;
 select * into item from content_private.items where id=command;
 if not found or item.owner_id is distinct from actor or item.content_type<>kind or item.definition<>value then raise exception 'Command conflict.' using errcode='23505'; end if;
 return jsonb_build_object('id',item.id,'system_id',item.system_id,'content_type',item.content_type,'origin','CUSTOM','version',item.version,'definition',item.definition);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.list_official_abilities()
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
 if not public.current_user_is_system_admin() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin','OFFICIAL','version',version,'definition',definition) order by content_type,definition->>'specialization',(definition->>'minimum_level')::integer,definition->>'name') from content_private.items where system_id='individualidades' and owner_id is null and content_type in ('basic_ability','ability')),'[]'::jsonb);
end $function$;

ALTER FUNCTION "individualidades_private"."list_official_abilities"() OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION individualidades_private.publish_official_ability (
  target   uuid,
  expected integer,
  command  uuid,
  value    jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
end $function$;

ALTER FUNCTION "individualidades_private"."publish_official_ability"(uuid, integer, uuid, jsonb) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION individualidades_private.read_catalog (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from sheet_private.sheets where id=target and system_id='individualidades') then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 return coalesce((select jsonb_agg(jsonb_build_object('id',id,'system_id',system_id,'content_type',content_type,'origin',case when owner_id is null then 'OFFICIAL' else 'CUSTOM' end,'version',version,'definition',definition) order by definition->>'name') from content_private.items where system_id='individualidades' and content_type<>'basic_ability'),'[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.read_catalog_sheet (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare result jsonb; binding record; definition jsonb; kind text; collection text; records jsonb;
begin
 result:=individualidades_private.read_character(target);
 result:=result||jsonb_build_object('content','[]'::jsonb,'basic_abilities',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'system_id',i.system_id,'content_type',i.content_type,'origin','OFFICIAL','version',i.version,'definition',i.definition) order by (i.definition->>'minimum_level')::integer) from content_private.items i where i.system_id='individualidades' and i.owner_id is null and i.content_type='basic_ability'),'[]'::jsonb));
 for binding in select b.*,coalesce(i.definition,b.definition_snapshot) as resolved_definition,coalesce(i.version,b.version_snapshot) as resolved_version from content_private.sheet_content b left join content_private.items i on i.id=b.official_item_id where b.sheet_id=target loop
  definition:=binding.resolved_definition; kind:=binding.content_type;
  collection:=case kind when 'talent' then 'talents' when 'ability' then 'chosen_abilities' when 'equipment' then 'equipment' when 'condition' then 'conditions' when 'training' then 'training_entries' else null end;
  if collection is not null and not exists(select 1 from jsonb_array_elements(result->collection) r where r->>'id'=binding.instance_id::text) then continue; end if;
  result:=jsonb_set(result,'{content}',(result->'content')||jsonb_build_array(jsonb_build_object('instance_id',binding.instance_id,'content_type',kind,'origin',case when binding.official_item_id is null then 'CUSTOM' else 'OFFICIAL' end,'version',binding.resolved_version,'definition',definition)));
  if binding.official_item_id is null then continue; end if;
  if kind in ('variant','personality') then result:=jsonb_set(result,array['values',kind],definition->'name');
  else
   select jsonb_agg(case when r->>'id'=binding.instance_id::text then r||jsonb_build_object('name',definition->>'name')||case when kind in ('talent','ability') then jsonb_build_object('description',definition->>'description','source',definition->>'reference') when kind='condition' then jsonb_build_object('effect',definition->>'description') else '{}'::jsonb end else r end) into records from jsonb_array_elements(result->collection) r;
   result:=jsonb_set(result,array[collection],records);
  end if;
 end loop;
 return result;
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.validate_content (
  kind  text,
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
declare k text; v jsonb;
begin
 if kind not in ('variant','personality','talent','ability','equipment','condition','training','basic_ability') or value is null or jsonb_typeof(value)<>'object' or octet_length(value::text)>80000 then return false; end if;
 if (select count(*) from jsonb_object_keys(value)) not between 12 and 13 or not value ?& array['name','repeatable','description','category','requirements','reference','minimum_level','specialization','focus','weight','cost','details'] then return false; end if;
 -- Twelve required fields. No unknown properties accepted.
 for k,v in select * from jsonb_each(value) loop
  if k=any(array['name','description','category','requirements','reference']) then
   if jsonb_typeof(v)<>'string' then return false; end if;
   if length(value->>k)>(case k when 'description' then 20000 when 'requirements' then 4000 when 'reference' then 1000 else 160 end) then return false; end if;
  elsif k='repeatable' then if jsonb_typeof(v)<>'boolean' then return false; end if;
  elsif k='default_quantity' then if jsonb_typeof(v)<>'number' or (v::text)::numeric not between 0 and 2147483647 or trunc((v::text)::numeric)<>(v::text)::numeric then return false; end if;
  elsif k='minimum_level' then if jsonb_typeof(v)<>'number' or (v::text)::numeric not between 1 and 12 or trunc((v::text)::numeric)<>(v::text)::numeric then return false; end if;
  elsif k='specialization' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or value->>k not in ('ofensiva','tatica','suporte')) then return false; end if;
  elsif k='focus' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or value->>k not in ('vanguarda','duelista','artilheiro','atirador','escaramucador','controlador','guardiao','amparador','estrategista')) then return false; end if;
  elsif k in ('weight','cost') then if v<>'null'::jsonb and (jsonb_typeof(v)<>'number' or (v::text)::numeric<0 or (v::text)::numeric>(case when k='weight' then 1000000 else 2147483647 end) or (k='cost' and trunc((v::text)::numeric)<>(v::text)::numeric)) then return false; end if;
  elsif k='details' then
   if jsonb_typeof(v)<>'object' or exists(select 1 from jsonb_each(v) d where d.key<>all(array['activation','frequency','range','duration','resource','resistance','ending','severity','trait','passives','ability','price','state','repetition']) or jsonb_typeof(d.value)<>'string' or length(d.value#>>'{}')>4000) then return false; end if;
  else return false;
  end if;
 end loop;
 return length(btrim(value->>'name'))>0 and value->>'name'=sheet_private.normalize_sheet_name(value->>'name') and sheet_private.name_length_utf16(value->>'name')<=160 and length(btrim(value->>'description'))>0;
exception when others then return false;
end $function$;

CREATE OR REPLACE FUNCTION public.list_individualidades_official_abilities()
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select individualidades_private.list_official_abilities(); $function$;

REVOKE ALL ON FUNCTION "public"."list_individualidades_official_abilities"() FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.publish_individualidades_official_ability (
  content_id       uuid,
  expected_version integer,
  command_id       uuid,
  definition       jsonb
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select individualidades_private.publish_official_ability(content_id,expected_version,command_id,definition); $function$;

REVOKE ALL ON FUNCTION "public"."publish_individualidades_official_ability"(uuid, integer, uuid, jsonb) FROM PUBLIC, "anon", "service_role";

ALTER TABLE "content_private"."publication_commands"
  ADD CONSTRAINT "publication_commands_author_id_fkey" FOREIGN KEY (author_id) REFERENCES auth.users(id);

ALTER TABLE "content_private"."publication_commands"
  ADD CONSTRAINT "publication_commands_content_id_fkey" FOREIGN KEY (content_id) REFERENCES content_private.items(id);

CREATE INDEX publication_commands_author_idx ON content_private.publication_commands USING btree (author_id);

CREATE POLICY "official_catalog_admin_update" ON "content_private"."items"
  FOR UPDATE
  TO "sheet_api"
  USING (((owner_id IS NULL) AND public.current_user_is_system_admin()))
  WITH CHECK (((owner_id IS NULL) AND public.current_user_is_system_admin()));

CREATE POLICY "publications_admin_insert" ON "content_private"."publication_commands"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((public.current_user_is_system_admin() AND (author_id = ( SELECT sheet_private.actor_id() AS actor_id))));

CREATE POLICY "publications_admin_read" ON "content_private"."publication_commands"
  FOR SELECT
  TO "sheet_api"
  USING (public.current_user_is_system_admin());

REVOKE ALL ON FUNCTION "individualidades_private"."list_official_abilities"() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."list_official_abilities"() TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."list_official_abilities"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."list_official_abilities"() TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."publish_official_ability"(uuid, integer, uuid, jsonb) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."publish_official_ability"(uuid, integer, uuid, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."publish_official_ability"(uuid, integer, uuid, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."publish_official_ability"(uuid, integer, uuid, jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "public"."current_user_is_system_admin"() FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."current_user_is_system_admin"() TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."list_individualidades_official_abilities"() TO "authenticated";

REVOKE ALL ON FUNCTION "public"."list_individualidades_official_abilities"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."list_individualidades_official_abilities"() TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_individualidades_official_ability"(uuid, integer, uuid, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."publish_individualidades_official_ability"(uuid, integer, uuid, jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_individualidades_official_ability"(uuid, integer, uuid, jsonb) TO "postgres";

REVOKE ALL ("definition") ON TABLE "content_private"."items" FROM "sheet_api";

GRANT UPDATE ("definition") ON TABLE "content_private"."items" TO "sheet_api";

REVOKE ALL ("updated_at") ON TABLE "content_private"."items" FROM "sheet_api";

GRANT UPDATE ("updated_at") ON TABLE "content_private"."items" TO "sheet_api";

REVOKE ALL ("version") ON TABLE "content_private"."items" FROM "sheet_api";

GRANT UPDATE ("version") ON TABLE "content_private"."items" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "content_private"."publication_commands" TO "sheet_api";

REVOKE CREATE ON SCHEMA individualidades_private FROM sheet_api;
-- RQ008 basic ability seed
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('1d1e9a5b-85aa-4f81-afa2-63006a2e1bf8','individualidades','basic_ability',1,'{"name":"Fundamentos Ofensivos","repeatable":false,"default_quantity":1,"description":"+1 nos ataques e +2 em testes de controle compatíveis; alternativas dependem da Base.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 28 · resumo aprovado do Penpot","minimum_level":1,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',28);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('7729bab2-800d-4147-ada2-331b263aed58','individualidades','basic_ability',1,'{"name":"Regularidade Ofensiva","repeatable":false,"default_quantity":1,"description":"Escolha Sustentação, Regularidade ou Leitura.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 28 · resumo aprovado do Penpot","minimum_level":3,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',28);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('e3085907-4e8f-4eef-a3cf-6d9d5fc161ef','individualidades','basic_ability',1,'{"name":"Foco Ofensivo","repeatable":false,"default_quantity":1,"description":"Uma vez por turno: +1 ataque, +1 CD ou +3 em perícia de execução.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 28 · resumo aprovado do Penpot","minimum_level":5,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',28);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('88f62c39-4479-4b4a-a693-68aded26b414','individualidades','basic_ability',1,'{"name":"Fluxo Ofensivo","repeatable":false,"default_quantity":1,"description":"Reduza 1 PI de um uso compatível, respeitando os pisos de Eficiência.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 28 · resumo aprovado do Penpot","minimum_level":7,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',28);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('c90c6001-25eb-4058-a8ff-277dbdb58616','individualidades','basic_ability',1,'{"name":"Execução Rápida","repeatable":false,"default_quantity":1,"description":"Ação bônus em aplicação compatível; custo adicional de 2 PI e recarga de 3 turnos.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 28 · resumo aprovado do Penpot","minimum_level":9,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',28);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('e5bc6d23-a4c6-4269-ad43-cda98d7d9054','individualidades','basic_ability',1,'{"name":"Maestria Ofensiva","repeatable":false,"default_quantity":1,"description":"Uma vez por combate, escolha um benefício para uma execução da Individualidade.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 29 · resumo aprovado do Penpot","minimum_level":12,"specialization":"ofensiva","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',29);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('d16aabf7-6a27-4562-a7ca-0b0581be518b','individualidades','basic_ability',1,'{"name":"Fundamentos Táticos","repeatable":false,"default_quantity":1,"description":"+1 nos ataques e +1 em duas perícias compatíveis; a Base pode alterar uma alternativa.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 35 · resumo aprovado do Penpot","minimum_level":1,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',35);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('11c54e96-6a30-4703-a219-20e68a0ca9b9','individualidades','basic_ability',1,'{"name":"Estabilidade Tática","repeatable":false,"default_quantity":1,"description":"Escolha Estabilidade ou Precisão.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 35 · resumo aprovado do Penpot","minimum_level":3,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',35);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('999f7744-4f78-4895-aa8e-e69757c8eb6e','individualidades','basic_ability',1,'{"name":"Aptidões Táticas","repeatable":false,"default_quantity":1,"description":"Os bônus nas duas perícias escolhidas passam de +1 para +3 nas aplicações compatíveis.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 35 · resumo aprovado do Penpot","minimum_level":5,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',35);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('484abe7b-c896-4a56-ab28-0f6a313f9c13','individualidades','basic_ability',1,'{"name":"Defesa Tática","repeatable":false,"default_quantity":1,"description":"Reação de 2 PI: escolha Proteção, Evasão ou Antecipação.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 35 · resumo aprovado do Penpot","minimum_level":7,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',35);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('b3f5ced3-5ca4-4340-a17e-0914485403c0','individualidades','basic_ability',1,'{"name":"Persistência Tática","repeatable":false,"default_quantity":1,"description":"Uma vez por combate, repita com +2 teste pertinente que falhou, usando o melhor resultado.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 35 · resumo aprovado do Penpot","minimum_level":9,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',35);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('39d42421-c41d-4c6a-ac0a-10a9f8c64553','individualidades','basic_ability',1,'{"name":"Execução Tática","repeatable":false,"default_quantity":1,"description":"Uma vez por combate, por 3 rodadas, vantagem e +2 em ação pertinente uma vez por rodada.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 36 · resumo aprovado do Penpot","minimum_level":12,"specialization":"tatica","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',36);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('0a8ae827-a25a-4d1f-a3bb-decca1f6daa8','individualidades','basic_ability',1,'{"name":"Fundamentos de Suporte","repeatable":false,"default_quantity":1,"description":"+2 em Medicina e Tática ao prestar auxílio possível; beneficiar aliado prepara bônus relacionado.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 42 · resumo aprovado do Penpot","minimum_level":1,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',42);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('4e0dc27a-2b04-4cc0-a911-b31d335f7aee','individualidades','basic_ability',1,'{"name":"Sustentação Estável","repeatable":false,"default_quantity":1,"description":"Escolha Concentração, Regularidade ou Acompanhamento.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 42 · resumo aprovado do Penpot","minimum_level":3,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',42);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('28bc640d-7cd3-4135-a9d8-55e11dd2bb71','individualidades','basic_ability',1,'{"name":"Intervenção Precisa","repeatable":false,"default_quantity":1,"description":"Uma vez por turno, amplie cura/Barreira ou bônus no próximo teste relacionado.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 42 · resumo aprovado do Penpot","minimum_level":5,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',42);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('8dce2764-b78b-4914-abd0-018a73dbd304','individualidades','basic_ability',1,'{"name":"Fluxo de Apoio","repeatable":false,"default_quantity":1,"description":"Reduza 1 PI em aplicação que proteja ou beneficie um aliado.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 42 · resumo aprovado do Penpot","minimum_level":7,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',42);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('e41f8cc8-1f79-4d55-a8fe-d80f29a077ff','individualidades','basic_ability',1,'{"name":"Intervenção Rápida","repeatable":false,"default_quantity":1,"description":"Ação bônus em aplicação compatível; custo adicional de 2 PI e recarga de 3 turnos.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 43 · resumo aprovado do Penpot","minimum_level":9,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',43);
insert into content_private.items(id,system_id,content_type,version,definition,source_hash,source_page) values('27339568-d04f-44f0-a768-0efebc8355ee','individualidades','basic_ability',1,'{"name":"Maestria de Suporte","repeatable":false,"default_quantity":1,"description":"Uma vez por combate, escolha uma melhoria para uma execução de apoio.","category":"Habilidade básica","requirements":"","reference":"Individualidades · edição 28/10/2026 · p. 43 · resumo aprovado do Penpot","minimum_level":12,"specialization":"suporte","focus":null,"weight":null,"cost":null,"details":{}}'::jsonb,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',43);
