import assert from 'node:assert/strict';
import test from 'node:test';
import {readFileSync} from 'node:fs';
import {buildStructuredOverlay,structuredSourceItems,structureDefinition} from './structure-individualidades-abilities.mjs';
import {calculateDescription} from '../packages/domain/src/systems/individualidades/index.ts';
const report=JSON.parse(readFileSync('docs/sources/rq013-structured-abilities.json','utf8'));
const {items}=structuredSourceItems();
function applied(item){const value=structuredClone(item.definition);for(const edit of report.patches.find(p=>p.id===item.id)?.edits??[]){if(edit.path.length===1)value[edit.path[0]]=edit.after;else value.details[edit.path[1]]=edit.after;}return value;}
test('174 entries reviewed; structured overlay is reproducible and only touches existing textual form fields',()=>{
 assert.deepEqual(buildStructuredOverlay(),report);assert.equal(items.length,174);assert.equal(report.patches.length,159);
 for(const patch of report.patches)for(const edit of patch.edits)assert.ok(['description','requirements'].includes(edit.path[0])||edit.path[0]==='details'&&['activation','frequency','range','duration','resource','resistance'].includes(edit.path[1]));
});
test('the full effect suffix and every formula survive moving the metadata to fields',()=>{
 for(const item of items){
  const patch=report.patches.find(p=>p.id===item.id),result=applied(item);
  if(patch){let suffix=item.definition.description;for(const removed of patch.removed){assert.ok(suffix.startsWith(removed.text));suffix=suffix.slice(removed.text.length).trimStart();}assert.equal(result.description,suffix[0].toLocaleUpperCase('pt-BR')+suffix.slice(1));}
  const source=JSON.stringify(item.definition),target=JSON.stringify(result);
  for(const [macro,expression] of source.matchAll(/\{([^{}]+)\}/g)){assert.ok(target.includes(macro),item.definition.name+' '+macro);assert.ok(calculateDescription(expression,{FOR:3,VEL:3,INT:3,CAR:3,CON:3,TEC:3,POD:3,PROF:2,NVL:3}));}
  assert.equal(structureDefinition(result).definition.description,result.description);
 }
});
test('compound reactions, conditional paid repetition, resource costs and unknown action types remain faithful',()=>{
 const find=name=>applied(items.find(i=>i.definition.name===name));
 assert.equal(find('TÉCNICA REFLEXA').details.resource,'2 PI da defesa + custo normal da técnica + 3 PI.');
 assert.equal(find('RESISTÊNCIA TREINADA').details.resource,'Sem custo para o bônus; 2 PI para repetir.');
 assert.equal(find('RESISTÊNCIA TREINADA').details.frequency,'Repetição: uma vez por combate.');
 assert.match(find('IMPULSO TÁTICO').details.range,/^Movimento:/);
 assert.equal(find('COMBATENTE MARCIAL').details.activation,undefined,'do not invent activation');
 assert.equal(find('IMPACTO AMPLIFICADO').requirements,'Golpes de Pressão. Enfoque: Vanguarda.');
});
