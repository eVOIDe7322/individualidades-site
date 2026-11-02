SET local check_function_bodies = off;

CREATE OR REPLACE FUNCTION individualidades_private.validate_technique_configuration (
  value jsonb
)
  RETURNS boolean
  LANGUAGE plpgsql
  IMMUTABLE
  SET search_path TO ''
  AS $function$
declare k text; v jsonb;
begin
 if value is null or value='null'::jsonb then return true; end if;
 if jsonb_typeof(value)<>'object' or octet_length(value::text)>100000 or (select count(*) from jsonb_object_keys(value)) not between 31 and 33 or exists(select 1 from jsonb_object_keys(value) as candidate(key) where candidate.key not in ('extreme_consequence','reserve_active') and not candidate.key=any(array['version','range_mode','resolution','target_kind','duration_kind','payment_kind','application','equivalent','passive_mode','area_form','damage_type','movement_mode','benefit_test','control_direction','reaction_count','frequency','maintenance_interval','attack_item_id','attack_name','attack_damage','attack_source','cost_mode','efficiency','efficiency_source','manual_potent_cost','manual_extreme_cost','manual_result','manual_potent_result','manual_extreme_result','manual_reason','review_fields'])) or not value ?& array['version','range_mode','resolution','target_kind','duration_kind','payment_kind','application','equivalent','passive_mode','area_form','damage_type','movement_mode','benefit_test','control_direction','reaction_count','frequency','maintenance_interval','attack_item_id','attack_name','attack_damage','attack_source','cost_mode','efficiency','efficiency_source','manual_potent_cost','manual_extreme_cost','manual_result','manual_potent_result','manual_extreme_result','manual_reason','review_fields'] then return false; end if;
 for k,v in select * from jsonb_each(value) loop
 case k
 when 'version' then if v<>'1'::jsonb then return false; end if;
 when 'range_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('distance','body','personal','touch','attack','manual')) then return false; end if;
 when 'resolution' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('attack','resistance','none','manual')) then return false; end if;
 when 'target_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('self','creature','ally','position','area','object','manual')) then return false; end if;
 when 'duration_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('instant','lasting','sustained','concentrated','permanent','manual')) then return false; end if;
 when 'payment_kind' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('consumption','reserve','continuous','manual')) then return false; end if;
 when 'application' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('damage','barrier','rd','support','movement','control','healing','structure','manual')) then return false; end if;
 when 'equivalent' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('disparo','barreira','reforco','suporte','mobilidade','cura','controle','criacao')) then return false; end if;
 when 'passive_mode' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('natural','reserve','conditional','reactive','automatic')) then return false; end if;
 when 'reserve_active' then if jsonb_typeof(v)<>'boolean' then return false; end if;
 when 'area_form' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('Raio','Linha','Cone')) then return false; end if;
 when 'control_direction' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'string' or v#>>'{}' not in ('push','pull','both','manual')) then return false; end if;
 when 'damage_type' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>160 then return false; end if;
 when 'movement_mode' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'benefit_test' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'frequency' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'maintenance_interval' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'attack_name' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>160 then return false; end if;
 when 'attack_damage' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'attack_source' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'efficiency_source' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'manual_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'manual_potent_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'manual_extreme_result' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>4000 then return false; end if;
 when 'extreme_consequence' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'manual_reason' then if jsonb_typeof(v)<>'string' or length(v#>>'{}')>1000 then return false; end if;
 when 'cost_mode' then if v not in ('"standard"'::jsonb,'"manual"'::jsonb) then return false; end if;
 when 'reaction_count','efficiency' then if jsonb_typeof(v)<>'number' or (v#>>'{}')::numeric<>trunc((v#>>'{}')::numeric) or (v#>>'{}')::numeric not between (case when k='reaction_count' then 1 else 0 end) and (case when k='reaction_count' then 3 else 32 end) then return false; end if;
 when 'manual_potent_cost','manual_extreme_cost' then if v<>'null'::jsonb and (jsonb_typeof(v)<>'number' or (v#>>'{}')::numeric<>trunc((v#>>'{}')::numeric) or (v#>>'{}')::numeric not between 0 and 2147483647) then return false; end if;
 when 'attack_item_id' then if v<>'null'::jsonb then if jsonb_typeof(v)<>'string' then return false; end if; perform (v#>>'{}')::uuid; end if;
 when 'review_fields' then if jsonb_typeof(v)<>'array' or jsonb_array_length(v)>8 or exists(select 1 from jsonb_array_elements(v) f where f not in ('"range_mode"'::jsonb,'"resolution"'::jsonb,'"target_kind"'::jsonb,'"duration_kind"'::jsonb,'"payment_kind"'::jsonb,'"application"'::jsonb,'"attack"'::jsonb,'"modifications"'::jsonb)) or (select count(distinct f) from jsonb_array_elements(v) f)<>jsonb_array_length(v) then return false; end if;
 else return false;
 end case;
 end loop;
 if (value->>'efficiency')::integer>0 and length(btrim(value->>'efficiency_source'))=0 then return false; end if;
 return true;
exception when others then return false;
end $function$;
