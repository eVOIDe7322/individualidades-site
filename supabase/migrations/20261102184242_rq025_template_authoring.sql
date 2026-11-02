SET local check_function_bodies = off;
GRANT CREATE ON SCHEMA sheet_composition TO sheet_api;

ALTER TABLE "sheet_private"."template_versions"
  DROP CONSTRAINT "template_versions_check1";

CREATE EXTENSION "pg_jsonschema" SCHEMA "extensions";

CREATE TABLE "individualidades_private"."template_revision_definitions" (
  "revision_id" uuid  NOT NULL,
  "definition"  jsonb NOT NULL,
  CONSTRAINT "template_revision_definitions_pkey" PRIMARY KEY (revision_id)
);

ALTER TABLE "individualidades_private"."template_revision_definitions"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."template_revision_definitions"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_authoring_audit" (
  "id"          uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "actor_id"    uuid                     NOT NULL,
  "version_id"  uuid                     NOT NULL,
  "operation"   text                     NOT NULL,
  "revision_id" uuid,
  "checksum"    text,
  "occurred_at" timestamp with time zone NOT NULL DEFAULT now(),
  "expires_at"  timestamp with time zone NOT NULL DEFAULT (now() + '90 days'::interval),
  CONSTRAINT "template_authoring_audit_pkey" PRIMARY KEY (id)
);

ALTER TABLE "sheet_private"."template_authoring_audit"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_authoring_audit"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_authoring_commands" (
  "actor_id"     uuid                     NOT NULL,
  "command_id"   uuid                     NOT NULL,
  "operation"    text                     NOT NULL,
  "request_hash" text                     NOT NULL,
  "result"       jsonb                    NOT NULL,
  "created_at"   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "template_authoring_commands_pkey" PRIMARY KEY (actor_id, command_id)
);

ALTER TABLE "sheet_private"."template_authoring_commands"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_authoring_commands"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_editorial_revisions" (
  "id"         uuid                     NOT NULL DEFAULT gen_random_uuid(),
  "version_id" uuid                     NOT NULL,
  "author_id"  uuid                     NOT NULL,
  "sequence"   bigint                   NOT NULL,
  "checksum"   text                     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "template_editorial_revisions_checksum_check" CHECK ((checksum ~ '^[a-f0-9]{64}$'::text)),
  CONSTRAINT "template_editorial_revisions_pkey" PRIMARY KEY (id),
  CONSTRAINT "template_editorial_revisions_sequence_check" CHECK ((sequence > 0)),
  CONSTRAINT "template_editorial_revisions_version_id_id_key" UNIQUE (version_id, id),
  CONSTRAINT "template_editorial_revisions_version_id_sequence_key" UNIQUE (version_id, SEQUENCE)
);

ALTER TABLE "sheet_private"."template_editorial_revisions"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_editorial_revisions"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."template_revision_content" (
  "revision_id"  uuid NOT NULL,
  "instance_id"  uuid NOT NULL,
  "system_id"    text NOT NULL,
  "content_type" text NOT NULL,
  "item_id"      uuid NOT NULL,
  CONSTRAINT "template_revision_content_pkey" PRIMARY KEY (revision_id, instance_id),
  CONSTRAINT "template_revision_content_system_id_check" CHECK ((system_id = 'individualidades'::text))
);

ALTER TABLE "sheet_private"."template_revision_content"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_revision_content"
  FORCE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."template_versions"
  ADD COLUMN "source_origin" text NOT NULL DEFAULT 'PUBLISHED_VERSION'::text;

ALTER TABLE "sheet_private"."template_versions"
  ADD COLUMN "head_revision_id" uuid;

ALTER TABLE "sheet_private"."templates"
  ADD COLUMN "created_by" uuid;

CREATE OR REPLACE FUNCTION app_private.purge_expired_access_audit()
  RETURNS bigint
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare removed bigint;
begin
  delete from sheet_private.template_authoring_audit where expires_at <= now();
  delete from app_private.access_audit_events where expires_at <= now();
  get diagnostics removed = row_count;
  return removed;
end;
$function$;

CREATE OR REPLACE FUNCTION individualidades_private.append_template_revision (
  target  uuid,
  payload jsonb
)
  RETURNS uuid
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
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
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.empty_template_definition()
  RETURNS jsonb
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ select '{"schemaVersion":1,"rulesetSourceHash":"1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57","values":{"campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"individuality_maximum":null,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"personality_relationship":null,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_skill":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0},"skills":[],"officialContent":[],"qualities":[],"defects":[],"equipment":[],"techniques":[],"talents":[],"chosenAbilities":[],"trainingEntries":[],"damageDefenses":[]}'::jsonb; $function$;

CREATE OR REPLACE FUNCTION individualidades_private.materialize_template()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  SET search_path TO ''
  AS $function$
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
 entry:=defaults||jsonb_strip_nulls(entry)||jsonb_build_object('sheet_id',new.sheet_id,'created_at',now(),'remaining_uses',null);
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
end $function$;

CREATE OR REPLACE FUNCTION individualidades_private.template_definition_schema()
  RETURNS json
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ select '{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","properties":{"schemaVersion":{"type":"number","const":1},"rulesetSourceHash":{"type":"string","pattern":"^[a-f0-9]{64}$"},"values":{"type":"object","properties":{"campaign":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"experience":{"type":"integer","minimum":0,"maximum":9007199254740991},"strength":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"speed":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"intelligence":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"charisma":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"constitution":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"technique":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"power":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"training_points_received":{"type":"integer","minimum":0,"maximum":2147483647},"individuality_maximum":{"anyOf":[{"type":"integer","minimum":0,"maximum":2147483647},{"type":"null"}]},"bonus_passive_defense":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"bonus_movement":{"type":"number","minimum":-9007199254740991,"maximum":9007199254740991},"bonus_dodge":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"bonus_block":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"bonus_health":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"bonus_stamina":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"specialization":{"anyOf":[{"type":"string","enum":["ofensiva","tatica","suporte"]},{"type":"null"}]},"focus":{"anyOf":[{"type":"string","enum":["vanguarda","duelista","artilheiro","atirador","escaramucador","controlador","guardiao","amparador","estrategista"]},{"type":"null"}]},"personality_relationship":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"concept":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"limits":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"source":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"recovery":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"conversion":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"attack_skill":{"anyOf":[{"type":"string","enum":["acrobatics","athletics","performance","diplomacy","deception","dodge","fortitude","stealth","history","initiative","inspiration","intimidation","investigation","fight","medicine","perception","prediction","provocation","reflex","survival","tactics","technology","will"]},{"type":"null"}]},"attack_attribute":{"anyOf":[{"type":"string","enum":["strength","speed","intelligence","charisma","constitution","technique","power"]},{"type":"null"}]},"dc_attribute":{"anyOf":[{"type":"string","enum":["strength","speed","intelligence","charisma","constitution","technique","power"]},{"type":"null"}]},"attack_bonus":{"type":"integer","minimum":-2147483648,"maximum":2147483647},"dc_bonus":{"type":"integer","minimum":-2147483648,"maximum":2147483647}},"required":["campaign","experience","strength","speed","intelligence","charisma","constitution","technique","power","training_points_received","individuality_maximum","bonus_passive_defense","bonus_movement","bonus_dodge","bonus_block","bonus_health","bonus_stamina","specialization","focus","personality_relationship","concept","limits","source","recovery","conversion","attack_skill","attack_attribute","dc_attribute","attack_bonus","dc_bonus"],"additionalProperties":false},"skills":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","enum":["acrobatics","athletics","performance","diplomacy","deception","dodge","fortitude","stealth","history","initiative","inspiration","intimidation","investigation","fight","medicine","perception","prediction","provocation","reflex","survival","tactics","technology","will"]},"trained":{"type":"boolean"},"others":{"type":"integer","minimum":-2147483648,"maximum":2147483647}},"required":["id","trained","others"],"additionalProperties":false}},"officialContent":{"type":"array","items":{"type":"object","properties":{"contentType":{"type":"string","enum":["variant","personality","talent","ability","equipment","training"]},"catalogItemId":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"instanceId":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"}},"required":["contentType","catalogItemId","instanceId"],"additionalProperties":false}},"qualities":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"applications":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"grade":{"type":"string","maxLength":32}},"required":["id","name","description","grade"],"additionalProperties":false}},"defects":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"trigger":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"grade":{"type":"string","maxLength":32}},"required":["id","name","description","grade"],"additionalProperties":false}},"equipment":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"name":{"type":"string","minLength":1,"maxLength":160},"quantity":{"type":"integer","minimum":0,"maximum":2147483647},"weight":{"anyOf":[{"type":"number","minimum":0,"maximum":9007199254740991},{"type":"null"}]},"status":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"notes":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]}},"required":["id","name","quantity","weight","status","notes"],"additionalProperties":false}},"techniques":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"configuration":{"default":null,"anyOf":[{"type":"object","properties":{"version":{"type":"number","const":1},"range_mode":{"anyOf":[{"type":"string","enum":["distance","body","personal","touch","attack","manual"]},{"type":"null"}]},"resolution":{"anyOf":[{"type":"string","enum":["attack","resistance","none","manual"]},{"type":"null"}]},"target_kind":{"anyOf":[{"type":"string","enum":["self","creature","ally","position","area","object","manual"]},{"type":"null"}]},"duration_kind":{"anyOf":[{"type":"string","enum":["instant","lasting","sustained","concentrated","permanent","manual"]},{"type":"null"}]},"payment_kind":{"anyOf":[{"type":"string","enum":["consumption","reserve","continuous","manual"]},{"type":"null"}]},"application":{"anyOf":[{"type":"string","enum":["damage","barrier","rd","support","movement","control","healing","structure","manual"]},{"type":"null"}]},"equivalent":{"anyOf":[{"type":"string","enum":["disparo","barreira","reforco","suporte","mobilidade","cura","controle","criacao"]},{"type":"null"}]},"passive_mode":{"anyOf":[{"type":"string","enum":["natural","reserve","conditional","reactive","automatic"]},{"type":"null"}]},"reserve_active":{"default":false,"type":"boolean"},"area_form":{"anyOf":[{"type":"string","enum":["Raio","Linha","Cone"]},{"type":"null"}]},"damage_type":{"type":"string","maxLength":160},"movement_mode":{"type":"string","maxLength":1000},"benefit_test":{"type":"string","maxLength":1000},"control_direction":{"anyOf":[{"type":"string","enum":["push","pull","both","manual"]},{"type":"null"}]},"reaction_count":{"type":"integer","minimum":1,"maximum":3},"frequency":{"type":"string","maxLength":1000},"maintenance_interval":{"type":"string","maxLength":1000},"attack_item_id":{"anyOf":[{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},{"type":"null"}]},"attack_name":{"type":"string","maxLength":160},"attack_damage":{"type":"string","maxLength":1000},"attack_source":{"type":"string","maxLength":1000},"cost_mode":{"type":"string","enum":["standard","manual"]},"efficiency":{"type":"integer","minimum":0,"maximum":32},"efficiency_source":{"type":"string","maxLength":1000},"manual_potent_cost":{"anyOf":[{"type":"integer","minimum":0,"maximum":2147483647},{"type":"null"}]},"manual_extreme_cost":{"anyOf":[{"type":"integer","minimum":0,"maximum":2147483647},{"type":"null"}]},"manual_result":{"type":"string","maxLength":4000},"manual_potent_result":{"type":"string","maxLength":4000},"manual_extreme_result":{"type":"string","maxLength":4000},"manual_reason":{"type":"string","maxLength":1000},"extreme_consequence":{"default":"","type":"string","maxLength":1000},"review_fields":{"maxItems":8,"type":"array","items":{"type":"string","enum":["range_mode","resolution","target_kind","duration_kind","payment_kind","application","attack","modifications"]}}},"required":["version","range_mode","resolution","target_kind","duration_kind","payment_kind","application","equivalent","passive_mode","area_form","damage_type","movement_mode","benefit_test","control_direction","reaction_count","frequency","maintenance_interval","attack_item_id","attack_name","attack_damage","attack_source","cost_mode","efficiency","efficiency_source","manual_potent_cost","manual_extreme_cost","manual_result","manual_potent_result","manual_extreme_result","manual_reason","review_fields"],"additionalProperties":false},{"type":"null"}]},"construction":{"default":null,"anyOf":[{"type":"object","properties":{"version":{"type":"number","const":1},"extras":{"maxItems":32,"type":"array","items":{"type":"object","properties":{"kind":{"type":"string","enum":["limitation","improvement"]},"source":{"type":"string","minLength":1,"maxLength":1000},"spaces":{"type":"integer","minimum":1,"maximum":1000},"limitation_type":{"type":"string","enum":["recarga","preparacao","imobilidade","membro","concentracao","autodano","pe","pi","ambiente","pessoal","alvo","exposicao","perda"]}},"required":["kind","source","spaces"],"additionalProperties":false}},"modifications":{"maxItems":32,"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"catalog_id":{"anyOf":[{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},{"type":"null"}]},"origin":{"type":"string","enum":["OFFICIAL","CUSTOM"]},"version":{"type":"integer","exclusiveMinimum":0,"maximum":2147483647},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"type":"string","minLength":1,"maxLength":20000},"category":{"type":"string","enum":["Menor","Maior","Excepcional"]},"cost":{"type":"integer","minimum":1,"maximum":3},"quality_id":{"anyOf":[{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},{"type":"null"}]},"discount":{"type":"integer","minimum":0,"maximum":3},"quality_reason":{"type":"string","maxLength":1000},"config":{"type":"object","properties":{"forms":{"maxItems":2,"type":"array","items":{"type":"string","enum":["Raio","Linha","Cone"]}},"precision":{"anyOf":[{"type":"string","enum":["attack","dc"]},{"type":"null"}]},"effect":{"type":"string","maxLength":4000},"action":{"type":"string","maxLength":1000},"trigger":{"type":"string","maxLength":1000},"timing":{"type":"string","maxLength":1000},"duration":{"type":"string","maxLength":1000},"target":{"type":"string","maxLength":1000}},"required":["forms","precision","effect","action","trigger","timing","duration","target"],"additionalProperties":false}},"required":["id","catalog_id","origin","version","name","description","category","cost","quality_id","discount","quality_reason","config"],"additionalProperties":false}}},"required":["version","extras","modifications"],"additionalProperties":false},{"type":"null"}]},"archetype":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"effect_attribute":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"area":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"targets":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"requirements":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"payment":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"trigger":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"timing":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"closure":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"construction_review":{"default":null,"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"grade":{"type":"string","maxLength":32},"action":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"range":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"duration":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"resistance":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"recharge":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"cost":{"type":"integer","minimum":0,"maximum":2147483647}},"required":["id","name","description","grade","action","range","duration","resistance","recharge","cost"],"additionalProperties":false}},"talents":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"source":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]}},"required":["id","name","description","source"],"additionalProperties":false}},"chosenAbilities":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"name":{"type":"string","minLength":1,"maxLength":160},"description":{"anyOf":[{"type":"string","maxLength":20000},{"type":"null"}]},"source":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]}},"required":["id","name","description","source"],"additionalProperties":false}},"trainingEntries":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"name":{"type":"string","minLength":1,"maxLength":160},"category":{"anyOf":[{"type":"string","maxLength":1000},{"type":"null"}]},"points":{"type":"integer","minimum":0,"maximum":2147483647},"attribute_increase":{"default":null,"anyOf":[{"type":"string","enum":["strength","speed","intelligence","charisma","constitution","technique","power"]},{"type":"null"}]}},"required":["id","name","category","points"],"additionalProperties":false}},"damageDefenses":{"type":"array","items":{"type":"object","properties":{"id":{"type":"string","format":"uuid","pattern":"^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$"},"context":{"type":"string","minLength":1,"maxLength":160},"rd":{"type":"integer","minimum":0,"maximum":2147483647},"resistant":{"type":"boolean"},"immune":{"type":"boolean"}},"required":["id","context","rd","resistant","immune"],"additionalProperties":false}}},"required":["schemaVersion","rulesetSourceHash","values","skills","officialContent","qualities","defects","equipment","techniques","talents","chosenAbilities","trainingEntries","damageDefenses"],"additionalProperties":false}'::json; $function$;

CREATE OR REPLACE FUNCTION individualidades_private.valid_template_definition (
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  STABLE
  SET search_path TO ''
  AS $function$
declare k text; r jsonb; begin
 if value is null or octet_length(value::text)>1048576 or not extensions.jsonb_matches_schema(individualidades_private.template_definition_schema(),value) then return false; end if;
 if value->>'rulesetSourceHash'<>'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57' then return false; end if;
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
end $function$;

CREATE OR REPLACE FUNCTION public.create_template (
  template_name text,
  author_email  text,
  command_id    uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.create_template(template_name,author_email,command_id); $function$;

REVOKE ALL ON FUNCTION "public"."create_template"(text, text, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.publish_template_revision (
  template_id       uuid,
  version_id        uuid,
  expected_revision uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.publish_template_revision(template_id,version_id,expected_revision); $function$;

REVOKE ALL ON FUNCTION "public"."publish_template_revision"(uuid, uuid, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.template_authoring (
  operation         text,
  template_id       uuid,
  version_id        uuid,
  command_id        uuid  DEFAULT NULL::uuid,
  expected_revision uuid  DEFAULT NULL::uuid,
  definition        jsonb DEFAULT NULL::jsonb,
  source_revision   uuid  DEFAULT NULL::uuid
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select sheet_composition.template_authoring(operation,template_id,version_id,command_id,expected_revision,definition,source_revision); $function$;

REVOKE ALL ON FUNCTION "public"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION sheet_composition.create_template (
  template_name text,
  author_email  text,
  command_id    uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
 values(v,t,'individualidades',target_author,'individualidades-template-v1',1,'1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57','COMPILED_EMPTY_INITIALIZER',command_id);
 rid:=individualidades_private.append_template_revision(v,individualidades_private.empty_template_definition());
 result:=jsonb_build_object('templateId',t,'versionId',v,'revisionId',rid);
 insert into sheet_private.template_authoring_commands(actor_id,command_id,operation,request_hash,result) values(actor,command_id,'CREATE',fingerprint,result);
 return result;
end $function$;

ALTER FUNCTION "sheet_composition"."create_template"(text, text, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.create_template_draft (
  target_template uuid,
  source_version  uuid,
  command         uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,source_version_id,draft_command_id,
    definition_key,format_version,source_hash,published_at,retired_at)
  values(draft_id,target_template,source.system_id,actor,null,source.id,command,source.definition_key,source.format_version,source.source_hash,null,null);
  perform individualidades_private.append_template_revision(draft_id,coalesce((select d.definition from individualidades_private.template_revision_definitions d where d.revision_id=source.head_revision_id),individualidades_private.empty_template_definition()));
  return jsonb_build_object('versionId',draft_id,'sourceVersionId',source.id,'status','DRAFT');
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.publish_template_draft (
  target_template uuid,
  target_version  uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare actor uuid:=sheet_private.actor_id(); actor_email text; next_label bigint; draft sheet_private.template_versions%rowtype;
begin
  if actor is null or not public.current_user_access() then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  select normalized_email into actor_email from app_private.account_access where user_id=actor;
  if actor_email is null then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform app_private.lock_email(actor_email);
  if not public.current_user_access() or not sheet_private.can_manage_template(target_template) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  perform sheet_private.lock_template(target_template);
  select * into draft from sheet_private.template_versions v where v.id=target_version and v.template_id=target_template;
  if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
  if draft.head_revision_id is not null and nullif(current_setting('app.template_publish_head',true),'')::uuid is distinct from draft.head_revision_id then raise exception 'Revision conflict.' using errcode='40001'; end if;
  if draft.published_at is not null then return jsonb_build_object('versionId',draft.id,'versionLabel',draft.version_label); end if;
  select coalesce(max(version_label::bigint),0)+1 into next_label from sheet_private.template_versions
    where template_id=target_template and version_label ~ '^[1-9][0-9]*$';
  update sheet_private.template_versions set version_label=next_label::text,published_at=now()
    where id=target_version and template_id=target_template and published_at is null;
  return jsonb_build_object('versionId',target_version,'versionLabel',next_label::text);
end $function$;

CREATE OR REPLACE FUNCTION sheet_composition.publish_template_revision (
  template_id       uuid,
  version_id        uuid,
  expected_revision uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare v sheet_private.template_versions%rowtype; actor_email text; begin
 if not sheet_private.can_manage_template(template_id) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=sheet_private.actor_id();
 perform app_private.lock_email(actor_email);
 perform sheet_private.lock_template(template_id);
 select * into v from sheet_private.template_versions t where t.id=version_id and t.template_id=publish_template_revision.template_id;
 if not found or v.head_revision_id is distinct from expected_revision or expected_revision is null then raise exception 'Revision conflict.' using errcode='40001'; end if;
 perform set_config('app.template_publish_head',expected_revision::text,true);
 return sheet_composition.publish_template_draft(template_id,version_id);
end $function$;

ALTER FUNCTION "sheet_composition"."publish_template_revision"(uuid, uuid, uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_composition.supports_definition (
  system     text,
  format     integer,
  definition text,
  source     text
)
  RETURNS boolean
  LANGUAGE sql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ select coalesce(system='individualidades' and format=1 and definition in ('blank-character-v1','individualidades-template-v1')
  and source='1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57',false); $function$;

CREATE OR REPLACE FUNCTION sheet_composition.template_authoring (
  operation         text,
  template_id       uuid,
  version_id        uuid,
  command_id        uuid  DEFAULT NULL::uuid,
  expected_revision uuid  DEFAULT NULL::uuid,
  definition        jsonb DEFAULT NULL::jsonb,
  source_revision   uuid  DEFAULT NULL::uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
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
 if not found then raise exception 'Resource unavailable.' using errcode='42501'; end if;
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
end $function$;

ALTER FUNCTION "sheet_composition"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) OWNER TO "sheet_api";

ALTER TABLE "sheet_private"."template_authoring_audit"
  ADD CONSTRAINT "template_authoring_audit_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."template_authoring_commands"
  ADD CONSTRAINT "template_authoring_commands_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."template_editorial_revisions"
  ADD CONSTRAINT "template_editorial_revisions_author_id_fkey" FOREIGN KEY (author_id) REFERENCES auth.users(id);

ALTER TABLE "individualidades_private"."template_revision_definitions"
  ADD CONSTRAINT "template_revision_definitions_revision_id_fkey" FOREIGN KEY (revision_id) REFERENCES sheet_private.template_editorial_revisions(id) ON DELETE CASCADE;

ALTER TABLE "sheet_private"."template_editorial_revisions"
  ADD CONSTRAINT "template_editorial_revisions_version_id_fkey" FOREIGN KEY (version_id) REFERENCES sheet_private.template_versions(id) ON DELETE CASCADE;

ALTER TABLE "sheet_private"."template_revision_content"
  ADD CONSTRAINT "template_revision_content_item_id_system_id_content_type_fkey" FOREIGN KEY (item_id, system_id, content_type)
    REFERENCES content_private.items(id, system_id, content_type);

ALTER TABLE "sheet_private"."template_revision_content"
  ADD CONSTRAINT "template_revision_content_revision_id_fkey" FOREIGN KEY (revision_id) REFERENCES sheet_private.template_editorial_revisions(id) ON DELETE CASCADE;

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_head_revision_fk" FOREIGN KEY (id, head_revision_id) REFERENCES sheet_private.template_editorial_revisions(version_id, id) DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_check1" CHECK (((published_at IS NOT NULL) OR (draft_command_id IS NOT NULL)));

ALTER TABLE "sheet_private"."template_versions"
  ADD CONSTRAINT "template_versions_source_origin_check"
    CHECK ((source_origin = ANY (ARRAY['PUBLISHED_VERSION'::text, 'COMPILED_EMPTY_INITIALIZER'::text, 'EDITORIAL_REVISION'::text])));

ALTER TABLE "sheet_private"."templates"
  ADD CONSTRAINT "templates_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id);

CREATE INDEX template_authoring_audit_expiry ON sheet_private.template_authoring_audit USING btree (expires_at);

CREATE INDEX template_revision_content_item ON sheet_private.template_revision_content USING btree (item_id, system_id, content_type);

CREATE TRIGGER materialize_authored_template
  AFTER INSERT ON individualidades_private.initial_characters
  FOR EACH ROW
  EXECUTE FUNCTION individualidades_private.materialize_template();

CREATE POLICY "template_definition_api" ON "individualidades_private"."template_revision_definitions"
  FOR ALL
  TO "sheet_api"
  USING (public.current_user_access())
  WITH CHECK (public.current_user_access());

CREATE POLICY "authoring_audit_cleanup" ON "sheet_private"."template_authoring_audit"
  FOR DELETE
  TO "access_operator"
  USING ((expires_at <= now()));

CREATE POLICY "authoring_audit_insert" ON "sheet_private"."template_authoring_audit"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((actor_id = sheet_private.actor_id()));

CREATE POLICY "authoring_audit_operator" ON "sheet_private"."template_authoring_audit"
  FOR SELECT
  TO "access_operator"
  USING (true);

CREATE POLICY "authoring_receipt_actor" ON "sheet_private"."template_authoring_commands"
  FOR ALL
  TO "sheet_api"
  USING ((actor_id = sheet_private.actor_id()))
  WITH CHECK ((actor_id = sheet_private.actor_id()));

CREATE POLICY "editorial_api" ON "sheet_private"."template_editorial_revisions"
  FOR ALL
  TO "sheet_api"
  USING (public.current_user_access())
  WITH CHECK (public.current_user_access());

CREATE POLICY "revision_content_api" ON "sheet_private"."template_revision_content"
  FOR ALL
  TO "sheet_api"
  USING (public.current_user_access())
  WITH CHECK (public.current_user_access());

CREATE POLICY "version_admin_initialize" ON "sheet_private"."template_versions"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((public.current_user_access() AND public.current_user_is_system_admin() AND (source_origin = 'COMPILED_EMPTY_INITIALIZER'::text) AND (published_at IS NULL)));

CREATE POLICY "versions_admin_initialize_update" ON "sheet_private"."template_versions"
  FOR UPDATE
  TO "sheet_api"
  USING ((public.current_user_access() AND public.current_user_is_system_admin() AND (published_at IS NULL) AND (source_origin = 'COMPILED_EMPTY_INITIALIZER'::text)))
  WITH CHECK ((public.current_user_access() AND public.current_user_is_system_admin() AND (published_at IS NULL) AND (source_origin = 'COMPILED_EMPTY_INITIALIZER'::text)));

CREATE POLICY "template_admin_create" ON "sheet_private"."templates"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((public.current_user_access() AND public.current_user_is_system_admin() AND (created_by = sheet_private.actor_id())));

COMMENT ON EXTENSION "pg_jsonschema" IS 'pg_jsonschema';

REVOKE ALL ON FUNCTION "individualidades_private"."append_template_revision"(uuid, jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."append_template_revision"(uuid, jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."append_template_revision"(uuid, jsonb) TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."append_template_revision"(uuid, jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."empty_template_definition"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."empty_template_definition"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."empty_template_definition"() TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."empty_template_definition"() TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."materialize_template"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."materialize_template"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."materialize_template"() TO "postgres";

REVOKE ALL ON FUNCTION "individualidades_private"."template_definition_schema"() FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."template_definition_schema"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."template_definition_schema"() TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."template_definition_schema"() TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."valid_template_definition"(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."valid_template_definition"(jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."valid_template_definition"(jsonb) TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."valid_template_definition"(jsonb) TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."create_template"(text, text, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."create_template"(text, text, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."create_template"(text, text, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_template_revision"(uuid, uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."publish_template_revision"(uuid, uuid, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."publish_template_revision"(uuid, uuid, uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template"(text, text, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template"(text, text, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."create_template"(text, text, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."create_template"(text, text, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."publish_template_revision"(uuid, uuid, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."publish_template_revision"(uuid, uuid, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."publish_template_revision"(uuid, uuid, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."publish_template_revision"(uuid, uuid, uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_composition"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_composition"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_composition"."template_authoring"(text, uuid, uuid, uuid, uuid, jsonb, uuid) TO "sheet_api";

REVOKE ALL ON SCHEMA "sheet_private" FROM "access_operator";

GRANT USAGE ON SCHEMA "sheet_private" TO "access_operator";

GRANT DELETE, INSERT, SELECT ON TABLE "individualidades_private"."template_revision_definitions" TO "sheet_api";

GRANT DELETE, SELECT ON TABLE "sheet_private"."template_authoring_audit" TO "access_operator";

GRANT INSERT ON TABLE "sheet_private"."template_authoring_audit" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "sheet_private"."template_authoring_commands" TO "sheet_api";

GRANT DELETE, INSERT, SELECT ON TABLE "sheet_private"."template_editorial_revisions" TO "sheet_api";

GRANT DELETE, INSERT, SELECT ON TABLE "sheet_private"."template_revision_content" TO "sheet_api";

REVOKE ALL ON TABLE "sheet_private"."templates" FROM "sheet_api";

GRANT INSERT, SELECT, UPDATE ON TABLE "sheet_private"."templates" TO "sheet_api";

ALTER TABLE "individualidades_private"."template_revision_definitions"
  ADD CONSTRAINT "template_revision_definitions_definition_check" CHECK (individualidades_private.valid_template_definition(definition));

REVOKE CREATE ON SCHEMA sheet_composition FROM sheet_api;
