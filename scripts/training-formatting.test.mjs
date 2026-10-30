import assert from 'node:assert/strict';
import test from 'node:test';
import {readFileSync} from 'node:fs';
import {formatTrainingText,buildTrainingOverlay} from './format-individualidades-training.mjs';
import {calculateDescription} from '../packages/domain/src/systems/individualidades/index.ts';
const manifest=JSON.parse(readFileSync('docs/sources/rq012-training-formatting.json','utf8'));
test('all 18 trainings are reviewed and the nine eligible definitions have reproducible expressions',()=>{
 const actual=buildTrainingOverlay();assert.deepEqual(actual,manifest);assert.equal(actual.reviewed,18);assert.equal(actual.patches.length,9);
 for(const patch of actual.patches){assert.equal(patch.content_type,'training');assert.equal(patch.edits.length,1);
  const text=patch.edits[0].after;assert.equal(formatTrainingText(text),text);
  for(const [,expression] of text.matchAll(/\{([^}]+)\}/g))assert.ok(calculateDescription(expression,{FOR:3,VEL:3,INT:3,CAR:3,CON:3,TEC:3,POD:3,PROF:2,NVL:3}));
 }
});
test('purchase counts, Reserve grade, costs, prerequisites, dice and the other participant remain contextual',()=>{
 const original=JSON.parse(readFileSync('docs/sources/rq007-individualidades-catalog.json','utf8')).items;
 const reserve=original.find(i=>i.content_type==='training'&&i.definition.name==='Expansão de Reserva').definition.description;
 assert.equal(formatTrainingText(reserve),reserve);
 const coordination=manifest.patches.find(p=>p.name==='Treino de Coordenação').edits[0];
 assert.match(coordination.after,/calculada para cada participante/);
 assert.match(coordination.after,/Pré-requisitos: Técnica 6/);
 assert.match(manifest.patches.find(p=>p.name==='Especialista em Resgate').edits[0].after,/receba 1d8/);
});
