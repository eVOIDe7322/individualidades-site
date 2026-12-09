import assert from 'node:assert/strict';
import test from 'node:test';
import {readFileSync} from 'node:fs';
import {formatTrainingText,buildTrainingOverlay} from './format-individualidades-training.mjs';
import {calculateDescription, individualidadesTrainingHealthBonus, individualidadesTrainingStaminaBonus} from '../packages/domain/src/systems/individualidades/index.ts';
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

test("V1.0 derives PV and PE from official training purchases", () => {
  const source = JSON.parse(readFileSync("docs/sources/rq028-v10-changes.json", "utf8"));
  const { items } = JSON.parse(readFileSync("docs/sources/rq027-v09-individualidades-catalog.json", "utf8"));
  const vitality = items.find(item => item.definition.name === "Vitalidade Exponencial");
  const toughSkin = items.find(item => item.definition.name === "Casca Grossa");
  const reserveId = source.training["Reserva de Fôlego"].id;
  const trainings = ["vitality", "tough-skin", "r1", "r2", "r3", "r4", "r5", "custom"].map(id => ({ id }));
  const content = [
    { instance_id: "vitality", content_type: "training", catalog_item_id: vitality.id },
    { instance_id: "tough-skin", content_type: "training", catalog_item_id: toughSkin.id },
    ...["r1", "r2", "r3", "r4", "r5", "removed"].map(instance_id => ({ instance_id, content_type: "training", catalog_item_id: reserveId })),
    { instance_id: "custom", content_type: "training", catalog_item_id: null },
  ];

  assert.equal(individualidadesTrainingHealthBonus(trainings, content, 5, 4), 22);
  assert.equal(individualidadesTrainingStaminaBonus(trainings, content), 8);
  assert.equal(individualidadesTrainingStaminaBonus([{ id: "r1" }, { id: "custom" }], content), 2);
  assert.equal(individualidadesTrainingStaminaBonus([{ id: "custom" }], content), 0);
});
