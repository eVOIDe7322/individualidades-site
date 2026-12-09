-- Bounded arithmetic shared by choice bonuses and their resource adjustments.
create function individualidades_private.formula_term(
  tokens text[], start_pos integer, variables jsonb, minimum_precedence integer, depth integer
) returns table (value double precision, next_token integer)
language plpgsql immutable set search_path='' as $$
declare
  token text := tokens[start_pos];
  operand double precision;
  precedence integer;
  cursor_position integer := start_pos + 1;
begin
  if depth > 32 then return; end if;

  if token = '(' then
    select term.value, term.next_token into value, cursor_position
    from individualidades_private.formula_term(tokens, cursor_position, variables, 1, depth + 1) term;
    if tokens[cursor_position] is distinct from ')' then return; end if;
    cursor_position := cursor_position + 1;
  elsif token in ('+', '-') then
    select term.value, term.next_token into value, cursor_position
    from individualidades_private.formula_term(tokens, cursor_position, variables, 3, depth + 1) term;
    if token = '-' then value := -value; end if;
  elsif token ~ '^[0-9.,]' then
    value := replace(token, ',', '.')::double precision;
  else
    value := (variables->>token)::double precision;
  end if;
  if value is null or abs(value) > 1e12 then return; end if;

  loop
    token := tokens[cursor_position];
    precedence := case when token in ('+', '-') then 1 when token in ('*', '/') then 2 else 0 end;
    exit when precedence < minimum_precedence;
    select term.value, term.next_token into operand, cursor_position
    from individualidades_private.formula_term(tokens, cursor_position + 1, variables, precedence + 1, depth) term;
    if operand is null or (token = '/' and operand = 0) then return; end if;
    value := case token when '+' then value + operand when '-' then value - operand
      when '*' then value * operand when '/' then value / operand end;
    if abs(value) > 1e12 then return; end if;
  end loop;
  next_token := cursor_position;
  return next;
end $$;

create function individualidades_private.evaluate_formula(
  formula text, automatic double precision, variables jsonb, round_result boolean
) returns double precision
language plpgsql immutable set search_path='' as $$
declare
  expression text;
  tokens text[];
  answer double precision;
  consumed integer;
begin
  if automatic is null or formula is null or length(formula) > 258 or formula !~ '^\{[^{}]+\}$' then return null; end if;
  expression := translate(substring(formula from 2 for length(formula)-2), '×÷−', '*/-');
  select array_agg(parts[1] order by ord) into tokens
  from regexp_matches(expression, '[0-9]+(?:[.,][0-9]+)?|[.,][0-9]+|[A-Za-z_][A-Za-z_0-9]*|[-+*/()]', 'g')
    with ordinality as matches(parts, ord);
  if tokens is null or cardinality(tokens) > 128
    or array_to_string(tokens, '') <> regexp_replace(expression, '[[:space:]]+', '', 'g') then return null; end if;

  select term.value, term.next_token into answer, consumed
  from individualidades_private.formula_term(tokens, 1, variables || jsonb_build_object('AUTO', automatic), 1, 0) term;
  if consumed is distinct from cardinality(tokens) + 1 then return null; end if;
  return case when round_result then floor(answer) else answer end;
exception when numeric_value_out_of_range or division_by_zero then
  return null;
end $$;

create function individualidades_private.level_from_xp(experience bigint) returns integer
language sql immutable set search_path='' as $$
  select 1 + count(*)::integer
  from unnest(array[300,1200,3750,8400,18300,38400,80000,162500,325500,660000,1350000]) as levels(xp)
  where xp <= experience
$$;

create function individualidades_private.sheet_formula_variables(trained_values jsonb, formulas jsonb)
returns jsonb language plpgsql immutable set search_path='' as $$
declare
  level integer := individualidades_private.level_from_xp((trained_values->>'experience')::bigint);
  proficiency integer := case when level >= 11 then 6 when level >= 9 then 5 when level >= 7 then 4 when level >= 3 then 3 else 2 end;
  attribute record;
  base_value double precision;
  base jsonb := jsonb_build_object('XP', trained_values->'experience', 'NVL', level, 'PROF', proficiency);
  effective jsonb;
  adjusted_level double precision;
  adjusted_proficiency double precision;
begin
  select base || jsonb_object_agg(abbreviation, trained_values->field_name) into base
  from (values ('FOR','strength'), ('VEL','speed'), ('INT','intelligence'), ('CAR','charisma'),
               ('CON','constitution'), ('TEC','technique'), ('POD','power')) fields(abbreviation, field_name);
  effective := base;
  for attribute in select * from (values ('FOR','strength'), ('VEL','speed'), ('INT','intelligence'), ('CAR','charisma'),
                  ('CON','constitution'), ('TEC','technique'), ('POD','power')) fields(abbreviation, field_name) loop
    base_value := (base->>attribute.abbreviation)::double precision;
    effective := jsonb_set(effective, array[attribute.abbreviation],
      to_jsonb(coalesce(individualidades_private.evaluate_formula(formulas->>('attributes.' || attribute.field_name), base_value, base, true), base_value)));
  end loop;
  adjusted_level := coalesce(individualidades_private.evaluate_formula(formulas->>'progression.level', level, effective, true), level);
  effective := jsonb_set(effective, '{NVL}', to_jsonb(adjusted_level));
  adjusted_proficiency := coalesce(individualidades_private.evaluate_formula(formulas->>'progression.proficiency', proficiency, effective, true), proficiency);
  return jsonb_set(effective, '{PROF}', to_jsonb(adjusted_proficiency));
end $$;

revoke all on function individualidades_private.formula_term(text[],integer,jsonb,integer,integer),
  individualidades_private.evaluate_formula(text,double precision,jsonb,boolean),
  individualidades_private.level_from_xp(bigint),
  individualidades_private.sheet_formula_variables(jsonb,jsonb) from public,anon,authenticated,service_role;
grant execute on function individualidades_private.formula_term(text[],integer,jsonb,integer,integer),
  individualidades_private.evaluate_formula(text,double precision,jsonb,boolean),
  individualidades_private.level_from_xp(bigint),
  individualidades_private.sheet_formula_variables(jsonb,jsonb) to sheet_api;

create or replace function individualidades_private.training_adjusted_values(target uuid, v jsonb) returns jsonb language plpgsql stable set search_path='' as $$
declare strength_bonus integer:=0; speed_bonus integer:=0; intelligence_bonus integer:=0; charisma_bonus integer:=0; constitution_bonus integer:=0; technique_bonus integer:=0; power_bonus integer:=0; constitution_value numeric; level numeric; health_bonus numeric:=0; result jsonb:=v; formulas jsonb; variables jsonb;
begin
 select count(*) filter(where t.attribute_increase='strength'),count(*) filter(where t.attribute_increase='speed'),count(*) filter(where t.attribute_increase='intelligence'),count(*) filter(where t.attribute_increase='charisma'),count(*) filter(where t.attribute_increase='constitution'),count(*) filter(where t.attribute_increase='technique'),count(*) filter(where t.attribute_increase='power')
 into strength_bonus,speed_bonus,intelligence_bonus,charisma_bonus,constitution_bonus,technique_bonus,power_bonus
 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='fefd2c28-952c-49cb-a06e-161b588372b0' where t.sheet_id=target;
 result:=jsonb_set(result,'{strength}',to_jsonb((v->>'strength')::numeric+strength_bonus),false);
 result:=jsonb_set(result,'{speed}',to_jsonb((v->>'speed')::numeric+speed_bonus),false);
 result:=jsonb_set(result,'{intelligence}',to_jsonb((v->>'intelligence')::numeric+intelligence_bonus),false);
 result:=jsonb_set(result,'{charisma}',to_jsonb((v->>'charisma')::numeric+charisma_bonus),false);
 result:=jsonb_set(result,'{constitution}',to_jsonb((v->>'constitution')::numeric+constitution_bonus),false);
 result:=jsonb_set(result,'{technique}',to_jsonb((v->>'technique')::numeric+technique_bonus),false);
 result:=jsonb_set(result,'{power}',to_jsonb((v->>'power')::numeric+power_bonus),false);
 select coalesce(jsonb_object_agg(entry->>'key', entry->'formula'), '{}'::jsonb) into formulas
 from jsonb_array_elements(coalesce(v->'calculation_formulas', '[]'::jsonb)) entry;
 variables:=individualidades_private.sheet_formula_variables(result, formulas);
 constitution_value:=(variables->>'CON')::numeric;
 level:=(variables->>'NVL')::numeric;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='88d51171-bfe5-4795-ab50-838c41eaa68c' where t.sheet_id=target) then health_bonus:=health_bonus+constitution_value*2; end if;
 if exists(select 1 from individualidades_private.training_entries t join content_private.sheet_content c on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training' and c.official_item_id='291a8d66-c333-4d92-ad90-3b459d32264d' where t.sheet_id=target) then health_bonus:=health_bonus+level*3; end if;
 result:=result||jsonb_build_object('formula_variables', variables, 'formulas', formulas);
 result:=jsonb_set(result,'{bonus_health}',to_jsonb(coalesce(
   individualidades_private.evaluate_formula(formulas->>'bonuses.health', (v->>'bonus_health')::double precision, variables, false),
   (v->>'bonus_health')::double precision, 0) + health_bonus::double precision), false);
 return jsonb_set(result, '{bonus_stamina}', to_jsonb(coalesce(
   individualidades_private.evaluate_formula(formulas->>'bonuses.stamina', (v->>'bonus_stamina')::double precision, variables, false),
   (v->>'bonus_stamina')::double precision, 0) + 2 * (
   select least(4, count(*))
   from individualidades_private.training_entries t
   join content_private.sheet_content c
     on c.sheet_id=t.sheet_id and c.instance_id=t.id and c.content_type='training'
   where t.sheet_id=target and c.official_item_id='76157bd9-e2f8-55e6-bca4-3cf7a1d8d773'
 )), false);
end $$;

create or replace function individualidades_private.resource_maximums(v jsonb) returns numeric[] language sql immutable set search_path='' as $$
 with context as (
   select coalesce((v#>>'{formula_variables,NVL}')::double precision,
          individualidades_private.level_from_xp((v->>'experience')::bigint)) as level,
          coalesce((v#>>'{formula_variables,FOR}')::double precision, (v->>'strength')::double precision) / 2 as half_strength,
          coalesce((v#>>'{formula_variables,CON}')::double precision, (v->>'constitution')::double precision) as constitution,
          coalesce((v#>>'{formula_variables,POD}')::double precision, (v->>'power')::double precision) as power
 ), maximums as (
   select floor((half_strength + constitution + 1) * 2 + 10
     + (level - 1) * (constitution + half_strength) + (v->>'bonus_health')::double precision) as health,
     floor((case when level=1 then constitution / 2 + power + 1 else level + constitution / 2 + power end)
     + (v->>'bonus_stamina')::double precision) as stamina
   from context
 )
 select array[
   coalesce(individualidades_private.evaluate_formula(v#>>'{formulas,resources.health_max}', health, v->'formula_variables', true), health)::numeric,
   coalesce(individualidades_private.evaluate_formula(v#>>'{formulas,resources.stamina_max}', stamina, v->'formula_variables', true), stamina)::numeric
 ] from maximums;
$$;

create or replace function individualidades_private.save_character(target uuid, expected bigint, command uuid, changes jsonb) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare actor uuid:=sheet_private.actor_id(); actor_email text; rev bigint; prior sheet_private.sheet_revisions%rowtype; obj jsonb; initial jsonb; collection text; rid uuid; formula_row jsonb; formula_key text; formula_seen text[]:='{}'; maximums_before numeric[]; maximums_after numeric[]; current_values jsonb;
 initial_state jsonb; previous_formulas jsonb; next_formulas jsonb; formula_inputs jsonb; begin
 if actor is null or not sheet_private.can_edit_sheet(target) or command is null or expected is null or expected<0 or jsonb_typeof(changes)<>'object' or octet_length(changes::text)>200000 then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select normalized_email into actor_email from app_private.account_access where user_id=actor; perform app_private.lock_email(actor_email);
 select revision into rev from sheet_private.sheets where id=target for update;
 if not sheet_private.can_edit_sheet(target) or not exists(select 1 from individualidades_private.initial_characters where sheet_id=target) then raise exception 'Resource unavailable.' using errcode='42501'; end if;
 select * into prior from sheet_private.sheet_revisions r where r.sheet_id=target and r.command_id=command;
 if found then if prior.author_id<>actor or prior.change_data<>changes or prior.revision<>expected+1 then raise exception 'Command conflict.' using errcode='23505'; end if; return individualidades_private.read_character(target); end if;
 if rev<>expected then raise exception 'Revision conflict.' using errcode='40001'; end if;
 initial_state:=individualidades_private.read_character(target);
 initial:=initial_state->'values';
 previous_formulas:=initial_state->'calculation_formulas';
 insert into individualidades_private.character_sheets select (jsonb_populate_record(null::individualidades_private.character_sheets,initial||jsonb_build_object('sheet_id',target,'calculation_formulas','[]'::jsonb))).* on conflict do nothing;
 if changes ? 'calculation_formulas' then
  perform individualidades_private.validate_edit_object(changes,array['calculation_formulas']); obj:=changes->'calculation_formulas';
  if jsonb_typeof(obj)<>'array' or jsonb_array_length(obj)>400 then raise exception 'Invalid formulas.' using errcode='22023'; end if;
  for formula_row in select value from jsonb_array_elements(obj) loop
   perform individualidades_private.validate_edit_object(formula_row,array['key','formula']);
   formula_key:=formula_row->>'key';
   if jsonb_typeof(formula_row->'key')<>'string' or jsonb_typeof(formula_row->'formula')<>'string' or length(formula_key)>120 or length(formula_row->>'formula')>258 or (formula_key !~ '^(attributes\.(strength|speed|intelligence|charisma|constitution|technique|power)|progression\.(level|proficiency|available_training_points)|resources\.(health_max|stamina_max|individuality_reserved|individuality_passive|individuality_in_play)|combat\.(passive_defense|movement|dodge|block|attack_base|dc_base|attack|dc)|bonuses\.(passive_defense|movement|dodge|block|health|stamina)|skills\.(acrobatics|athletics|performance|diplomacy|deception|dodge|fortitude|stealth|history|initiative|inspiration|intimidation|investigation|fight|medicine|perception|prediction|provocation|reflex|survival|tactics|technology|will)\.total|technique:[0-9a-fA-F-]{36}:(spaces\.(total|used|discount|additional|free)|range|area\.(radius|line|cone)|mode\.(basic|potent|extreme)\.(value|faces|pi)))$') or (formula_row->>'formula' !~ '^\{[^{}]+\}$') or (formula_row->>'formula' !~ '^[{}A-Za-z_0-9[:space:]+*/().,×÷−-]+$') or (formula_key like 'technique:%' and not exists(select 1 from individualidades_private.techniques t where t.sheet_id=target and lower(t.id::text)=lower(split_part(formula_key,':',2)))) or formula_key=any(formula_seen) then raise exception 'Invalid formulas.' using errcode='22023'; end if;
   formula_seen:=array_append(formula_seen,formula_key);
  end loop;
  for formula_row in
    select entry from jsonb_array_elements(obj) entry
    where entry->>'key' like 'bonuses.%' and not (previous_formulas @> jsonb_build_array(entry))
  loop
    if formula_inputs is null then
      formula_inputs:=individualidades_private.training_adjusted_values(target, initial || jsonb_build_object('calculation_formulas', obj));
    end if;
    if individualidades_private.evaluate_formula(formula_row->>'formula',
      (initial->>('bonus_' || split_part(formula_row->>'key', '.', 2)))::double precision,
      formula_inputs->'formula_variables', false) is null then
      raise exception 'Invalid bonus formula.' using errcode='22023';
    end if;
  end loop;

  if exists(select 1 from jsonb_array_elements(previous_formulas || obj) entry
    where entry->>'key' in ('bonuses.health', 'bonuses.stamina')) then
    maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
      target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
    maximums_after:=individualidades_private.resource_maximums(coalesce(formula_inputs,
      individualidades_private.training_adjusted_values(target, initial || jsonb_build_object('calculation_formulas', obj))));
    update individualidades_private.character_sheets set
      health_current=health_current + greatest(0, maximums_after[1] - maximums_before[1]),
      stamina_current=stamina_current + greatest(0, maximums_after[2] - maximums_before[2])
    where sheet_id=target;
  end if;
  update individualidades_private.character_sheets set calculation_formulas=obj where sheet_id=target;
 elsif changes ? 'values' then
 perform individualidades_private.validate_edit_object(changes,array['values']); obj:=changes->'values';
 perform individualidades_private.validate_edit_object(obj,array['character_name','campaign','experience','strength','speed','intelligence','charisma','constitution','technique','power','training_points_received','health_current','health_temporary','stamina_current','stamina_temporary','individuality_current','individuality_maximum','individuality_reserved','individuality_temporary','bonus_passive_defense','bonus_movement','bonus_dodge','bonus_block','bonus_health','bonus_stamina','specialization','focus','variant','personality','personality_relationship','personality_uses','concept','limits','source','recovery','conversion','attack_skill','attack_attribute','dc_attribute','attack_bonus','dc_bonus','notes','money','popularity','success_points','available_creations']);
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
 if obj ? 'attack_skill' and jsonb_typeof(obj->'attack_skill')<>'string' and obj->'attack_skill'<>'null'::jsonb then raise exception 'Invalid request.' using errcode='22023'; end if;
 update individualidades_private.character_sheets c set (character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_skill,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations)=(select character_name,campaign,experience,strength,speed,intelligence,charisma,constitution,technique,power,training_points_received,health_current,health_temporary,stamina_current,stamina_temporary,individuality_current,individuality_maximum,individuality_reserved,individuality_temporary,bonus_passive_defense,bonus_movement,bonus_dodge,bonus_block,bonus_health,bonus_stamina,specialization,focus,variant,personality,personality_relationship,personality_uses,concept,limits,source,recovery,conversion,attack_skill,attack_attribute,dc_attribute,attack_bonus,dc_bonus,notes,money,popularity,success_points,available_creations from jsonb_populate_record(null::individualidades_private.character_sheets,initial||obj)) where sheet_id=target;
 select coalesce(jsonb_agg(entry order by ord), '[]'::jsonb) into next_formulas
 from jsonb_array_elements(previous_formulas) with ordinality as entries(entry, ord)
 where entry->>'key' not like 'bonuses.%' or not (obj ? ('bonus_' || split_part(entry->>'key', '.', 2)));
 maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
 maximums_after:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || obj || jsonb_build_object('calculation_formulas', next_formulas)));
 update individualidades_private.character_sheets set
   calculation_formulas=next_formulas,
   health_current=case when not(obj ? 'health_current') then health_current + greatest(0, maximums_after[1] - maximums_before[1]) else health_current end,
   stamina_current=case when not(obj ? 'stamina_current') then stamina_current + greatest(0, maximums_after[2] - maximums_before[2]) else stamina_current end
 where sheet_id=target;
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
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','applications']);
if obj ? 'applications' and jsonb_typeof(obj->'applications') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.qualities select (jsonb_populate_record(null::individualidades_private.qualities,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,applications=excluded.applications; end if;
when 'defects' then
 if changes ? 'removeId' then delete from individualidades_private.defects where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','trigger']);
if obj ? 'trigger' and jsonb_typeof(obj->'trigger') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.defects select (jsonb_populate_record(null::individualidades_private.defects,'{"name":"","description":"","grade":""}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,trigger=excluded.trigger; end if;
when 'training_entries' then
 maximums_before:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, initial || jsonb_build_object('calculation_formulas', previous_formulas)));
 if changes ? 'removeId' then delete from individualidades_private.training_entries where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','category','points','attribute_increase']);
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'category' and jsonb_typeof(obj->'category') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'points' and jsonb_typeof(obj->'points') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'attribute_increase' and obj->'attribute_increase'<>'null'::jsonb and (jsonb_typeof(obj->'attribute_increase')<>'string' or obj->>'attribute_increase' not in ('strength','speed','intelligence','charisma','constitution','technique','power')) then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.training_entries select (jsonb_populate_record(null::individualidades_private.training_entries,'{"name":"","category":"","points":0,"attribute_increase":null}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,category=excluded.category,points=excluded.points,attribute_increase=excluded.attribute_increase; end if;
 current_values:=individualidades_private.read_character(target)->'values';
 maximums_after:=individualidades_private.resource_maximums(individualidades_private.training_adjusted_values(
   target, current_values || jsonb_build_object('calculation_formulas', previous_formulas)));
 update individualidades_private.character_sheets set
   health_current=health_current + (maximums_after[1] - maximums_before[1]),
   stamina_current=stamina_current + (maximums_after[2] - maximums_before[2])
 where sheet_id=target and (health_current is not null or stamina_current is not null);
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
 if changes ? 'removeId' then delete from individualidades_private.techniques where sheet_id=target and id=rid; if not found then raise exception 'Record unavailable.' using errcode='22023'; end if; update individualidades_private.character_sheets set calculation_formulas=coalesce((select jsonb_agg(f.value) from jsonb_array_elements(calculation_formulas) f(value) where f.value->>'key' not like 'technique:'||rid::text||':%'),'[]'::jsonb) where sheet_id=target;
 else perform individualidades_private.validate_edit_object(obj,array['id','name','description','grade','action','range','duration','resistance','recharge','cost','archetype','effect_attribute','area','targets','requirements','payment','trigger','timing','closure','construction_review','construction','configuration']);
 if not obj ? 'configuration' then obj:=jsonb_set(obj,'{configuration}',coalesce((select configuration from individualidades_private.techniques where sheet_id=target and id=rid),'null'::jsonb)); end if;
 if not individualidades_private.validate_technique_configuration(obj->'configuration') then raise exception 'Invalid technique configuration.' using errcode='22023'; end if;
 if obj->'configuration'->>'attack_item_id' is not null and not exists(select 1 from individualidades_private.equipment e where e.sheet_id=target and e.id=(obj->'configuration'->>'attack_item_id')::uuid) then raise exception 'Attack item unavailable.' using errcode='22023'; end if;
 if not obj ? 'construction' then obj:=jsonb_set(obj,'{construction}',coalesce((select construction from individualidades_private.techniques where sheet_id=target and id=rid),'null'::jsonb)); end if;
 if not individualidades_private.validate_technique_sources(target,obj->'construction',obj->>'grade') then raise exception 'Invalid construction.' using errcode='22023'; end if;
if obj ? 'archetype' and jsonb_typeof(obj->'archetype') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'effect_attribute' and jsonb_typeof(obj->'effect_attribute') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'area' and jsonb_typeof(obj->'area') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'targets' and jsonb_typeof(obj->'targets') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'requirements' and jsonb_typeof(obj->'requirements') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'payment' and jsonb_typeof(obj->'payment') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'trigger' and jsonb_typeof(obj->'trigger') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'timing' and jsonb_typeof(obj->'timing') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'closure' and jsonb_typeof(obj->'closure') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'construction_review' and jsonb_typeof(obj->'construction_review') not in ('string','null') then raise exception 'Invalid request.' using errcode='22023'; end if;
 if obj ? 'name' and jsonb_typeof(obj->'name') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'description' and jsonb_typeof(obj->'description') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'grade' and jsonb_typeof(obj->'grade') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'action' and jsonb_typeof(obj->'action') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'range' and jsonb_typeof(obj->'range') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'duration' and jsonb_typeof(obj->'duration') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'resistance' and jsonb_typeof(obj->'resistance') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'recharge' and jsonb_typeof(obj->'recharge') <> 'string' then raise exception 'Invalid request.' using errcode='22023'; end if;
if obj ? 'cost' and jsonb_typeof(obj->'cost') <> 'number' then raise exception 'Invalid request.' using errcode='22023'; end if;
 insert into individualidades_private.techniques select (jsonb_populate_record(null::individualidades_private.techniques,'{"name":"","description":"","grade":"","action":"","range":"","duration":"","resistance":"","recharge":"","cost":0}'::jsonb||obj||jsonb_build_object('sheet_id',target,'created_at',now()))).* on conflict(sheet_id,id) do update set name=excluded.name,description=excluded.description,grade=excluded.grade,action=excluded.action,range=excluded.range,duration=excluded.duration,resistance=excluded.resistance,recharge=excluded.recharge,cost=excluded.cost,archetype=excluded.archetype,effect_attribute=excluded.effect_attribute,area=excluded.area,targets=excluded.targets,requirements=excluded.requirements,payment=excluded.payment,trigger=excluded.trigger,timing=excluded.timing,closure=excluded.closure,construction_review=excluded.construction_review,construction=excluded.construction,configuration=excluded.configuration; end if;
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
end $$;
