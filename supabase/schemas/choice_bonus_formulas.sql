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
