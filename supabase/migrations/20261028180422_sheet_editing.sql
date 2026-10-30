-- Ownership prerequisites; revoked at the end.
grant create on schema sheet_private,individualidades_private to sheet_api;
SET local check_function_bodies = off;

CREATE TABLE "individualidades_private"."character_sheets" (
  "sheet_id"                 uuid    NOT NULL,
  "character_name"           text    NOT NULL,
  "campaign"                 text,
  "experience"               bigint  NOT NULL DEFAULT 0,
  "strength"                 integer NOT NULL DEFAULT 1,
  "speed"                    integer NOT NULL DEFAULT 1,
  "intelligence"             integer NOT NULL DEFAULT 1,
  "charisma"                 integer NOT NULL DEFAULT 1,
  "constitution"             integer NOT NULL DEFAULT 1,
  "technique"                integer NOT NULL DEFAULT 1,
  "power"                    integer NOT NULL DEFAULT 1,
  "training_points_received" integer NOT NULL DEFAULT 25,
  "health_current"           numeric,
  "health_temporary"         integer NOT NULL DEFAULT 0,
  "stamina_current"          numeric,
  "stamina_temporary"        integer NOT NULL DEFAULT 0,
  "individuality_current"    numeric,
  "individuality_maximum"    integer,
  "individuality_reserved"   integer NOT NULL DEFAULT 0,
  "individuality_temporary"  integer NOT NULL DEFAULT 0,
  "bonus_passive_defense"    integer NOT NULL DEFAULT 0,
  "bonus_movement"           numeric NOT NULL DEFAULT 0,
  "bonus_dodge"              integer NOT NULL DEFAULT 0,
  "bonus_block"              integer NOT NULL DEFAULT 0,
  "bonus_health"             integer NOT NULL DEFAULT 0,
  "bonus_stamina"            integer NOT NULL DEFAULT 0,
  "specialization"           text,
  "focus"                    text,
  "variant"                  text,
  "personality"              text,
  "personality_relationship" text,
  "personality_uses"         integer NOT NULL DEFAULT 0,
  "concept"                  text,
  "limits"                   text,
  "source"                   text,
  "recovery"                 text,
  "conversion"               text,
  "attack_attribute"         text,
  "dc_attribute"             text,
  "attack_bonus"             integer NOT NULL DEFAULT 0,
  "dc_bonus"                 integer NOT NULL DEFAULT 0,
  "notes"                    text,
  "money"                    numeric,
  "popularity"               integer,
  "success_points"           integer,
  "available_creations"      integer,
  CONSTRAINT "character_sheets_attack_attribute_check"
    CHECK ((attack_attribute = ANY (ARRAY['strength'::text, 'speed'::text, 'intelligence'::text, 'charisma'::text, 'constitution'::text, 'technique'::text, 'power'::text]))),
  CONSTRAINT "character_sheets_available_creations_check" CHECK ((available_creations >= 0)),
  CONSTRAINT "character_sheets_bonus_movement_check"
    CHECK (((bonus_movement >= ('-9007199254740991'::bigint)::numeric) AND (bonus_movement <= ('9007199254740991'::bigint)::numeric))),
  CONSTRAINT "character_sheets_campaign_check" CHECK ((length(campaign) <= 1000)),
  CONSTRAINT "character_sheets_check"
    CHECK
    (((focus IS NULL) OR ((specialization = 'ofensiva'::text) AND (focus = ANY (ARRAY['vanguarda'::text, 'duelista'::text, 'artilheiro'::text]))) OR ((specialization =
    'tatica'::text) AND (focus = ANY (ARRAY['atirador'::text, 'escaramucador'::text, 'controlador'::text]))) OR
    ((specialization = 'suporte'::text) AND (focus = ANY (ARRAY['guardiao'::text, 'amparador'::text, 'estrategista'::text]))))),
  CONSTRAINT "character_sheets_concept_check" CHECK ((length(concept) <= 20000)),
  CONSTRAINT "character_sheets_conversion_check" CHECK ((length(conversion) <= 1000)),
  CONSTRAINT "character_sheets_dc_attribute_check"
    CHECK ((dc_attribute = ANY (ARRAY['strength'::text, 'speed'::text, 'intelligence'::text, 'charisma'::text, 'constitution'::text, 'technique'::text, 'power'::text]))),
  CONSTRAINT "character_sheets_experience_check" CHECK (((experience >= 0) AND (experience <= '9007199254740991'::bigint))),
  CONSTRAINT "character_sheets_focus_check"
    CHECK
    ((focus = ANY (ARRAY['vanguarda'::text, 'duelista'::text, 'artilheiro'::text, 'atirador'::text, 'escaramucador'::text, 'controlador'::text, 'guardiao'::text, 'amparador'::text,
    'estrategista'::text]))),
  CONSTRAINT "character_sheets_health_current_check"
    CHECK (((health_current >= ('-9007199254740991'::bigint)::numeric) AND (health_current <= ('9007199254740991'::bigint)::numeric))),
  CONSTRAINT "character_sheets_health_temporary_check" CHECK ((health_temporary >= 0)),
  CONSTRAINT "character_sheets_individuality_current_check"
    CHECK (((individuality_current >= ('-9007199254740991'::bigint)::numeric) AND (individuality_current <= ('9007199254740991'::bigint)::numeric))),
  CONSTRAINT "character_sheets_individuality_maximum_check" CHECK ((individuality_maximum >= 0)),
  CONSTRAINT "character_sheets_individuality_reserved_check" CHECK ((individuality_reserved >= 0)),
  CONSTRAINT "character_sheets_individuality_temporary_check" CHECK ((individuality_temporary >= 0)),
  CONSTRAINT "character_sheets_limits_check" CHECK ((length(limits) <= 20000)),
  CONSTRAINT "character_sheets_money_check" CHECK (((money >= ('-9007199254740991'::bigint)::numeric) AND (money <= ('9007199254740991'::bigint)::numeric))),
  CONSTRAINT "character_sheets_notes_check" CHECK ((length(notes) <= 20000)),
  CONSTRAINT "character_sheets_personality_check" CHECK ((length(personality) <= 1000)),
  CONSTRAINT "character_sheets_personality_relationship_check" CHECK ((length(personality_relationship) <= 20000)),
  CONSTRAINT "character_sheets_personality_uses_check" CHECK ((personality_uses >= 0)),
  CONSTRAINT "character_sheets_pkey" PRIMARY KEY (sheet_id),
  CONSTRAINT "character_sheets_recovery_check" CHECK ((length(recovery) <= 1000)),
  CONSTRAINT "character_sheets_source_check" CHECK ((length(source) <= 1000)),
  CONSTRAINT "character_sheets_specialization_check" CHECK ((specialization = ANY (ARRAY['ofensiva'::text, 'tatica'::text, 'suporte'::text]))),
  CONSTRAINT "character_sheets_stamina_current_check"
    CHECK (((stamina_current >= ('-9007199254740991'::bigint)::numeric) AND (stamina_current <= ('9007199254740991'::bigint)::numeric))),
  CONSTRAINT "character_sheets_stamina_temporary_check" CHECK ((stamina_temporary >= 0)),
  CONSTRAINT "character_sheets_success_points_check" CHECK ((success_points >= 0)),
  CONSTRAINT "character_sheets_training_points_received_check" CHECK ((training_points_received >= 0)),
  CONSTRAINT "character_sheets_variant_check" CHECK ((length(variant) <= 1000)),
  CONSTRAINT "character_sheets_character_name_check"
    CHECK (((character_name <> ''::text) AND (character_name = sheet_private.normalize_sheet_name(character_name)) AND (sheet_private.name_length_utf16(character_name) <= 160)))
);

ALTER TABLE "individualidades_private"."character_sheets"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."character_sheets"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."chosen_abilities" (
  "sheet_id"       uuid                     NOT NULL,
  "id"             uuid                     NOT NULL,
  "created_at"     timestamp with time zone NOT NULL DEFAULT now(),
  "name"           text                     NOT NULL,
  "description"    text                     NOT NULL DEFAULT ''::text,
  "source"         text                     NOT NULL DEFAULT ''::text,
  "remaining_uses" integer,
  CONSTRAINT "chosen_abilities_description_check" CHECK ((length(description) <= 20000)),
  CONSTRAINT "chosen_abilities_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "chosen_abilities_remaining_uses_check" CHECK ((remaining_uses >= 0)),
  CONSTRAINT "chosen_abilities_source_check" CHECK ((length(source) <= 1000)),
  CONSTRAINT "chosen_abilities_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."chosen_abilities"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."chosen_abilities"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."conditions" (
  "sheet_id"   uuid                     NOT NULL,
  "id"         uuid                     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "name"       text                     NOT NULL,
  "effect"     text                     NOT NULL DEFAULT ''::text,
  "source"     text                     NOT NULL DEFAULT ''::text,
  "duration"   text                     NOT NULL DEFAULT ''::text,
  CONSTRAINT "conditions_duration_check" CHECK ((length(duration) <= 1000)),
  CONSTRAINT "conditions_effect_check" CHECK ((length(effect) <= 20000)),
  CONSTRAINT "conditions_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "conditions_source_check" CHECK ((length(source) <= 1000)),
  CONSTRAINT "conditions_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."conditions"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."conditions"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."damage_defenses" (
  "sheet_id"   uuid                     NOT NULL,
  "id"         uuid                     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "context"    text                     NOT NULL,
  "rd"         integer                  NOT NULL DEFAULT 0,
  "resistant"  boolean                  NOT NULL DEFAULT false,
  "immune"     boolean                  NOT NULL DEFAULT false,
  CONSTRAINT "damage_defenses_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "damage_defenses_rd_check" CHECK ((rd >= 0)),
  CONSTRAINT "damage_defenses_context_check"
    CHECK (((context <> ''::text) AND (context = sheet_private.normalize_sheet_name(context)) AND (sheet_private.name_length_utf16(context) <= 160)))
);

ALTER TABLE "individualidades_private"."damage_defenses"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."damage_defenses"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."defects" (
  "sheet_id"    uuid                     NOT NULL,
  "id"          uuid                     NOT NULL,
  "created_at"  timestamp with time zone NOT NULL DEFAULT now(),
  "name"        text                     NOT NULL,
  "description" text                     NOT NULL DEFAULT ''::text,
  "grade"       text                     NOT NULL DEFAULT ''::text,
  CONSTRAINT "defects_description_check" CHECK ((length(description) <= 20000)),
  CONSTRAINT "defects_grade_check" CHECK ((length(grade) <= 32)),
  CONSTRAINT "defects_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "defects_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."defects"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."defects"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."equipment" (
  "sheet_id"   uuid                     NOT NULL,
  "id"         uuid                     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "name"       text                     NOT NULL,
  "quantity"   integer                  NOT NULL DEFAULT 1,
  "weight"     numeric,
  "status"     text                     NOT NULL DEFAULT ''::text,
  "notes"      text                     NOT NULL DEFAULT ''::text,
  CONSTRAINT "equipment_notes_check" CHECK ((length(notes) <= 20000)),
  CONSTRAINT "equipment_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "equipment_quantity_check" CHECK ((quantity >= 0)),
  CONSTRAINT "equipment_status_check" CHECK ((length(status) <= 1000)),
  CONSTRAINT "equipment_weight_check"
    CHECK (((weight >= (0)::numeric) AND ((weight >= ('-9007199254740991'::bigint)::numeric) AND (weight <= ('9007199254740991'::bigint)::numeric)))),
  CONSTRAINT "equipment_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."equipment"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."equipment"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."qualities" (
  "sheet_id"    uuid                     NOT NULL,
  "id"          uuid                     NOT NULL,
  "created_at"  timestamp with time zone NOT NULL DEFAULT now(),
  "name"        text                     NOT NULL,
  "description" text                     NOT NULL DEFAULT ''::text,
  "grade"       text                     NOT NULL DEFAULT ''::text,
  CONSTRAINT "qualities_description_check" CHECK ((length(description) <= 20000)),
  CONSTRAINT "qualities_grade_check" CHECK ((length(grade) <= 32)),
  CONSTRAINT "qualities_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "qualities_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."qualities"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."qualities"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."skill_entries" (
  "sheet_id" uuid    NOT NULL,
  "id"       text    NOT NULL,
  "trained"  boolean NOT NULL,
  "others"   integer NOT NULL,
  CONSTRAINT "skill_entries_id_check"
    CHECK
    ((id = ANY (ARRAY['acrobatics'::text, 'athletics'::text, 'performance'::text, 'diplomacy'::text, 'deception'::text, 'dodge'::text, 'fortitude'::text, 'stealth'::text,
    'history'::text,
    'initiative'::text,
    'inspiration'::text,
    'intimidation'::text,
    'investigation'::text,
    'fight'::text,
    'medicine'::text, 'perception'::text, 'prediction'::text, 'provocation'::text, 'reflex'::text, 'survival'::text, 'tactics'::text, 'technology'::text, 'will'::text]))),
  CONSTRAINT "skill_entries_pkey" PRIMARY KEY (sheet_id, id)
);

ALTER TABLE "individualidades_private"."skill_entries"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."skill_entries"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."talents" (
  "sheet_id"       uuid                     NOT NULL,
  "id"             uuid                     NOT NULL,
  "created_at"     timestamp with time zone NOT NULL DEFAULT now(),
  "name"           text                     NOT NULL,
  "description"    text                     NOT NULL DEFAULT ''::text,
  "source"         text                     NOT NULL DEFAULT ''::text,
  "remaining_uses" integer,
  CONSTRAINT "talents_description_check" CHECK ((length(description) <= 20000)),
  CONSTRAINT "talents_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "talents_remaining_uses_check" CHECK ((remaining_uses >= 0)),
  CONSTRAINT "talents_source_check" CHECK ((length(source) <= 1000)),
  CONSTRAINT "talents_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."talents"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."talents"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."techniques" (
  "sheet_id"    uuid                     NOT NULL,
  "id"          uuid                     NOT NULL,
  "created_at"  timestamp with time zone NOT NULL DEFAULT now(),
  "name"        text                     NOT NULL,
  "description" text                     NOT NULL DEFAULT ''::text,
  "grade"       text                     NOT NULL DEFAULT ''::text,
  "action"      text                     NOT NULL DEFAULT ''::text,
  "range"       text                     NOT NULL DEFAULT ''::text,
  "duration"    text                     NOT NULL DEFAULT ''::text,
  "resistance"  text                     NOT NULL DEFAULT ''::text,
  "recharge"    text                     NOT NULL DEFAULT ''::text,
  "cost"        integer                  NOT NULL DEFAULT 0,
  CONSTRAINT "techniques_action_check" CHECK ((length(action) <= 1000)),
  CONSTRAINT "techniques_cost_check" CHECK ((cost >= 0)),
  CONSTRAINT "techniques_description_check" CHECK ((length(description) <= 20000)),
  CONSTRAINT "techniques_duration_check" CHECK ((length(duration) <= 1000)),
  CONSTRAINT "techniques_grade_check" CHECK ((length(grade) <= 32)),
  CONSTRAINT "techniques_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "techniques_range_check" CHECK ((length(range) <= 1000)),
  CONSTRAINT "techniques_recharge_check" CHECK ((length(recharge) <= 1000)),
  CONSTRAINT "techniques_resistance_check" CHECK ((length(resistance) <= 1000)),
  CONSTRAINT "techniques_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."techniques"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."techniques"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "individualidades_private"."training_entries" (
  "sheet_id"   uuid                     NOT NULL,
  "id"         uuid                     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  "name"       text                     NOT NULL,
  "category"   text                     NOT NULL DEFAULT ''::text,
  "points"     integer                  NOT NULL DEFAULT 0,
  CONSTRAINT "training_entries_category_check" CHECK ((length(category) <= 1000)),
  CONSTRAINT "training_entries_pkey" PRIMARY KEY (sheet_id, id),
  CONSTRAINT "training_entries_points_check" CHECK ((points >= 0)),
  CONSTRAINT "training_entries_name_check" CHECK (((name <> ''::text) AND (name = sheet_private.normalize_sheet_name(name)) AND (sheet_private.name_length_utf16(name) <= 160)))
);

ALTER TABLE "individualidades_private"."training_entries"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "individualidades_private"."training_entries"
  FORCE ROW LEVEL SECURITY;

CREATE TABLE "sheet_private"."sheet_revisions" (
  "sheet_id"    uuid                     NOT NULL,
  "revision"    bigint                   NOT NULL,
  "author_id"   uuid                     NOT NULL,
  "command_id"  uuid                     NOT NULL,
  "occurred_at" timestamp with time zone NOT NULL DEFAULT now(),
  "change_data" jsonb                    NOT NULL,
  CONSTRAINT "sheet_revisions_change_data_check" CHECK ((jsonb_typeof(change_data) = 'object'::text)),
  CONSTRAINT "sheet_revisions_pkey" PRIMARY KEY (sheet_id, revision),
  CONSTRAINT "sheet_revisions_sheet_id_command_id_key" UNIQUE (sheet_id, command_id)
);

ALTER TABLE "sheet_private"."sheet_revisions"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."sheet_revisions"
  FORCE ROW LEVEL SECURITY;

ALTER TABLE "sheet_private"."sheets"
  ADD COLUMN "revision" bigint NOT NULL DEFAULT 0;

CREATE OR REPLACE FUNCTION individualidades_private.read_character (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ declare v jsonb; rev bigint; begin
 if not sheet_private.can_read_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select revision into rev from sheet_private.sheets where id=target;
 select to_jsonb(c)-'sheet_id' into v from individualidades_private.character_sheets c where c.sheet_id=target;
 if v is null then select '{"character_name":"","campaign":null,"experience":0,"strength":1,"speed":1,"intelligence":1,"charisma":1,"constitution":1,"technique":1,"power":1,"training_points_received":25,"health_current":null,"health_temporary":0,"stamina_current":null,"stamina_temporary":0,"individuality_current":null,"individuality_maximum":null,"individuality_reserved":0,"individuality_temporary":0,"bonus_passive_defense":0,"bonus_movement":0,"bonus_dodge":0,"bonus_block":0,"bonus_health":0,"bonus_stamina":0,"specialization":null,"focus":null,"variant":null,"personality":null,"personality_relationship":null,"personality_uses":0,"concept":null,"limits":null,"source":null,"recovery":null,"conversion":null,"attack_attribute":null,"dc_attribute":null,"attack_bonus":0,"dc_bonus":0,"notes":null,"money":null,"popularity":null,"success_points":null,"available_creations":null}'::jsonb || jsonb_build_object('character_name',c.character_name,'experience',c.experience,'strength',c.strength,'speed',c.speed,'intelligence',c.intelligence,'charisma',c.charisma,'constitution',c.constitution,'technique',c.technique,'power',c.power,'training_points_received',c.training_points_received) into v from individualidades_private.initial_characters c where sheet_id=target; end if;
 return jsonb_build_object('revision',rev,'values',v,'skills',coalesce((select jsonb_agg(to_jsonb(k)-'sheet_id' order by k.id) from individualidades_private.skill_entries k where sheet_id=target),'[]'::jsonb),
 'conditions',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.conditions r where sheet_id=target),'[]'::jsonb),
 'damage_defenses',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.damage_defenses r where sheet_id=target),'[]'::jsonb),
 'qualities',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.qualities r where sheet_id=target),'[]'::jsonb),
 'defects',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.defects r where sheet_id=target),'[]'::jsonb),
 'training_entries',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.training_entries r where sheet_id=target),'[]'::jsonb),
 'equipment',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.equipment r where sheet_id=target),'[]'::jsonb),
 'techniques',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.techniques r where sheet_id=target),'[]'::jsonb),
 'talents',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.talents r where sheet_id=target),'[]'::jsonb),
 'chosen_abilities',coalesce((select jsonb_agg(to_jsonb(r)-'sheet_id'-'created_at' order by r.created_at,r.id) from individualidades_private.chosen_abilities r where sheet_id=target),'[]'::jsonb));
end $function$;

ALTER FUNCTION "individualidades_private"."read_character"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION individualidades_private.save_character (
  target   uuid,
  expected bigint,
  command  uuid,
  changes  jsonb
)
  RETURNS jsonb
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
declare actor uuid:=sheet_private.actor_id(); actor_email text; rev bigint; prior sheet_private.sheet_revisions%rowtype; obj jsonb; initial jsonb; collection text; rid uuid; begin
 if actor is null or not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' or octet_length(changes::text)>200000 then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 select revision into rev from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from sheet_private.sheet_revisions r where r.sheet_id=target and r.command_id=command;
 if found then if prior.author_id<>actor or prior.change_data<>changes or prior.revision<>expected+1 then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_character(target); end if;
 if rev<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 initial:=individualidades_private.read_character(target)->'values';
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,initial||jsonb_build_object('sheet_id',target))).* on conflict do nothing;
 if changes ? 'values' then
 perform individualidades_private.validate_edit_object(changes,array['values']); obj:=changes->'values';
 perform individualidades_private.validate_edit_object(obj,array['character_name','campaign','experience','strength','speed','intelligence','charisma','constitution','technique','power','training_points_received','health_current','health_temporary','stamina_current','stamina_temporary','individuality_current','individuality_maximum','individuality_reserved','individuality_temporary','bonus_passive_defense','bonus_movement','bonus_dodge','bonus_block','bonus_health','bonus_stamina','specialization','focus','variant','personality','personality_relationship','personality_uses','concept','limits','source','recovery','conversion','attack_attribute','dc_attribute','attack_bonus','dc_bonus','notes','money','popularity','success_points','available_creations']);
 if obj='{}'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'character_name' and jsonb_typeof(obj->'character_name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'campaign' and jsonb_typeof(obj->'campaign') <> 'string' and obj->'campaign'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'experience' and jsonb_typeof(obj->'experience') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'strength' and jsonb_typeof(obj->'strength') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'speed' and jsonb_typeof(obj->'speed') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'intelligence' and jsonb_typeof(obj->'intelligence') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'charisma' and jsonb_typeof(obj->'charisma') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'constitution' and jsonb_typeof(obj->'constitution') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'technique' and jsonb_typeof(obj->'technique') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'power' and jsonb_typeof(obj->'power') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'training_points_received' and jsonb_typeof(obj->'training_points_received') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'health_current' and jsonb_typeof(obj->'health_current') <> 'number' and obj->'health_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'health_temporary' and jsonb_typeof(obj->'health_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'stamina_current' and jsonb_typeof(obj->'stamina_current') <> 'number' and obj->'stamina_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'stamina_temporary' and jsonb_typeof(obj->'stamina_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_current' and jsonb_typeof(obj->'individuality_current') <> 'number' and obj->'individuality_current'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_maximum' and jsonb_typeof(obj->'individuality_maximum') <> 'number' and obj->'individuality_maximum'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_reserved' and jsonb_typeof(obj->'individuality_reserved') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'individuality_temporary' and jsonb_typeof(obj->'individuality_temporary') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_passive_defense' and jsonb_typeof(obj->'bonus_passive_defense') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_movement' and jsonb_typeof(obj->'bonus_movement') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_dodge' and jsonb_typeof(obj->'bonus_dodge') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_block' and jsonb_typeof(obj->'bonus_block') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_health' and jsonb_typeof(obj->'bonus_health') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'bonus_stamina' and jsonb_typeof(obj->'bonus_stamina') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'specialization' and jsonb_typeof(obj->'specialization') <> 'string' and obj->'specialization'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'focus' and jsonb_typeof(obj->'focus') <> 'string' and obj->'focus'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'variant' and jsonb_typeof(obj->'variant') <> 'string' and obj->'variant'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality' and jsonb_typeof(obj->'personality') <> 'string' and obj->'personality'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality_relationship' and jsonb_typeof(obj->'personality_relationship') <> 'string' and obj->'personality_relationship'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'personality_uses' and jsonb_typeof(obj->'personality_uses') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'concept' and jsonb_typeof(obj->'concept') <> 'string' and obj->'concept'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'limits' and jsonb_typeof(obj->'limits') <> 'string' and obj->'limits'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' and obj->'source'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'recovery' and jsonb_typeof(obj->'recovery') <> 'string' and obj->'recovery'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'conversion' and jsonb_typeof(obj->'conversion') <> 'string' and obj->'conversion'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attack_attribute' and jsonb_typeof(obj->'attack_attribute') <> 'string' and obj->'attack_attribute'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'dc_attribute' and jsonb_typeof(obj->'dc_attribute') <> 'string' and obj->'dc_attribute'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attack_bonus' and jsonb_typeof(obj->'attack_bonus') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'dc_bonus' and jsonb_typeof(obj->'dc_bonus') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'notes' and jsonb_typeof(obj->'notes') <> 'string' and obj->'notes'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'money' and jsonb_typeof(obj->'money') <> 'number' and obj->'money'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'popularity' and jsonb_typeof(obj->'popularity') <> 'number' and obj->'popularity'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'success_points' and jsonb_typeof(obj->'success_points') <> 'number' and obj->'success_points'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'available_creations' and jsonb_typeof(obj->'available_creations') <> 'number' and obj->'available_creations'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 update individualidades_private.character_sheets c set (character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations)=(select character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations from jsonb_populate_record(null::individualidades_private.character_sheets,initial||obj)) where sheet_id=target;
 elsif changes ? 'skill' then
 perform individualidades_private.validate_edit_object(changes,array['skill']); obj:=changes->'skill'; perform individualidades_private.validate_edit_object(obj,array['id','trained','others']);
 if jsonb_typeof(obj->'id')<>'string' or jsonb_typeof(obj->'trained')<>'boolean' or jsonb_typeof(obj->'others')<>'number' or (obj->>'others')::numeric<>trunc((obj->>'others')::numeric) then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.skill_entries(sheet_id,id,trained,others) values(target,obj->>'id',(obj->>'trained')::boolean,(obj->>'others')::integer) on conflict(sheet_id,id) do update set trained=excluded.trained,others=excluded.others;
 else
 collection:=changes->>'collection';
 if changes ? 'removeId' then perform individualidades_private.validate_edit_object(changes,array['collection','removeId']); rid:=(changes->>'removeId')::uuid; else perform individualidades_private.validate_edit_object(changes,array['collection','record']); obj:=changes->'record'; rid:=(obj->>'id')::uuid; end if;
 if rid is null then raise exception 'Invalid request.' using errcode='22023'; end if;
 case collection
when 'conditions' then
 if changes ? 'removeId' then delete from individualidades_private.conditions where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','effect','source','duration']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'effect' and jsonb_typeof(obj->'effect') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'duration' and jsonb_typeof(obj->'duration') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.conditions select (jsonb_populate_record(null::individualidades_private.conditions,'{"name":"","effect":"","source":"","duration":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,effect=excluded.effect,source=excluded.source,duration=excluded.duration; end if;
when 'damage_defenses' then
 if changes ? 'removeId' then delete from individualidades_private.damage_defenses where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','context','rd','resistant','immune']);
 if obj ? 'context' and jsonb_typeof(obj->'context') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'rd' and jsonb_typeof(obj->'rd') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'resistant' and jsonb_typeof(obj->'resistant') <> 'boolean' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'immune' and jsonb_typeof(obj->'immune') <> 'boolean' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.damage_defenses select (jsonb_populate_record(null::individualidades_private.damage_defenses,'{"context":"","rd":0,"resistant":false,"immune":false}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set context=excluded.context,rd=excluded.rd,resistant=excluded.resistant,immune=excluded.immune; end if;
when 'qualities' then
 if changes ? 'removeId' then delete from individualidades_private.qualities where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.qualities select (jsonb_populate_record(null::individualidades_private.qualities,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade; end if;
when 'defects' then
 if changes ? 'removeId' then delete from individualidades_private.defects where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.defects select (jsonb_populate_record(null::individualidades_private.defects,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade; end if;
when 'training_entries' then
 if changes ? 'removeId' then delete from individualidades_private.training_entries where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','category','points']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'category' and jsonb_typeof(obj->'category') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'points' and jsonb_typeof(obj->'points') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.training_entries select (jsonb_populate_record(null::individualidades_private.training_entries,'{"name":"","category":"","points":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,category=excluded.category,points=excluded.points; end if;
when 'equipment' then
 if changes ? 'removeId' then delete from individualidades_private.equipment where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','quantity','weight','status','notes']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'quantity' and jsonb_typeof(obj->'quantity') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'weight' and jsonb_typeof(obj->'weight') <> 'number' and obj->'weight'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'status' and jsonb_typeof(obj->'status') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'notes' and jsonb_typeof(obj->'notes') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.equipment select (jsonb_populate_record(null::individualidades_private.equipment,'{"name":"","quantity":1,"weight":null,"status":"","notes":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,quantity=excluded.quantity,weight=excluded.weight,status=excluded.status,notes=excluded.notes; end if;
when 'techniques' then
 if changes ? 'removeId' then delete from individualidades_private.techniques where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','action','range','duration','resistance','recharge','cost']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'action' and jsonb_typeof(obj->'action') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'range' and jsonb_typeof(obj->'range') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'duration' and jsonb_typeof(obj->'duration') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'resistance' and jsonb_typeof(obj->'resistance') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'recharge' and jsonb_typeof(obj->'recharge') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'cost' and jsonb_typeof(obj->'cost') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.techniques select (jsonb_populate_record(null::individualidades_private.techniques,'{"name":"","description":"","grade":"","action":"","range":"","duration":"","resistance":"","recharge":"","cost":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,action=excluded.action,range=excluded.range,duration=excluded.duration,resistance=excluded.resistance,recharge=excluded.recharge,cost=excluded.cost; end if;
when 'talents' then
 if changes ? 'removeId' then delete from individualidades_private.talents where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','source','remaining_uses']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'remaining_uses' and jsonb_typeof(obj->'remaining_uses') <> 'number' and obj->'remaining_uses'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.talents select (jsonb_populate_record(null::individualidades_private.talents,'{"name":"","description":"","source":"","remaining_uses":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,source=excluded.source,remaining_uses=excluded.remaining_uses; end if;
when 'chosen_abilities' then
 if changes ? 'removeId' then delete from individualidades_private.chosen_abilities where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','source','remaining_uses']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'source' and jsonb_typeof(obj->'source') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'remaining_uses' and jsonb_typeof(obj->'remaining_uses') <> 'number' and obj->'remaining_uses'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.chosen_abilities select (jsonb_populate_record(null::individualidades_private.chosen_abilities,'{"name":"","description":"","source":"","remaining_uses":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,source=excluded.source,remaining_uses=excluded.remaining_uses; end if;
else raise exception 'Invalid request.' using errcode='22023'; end case;
 end if;
 update sheet_private.sheets set revision=rev+1,updated_at=now() where id=target;
 insert into sheet_private.sheet_revisions(sheet_id,revision,author_id,command_id,change_data) values(target,rev+1,actor,command,changes);
 return individualidades_private.read_character(target);
end $function$;

ALTER FUNCTION "individualidades_private"."save_character"(uuid, bigint, uuid, jsonb) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION individualidades_private.validate_edit_object (
  obj     jsonb,
  allowed text[]
)
  RETURNS void
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$ begin if jsonb_typeof(obj)<>'object' or exists(select 1 from jsonb_object_keys(obj) k where not k=any(allowed)) then raise exception 'Invalid request.' using errcode='22023'; end if; end $function$;

CREATE OR REPLACE FUNCTION public.read_individualidades_sheet (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select individualidades_private.read_character(sheet_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_individualidades_sheet"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.read_sheet_history (
  sheet_id uuid
)
  RETURNS jsonb
  LANGUAGE sql
  STABLE
  SET search_path TO ''
  AS $function$ select sheet_private.read_history(sheet_id); $function$;

REVOKE ALL ON FUNCTION "public"."read_sheet_history"(uuid) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION public.save_individualidades_sheet (
  sheet_id          uuid,
  expected_revision bigint,
  command_id        uuid,
  changes           jsonb
)
  RETURNS jsonb
  LANGUAGE sql
  SET search_path TO ''
  AS $function$ select individualidades_private.save_character(sheet_id,expected_revision,command_id,changes); $function$;

REVOKE ALL ON FUNCTION "public"."save_individualidades_sheet"(uuid, bigint, uuid, jsonb) FROM PUBLIC, "anon", "service_role";

CREATE OR REPLACE FUNCTION sheet_private.can_edit_sheet (
  target uuid
)
  RETURNS boolean
  LANGUAGE sql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ select sheet_private.can_read_sheet(target) and exists(select 1 from sheet_private.sheet_members m where m.sheet_id=target and m.user_id=(select sheet_private.actor_id()) and m.role in ('OWNER','EDITOR')); $function$;

ALTER FUNCTION "sheet_private"."can_edit_sheet"(uuid) OWNER TO "sheet_api";

CREATE OR REPLACE FUNCTION sheet_private.read_history (
  target uuid
)
  RETURNS jsonb
  LANGUAGE plpgsql
  STABLE
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$ begin if not sheet_private.can_edit_sheet(target) then raise exception 'Resource unavailable.' using errcode='42501'; end if; return coalesce((select jsonb_agg(to_jsonb(h) order by revision desc) from (select revision,author_id,occurred_at,change_data from sheet_private.sheet_revisions where sheet_id=target order by revision desc limit 100)h),'[]'::jsonb); end $function$;

ALTER FUNCTION "sheet_private"."read_history"(uuid) OWNER TO "sheet_api";

ALTER TABLE "individualidades_private"."character_sheets"
  ADD CONSTRAINT "character_sheets_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."chosen_abilities"
  ADD CONSTRAINT "chosen_abilities_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."conditions"
  ADD CONSTRAINT "conditions_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."damage_defenses"
  ADD CONSTRAINT "damage_defenses_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."defects"
  ADD CONSTRAINT "defects_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."equipment"
  ADD CONSTRAINT "equipment_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."qualities"
  ADD CONSTRAINT "qualities_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."skill_entries"
  ADD CONSTRAINT "skill_entries_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."talents"
  ADD CONSTRAINT "talents_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."techniques"
  ADD CONSTRAINT "techniques_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "individualidades_private"."training_entries"
  ADD CONSTRAINT "training_entries_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "sheet_private"."sheet_revisions"
  ADD CONSTRAINT "sheet_revisions_author_id_fkey" FOREIGN KEY (author_id) REFERENCES auth.users(id);

ALTER TABLE "sheet_private"."sheet_revisions"
  ADD CONSTRAINT "sheet_revisions_sheet_id_fkey" FOREIGN KEY (sheet_id) REFERENCES sheet_private.sheets(id);

ALTER TABLE "sheet_private"."sheets"
  ADD CONSTRAINT "sheets_revision_check" CHECK ((revision >= 0));

CREATE POLICY "character_sheets_read" ON "individualidades_private"."character_sheets"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "character_sheets_write" ON "individualidades_private"."character_sheets"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "chosen_abilities_read" ON "individualidades_private"."chosen_abilities"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "chosen_abilities_write" ON "individualidades_private"."chosen_abilities"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "conditions_read" ON "individualidades_private"."conditions"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "conditions_write" ON "individualidades_private"."conditions"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "damage_defenses_read" ON "individualidades_private"."damage_defenses"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "damage_defenses_write" ON "individualidades_private"."damage_defenses"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "defects_read" ON "individualidades_private"."defects"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "defects_write" ON "individualidades_private"."defects"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "equipment_read" ON "individualidades_private"."equipment"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "equipment_write" ON "individualidades_private"."equipment"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "qualities_read" ON "individualidades_private"."qualities"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "qualities_write" ON "individualidades_private"."qualities"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "skills_read" ON "individualidades_private"."skill_entries"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "skills_write" ON "individualidades_private"."skill_entries"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "talents_read" ON "individualidades_private"."talents"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "talents_write" ON "individualidades_private"."talents"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "techniques_read" ON "individualidades_private"."techniques"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "techniques_write" ON "individualidades_private"."techniques"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "training_entries_read" ON "individualidades_private"."training_entries"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_read_sheet(sheet_id));

CREATE POLICY "training_entries_write" ON "individualidades_private"."training_entries"
  FOR ALL
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id))
  WITH CHECK (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "revisions_api_insert" ON "sheet_private"."sheet_revisions"
  FOR INSERT
  TO "sheet_api"
  WITH CHECK ((sheet_private.can_edit_sheet(sheet_id) AND (author_id = ( SELECT sheet_private.actor_id() AS actor_id))));

CREATE POLICY "revisions_api_read" ON "sheet_private"."sheet_revisions"
  FOR SELECT
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(sheet_id));

CREATE POLICY "sheets_api_update" ON "sheet_private"."sheets"
  FOR UPDATE
  TO "sheet_api"
  USING (sheet_private.can_edit_sheet(id))
  WITH CHECK (sheet_private.can_edit_sheet(id));

REVOKE ALL ON FUNCTION "individualidades_private"."read_character"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_character"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."read_character"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."read_character"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."save_character"(uuid, bigint, uuid, jsonb) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "individualidades_private"."save_character"(uuid, bigint, uuid, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "individualidades_private"."save_character"(uuid, bigint, uuid, jsonb) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "individualidades_private"."save_character"(uuid, bigint, uuid, jsonb) TO "sheet_api";

REVOKE ALL ON FUNCTION "individualidades_private"."validate_edit_object"(jsonb, text[]) FROM PUBLIC;

REVOKE ALL ON FUNCTION "individualidades_private"."validate_edit_object"(jsonb, text[]) FROM "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_edit_object"(jsonb, text[]) TO "postgres";

GRANT EXECUTE ON FUNCTION "individualidades_private"."validate_edit_object"(jsonb, text[]) TO "sheet_api";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_sheet"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_individualidades_sheet"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_individualidades_sheet"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_sheet_history"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."read_sheet_history"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."read_sheet_history"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."save_individualidades_sheet"(uuid, bigint, uuid, jsonb) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."save_individualidades_sheet"(uuid, bigint, uuid, jsonb) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."save_individualidades_sheet"(uuid, bigint, uuid, jsonb) TO "postgres";

REVOKE ALL ON FUNCTION "sheet_private"."can_edit_sheet"(uuid) FROM PUBLIC;

REVOKE ALL ON FUNCTION "sheet_private"."can_edit_sheet"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_private"."can_edit_sheet"(uuid) TO "sheet_api";

REVOKE ALL ON FUNCTION "sheet_private"."read_history"(uuid) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION "sheet_private"."read_history"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "sheet_private"."read_history"(uuid) FROM "sheet_api";

GRANT EXECUTE ON FUNCTION "sheet_private"."read_history"(uuid) TO "sheet_api";

REVOKE ALL ON SCHEMA "sheet_private" FROM "authenticated";

GRANT USAGE ON SCHEMA "sheet_private" TO "authenticated";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."character_sheets" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."chosen_abilities" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."conditions" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."damage_defenses" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."defects" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."equipment" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."qualities" TO "sheet_api";

GRANT INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."skill_entries" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."talents" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."techniques" TO "sheet_api";

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE "individualidades_private"."training_entries" TO "sheet_api";

GRANT INSERT, SELECT ON TABLE "sheet_private"."sheet_revisions" TO "sheet_api";

REVOKE ALL ("revision") ON TABLE "sheet_private"."sheets" FROM "sheet_api";

GRANT UPDATE ("revision") ON TABLE "sheet_private"."sheets" TO "sheet_api";

REVOKE ALL ("updated_at") ON TABLE "sheet_private"."sheets" FROM "sheet_api";

GRANT UPDATE ("updated_at") ON TABLE "sheet_private"."sheets" TO "sheet_api";

revoke create on schema sheet_private,individualidades_private from sheet_api;
