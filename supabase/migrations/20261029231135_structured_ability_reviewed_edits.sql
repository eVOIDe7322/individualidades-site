-- RQ-013: editorial DATA ONLY. Existing admin-form fields; schema/grants/RLS unchanged.
-- Before/after provenance: docs/sources/rq013-reviewed-existing-edits.json.
-- Preserve edits as a coherent bundle. No synthetic author/publication receipt.
do $rq013$
declare patch jsonb; edit jsonb; guard jsonb; item content_private.items%rowtype; next_definition jsonb; field_path text[]; conflict boolean; changed integer:=0; skipped integer:=0;
begin
 for patch in select value from jsonb_array_elements($manifest$[{"id":"873f689d-5ea5-4934-a5bf-5ae356ba5813","content_type":"ability","name":"ATAQUE OPORTUNO","guards":[{"path":["description"],"before":"Enfoque: Duelista. Acrescente 1d4 de dano a um alvo atingido por um ataque da Individualidade. Mantenha o tipo de dano do ataque."},{"path":["requirements"],"before":""},{"path":["details","activation"],"before":"Passiva."},{"path":["details","frequency"],"before":null},{"path":["details","range"],"before":null},{"path":["details","duration"],"before":null},{"path":["details","resource"],"before":"Uma vez por turno"},{"path":["details","resistance"],"before":null}],"edits":[{"path":["description"],"before":"Enfoque: Duelista. Acrescente 1d4 de dano a um alvo atingido por um ataque da Individualidade. Mantenha o tipo de dano do ataque.","after":"Acrescente 1d4 de dano a um alvo atingido por um ataque da Individualidade. Mantenha o tipo de dano do ataque."},{"path":["requirements"],"before":"","after":"Enfoque: Duelista."},{"path":["details","frequency"],"before":null,"after":"Uma vez por turno."},{"path":["details","resource"],"before":"Uma vez por turno","after":"Sem custo adicional."}]},{"id":"7bf18a34-22e6-44b9-ab4a-9d79d7b1b2ee","content_type":"ability","name":"AJUSTE FINO","guards":[{"path":["description"],"before":"Receba +3 em perícias para controlar aplicações delicadas da Individualidade, usando o atributo normal da tarefa. Uma vez por Cena, repita um desses testes após falhar e use o melhor. Não beneficia ataques, defesas, resistências ou CD."},{"path":["requirements"],"before":""},{"path":["details","activation"],"before":"Passiva"},{"path":["details","frequency"],"before":null},{"path":["details","range"],"before":null},{"path":["details","duration"],"before":null},{"path":["details","resource"],"before":null},{"path":["details","resistance"],"before":null}],"edits":[{"path":["details","activation"],"before":"Passiva","after":"Passiva."},{"path":["details","frequency"],"before":null,"after":"Repetição dos testes: uma vez por Cena."},{"path":["details","resource"],"before":null,"after":"Sem custo adicional."}]},{"id":"e3085907-4e8f-4eef-a3cf-6d9d5fc161ef","content_type":"basic_ability","name":"Foco Ofensivo","guards":[{"path":["description"],"before":"+1 ataque, +1 CD ou +3 em perícia de execução."},{"path":["requirements"],"before":""},{"path":["details","activation"],"before":"Uma vez por turno"},{"path":["details","frequency"],"before":null},{"path":["details","range"],"before":null},{"path":["details","duration"],"before":null},{"path":["details","resource"],"before":null},{"path":["details","resistance"],"before":null}],"edits":[{"path":["details","activation"],"before":"Uma vez por turno","after":"Passiva."},{"path":["details","frequency"],"before":null,"after":"Uma vez por turno."},{"path":["details","resource"],"before":null,"after":"Sem custo adicional."}]}]$manifest$::jsonb) loop
  select * into item from content_private.items where id=(patch->>'id')::uuid and system_id='individualidades' and owner_id is null and content_type=patch->>'content_type' for update;
  if not found then raise exception 'RQ013 expected official content missing: %',patch->>'id'; end if;
  conflict:=false;
  for guard in select value from jsonb_array_elements(patch->'guards') loop
   field_path:=array(select jsonb_array_elements_text(guard->'path'));
   if (item.definition #>> field_path) is distinct from (guard->>'before') and not exists(select 1 from jsonb_array_elements(patch->'edits') as candidate(value) where candidate.value->'path'=guard->'path' and (item.definition #>> field_path) is not distinct from (candidate.value->>'after')) then conflict:=true; end if;
  end loop;
  if conflict then skipped:=skipped+1; raise notice 'RQ013 retained edited entry: %',item.id; continue; end if;
  next_definition:=item.definition;
  for edit in select value from jsonb_array_elements(patch->'edits') loop
   field_path:=array(select jsonb_array_elements_text(edit->'path'));
   next_definition:=jsonb_set(next_definition,field_path,to_jsonb(edit->>'after'),true);
  end loop;
  if next_definition is distinct from item.definition then
   if not individualidades_private.validate_content(item.content_type,next_definition) then raise exception 'RQ013 invalid definition: %',item.id; end if;
   update content_private.items set definition=next_definition,version=version+1,updated_at=now() where id=item.id;
   changed:=changed+1;
  end if;
 end loop;
 raise notice 'RQ013 structured % entries; preserved % independently edited entries',changed,skipped;
end $rq013$;
