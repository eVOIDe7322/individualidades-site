import assert from 'node:assert/strict';
import test from 'node:test';
import {readFileSync} from 'node:fs';
import {formatAbilityText,buildFormattingOverlay} from './format-individualidades-abilities.mjs';
import {calculateDescription} from '../packages/domain/src/systems/individualidades/index.ts';
const source=JSON.parse(readFileSync('docs/sources/rq011-ability-formatting.json','utf8'));
test('reviewed overlay is reproducible, idempotent and every introduced expression is valid across progression',()=>{
 const actual=buildFormattingOverlay();
 assert.deepEqual(actual.patches,source.patches);assert.equal(actual.reviewed,191);
 let macros=0;
 for(const text of [...source.patches.flatMap(p=>p.edits.map(e=>e.after)),...source.focusEdits.map(e=>e.after)]) {
  assert.equal(formatAbilityText(text),text);
  for(const [,expression]of text.matchAll(/\{([^{}]+)\}/g)){
   macros++;
   for(const n of [1,3,6,10,12])assert.ok(calculateDescription(expression,{FOR:n,VEL:n,INT:n,CAR:n,CON:n,TEC:n,POD:n,PROF:n===1?2:4,NVL:n}),expression);
  }
 }
 assert.ok(macros>85);
});
test('conditions, dice, costs of a Technique and unknown selected attributes are not sheet attribute formulas',()=>{
 for(const text of ['Custo normal da Técnica + 2 PI.','Pré-requisito: Força 5.','CD do alvo.','0,5 × o atributo da Técnica metros.','(Força do alvo + 2)','Receba 1d4 de dano.'])assert.equal(formatAbilityText(text),text);
 assert.equal(formatAbilityText('Recupere 2d4 + Constituição PV ou 1d4 × Poder PE.'),'Recupere 2d4 + {CON} PV ou 1d4 × {POD} PE.');
 assert.equal(formatAbilityText('CD 10 + Proficiência + Carisma.'),'CD {10 + PROF + CAR}.');
});
test('Vitalidade follows the user global floor decision without rewriting the original source',()=>{
 const entry=source.patches.find(p=>p.name==='VITALIDADE AVANÇADA');
 assert.match(entry.edits[0].before,/arredondada para cima/);
 assert.match(entry.edits[0].after,/\{NVL \/ 2\}/);
 assert.equal(calculateDescription('NVL / 2',{FOR:1,VEL:1,INT:1,CAR:1,CON:1,TEC:1,POD:1,PROF:2,NVL:3}).result,1);
});
