SET local check_function_bodies = off;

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
  result:=jsonb_set(result,'{content}',(result->'content')||jsonb_build_array(jsonb_build_object('instance_id',binding.instance_id,'content_type',kind,'catalog_item_id',binding.official_item_id,'origin',case when binding.official_item_id is null then 'CUSTOM' else 'OFFICIAL' end,'version',binding.resolved_version,'definition',definition)));
  if binding.official_item_id is null then continue; end if;
  if kind in ('variant','personality') then result:=jsonb_set(result,array['values',kind],definition->'name');
  else
   select jsonb_agg(case when r->>'id'=binding.instance_id::text then r||jsonb_build_object('name',definition->>'name')||case when kind in ('talent','ability') then jsonb_build_object('description',definition->>'description','source',definition->>'reference') when kind='condition' then jsonb_build_object('effect',definition->>'description') else '{}'::jsonb end else r end) into records from jsonb_array_elements(result->collection) r;
   result:=jsonb_set(result,array[collection],records);
  end if;
 end loop;
 -- Official nested references follow the same current catalog; CUSTOM is an independent snapshot.
 result:=jsonb_set(result,'{techniques}',coalesce((
  select jsonb_agg(case when t->'construction' is null or t->'construction'='null'::jsonb then t else
   jsonb_set(t,'{construction,modifications}',coalesce((
    select jsonb_agg(case when i.id is null then m else m||jsonb_build_object('name',i.definition->>'name','description',i.definition->>'description','category',i.definition->>'category','cost',i.definition->'cost','version',i.version) end order by ord)
    from jsonb_array_elements(t#>'{construction,modifications}') with ordinality ms(m,ord)
    left join content_private.items i on i.id=(m->>'catalog_id')::uuid and i.system_id='individualidades' and i.content_type='modification' and i.owner_id is null and m->>'origin'='OFFICIAL'
   ),'[]'::jsonb)) end order by seq)
  from jsonb_array_elements(result->'techniques') with ordinality ts(t,seq)
 ),'[]'::jsonb));
 return result;
end $function$;
