// RQ-012: reviewed training overlay; never rewrites the initial catalog or PDF.
import {readFileSync,writeFileSync} from 'node:fs';
import {formatAbilityText} from './format-individualidades-abilities.mjs';
import {individualidadesContentDefinitionSchema} from '../packages/contracts/src/systems/individualidades/index.ts';

export function formatTrainingText(text) {
 return formatAbilityText(text
  .replace('igual a Constituição.','igual a {CON}.')
  .replace('5 × seu nível atual','{5 * NVL}')
  .replace('CD 10 + sua Proficiência + seu Poder','CD {10 + PROF + POD}')
 );
}
export function buildTrainingOverlay() {
 const source=JSON.parse(readFileSync('docs/sources/rq007-individualidades-catalog.json','utf8'));
 const entries=source.items.filter(item=>item.content_type==='training');
 const patches=[];
 for(const item of entries) {
  const before=item.definition.description,after=formatTrainingText(before);
  individualidadesContentDefinitionSchema.parse({...item.definition,description:after});
  if(before!==after)patches.push({id:item.id,content_type:'training',name:item.definition.name,source_page:item.source_page,edits:[{path:['description'],before,after}]});
 }
 return {source_hash:source.source_hash,reviewed:entries.length,patches,contextualValues:'Coordination distance is calculated for each participant separately. Technique grade, Reserve grade, previous purchases, die rolls and prerequisite thresholds remain contextual/literal.'};
}
if(process.argv[1]?.replaceAll('\\','/').endsWith('/format-individualidades-training.mjs')) {
 const result=buildTrainingOverlay();
 writeFileSync('docs/sources/rq012-training-formatting.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({reviewed:result.reviewed,formatted:result.patches.length}));
}
