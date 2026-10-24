import { readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = (p) => readFileSync(path.join(root,p),'utf8');
const data = JSON.parse(read('docs/sources/penpot-comments-2026-10-23.json'));
const targetEvidence = JSON.parse(read('docs/sources/penpot-comment-targets-2026-10-23.json'));
let text = read('docs/PENPOT_NOTES.md');
const pad = (n) => String(n).padStart(3,'0');
function rule(seq) {
  if ([1,2,4,18,33,34,65,71].includes(seq)) return 'UX-001';
  if ([3,8,9,10,11,12,13,14,15,16,17,21,22,23,24,25,26,27,28,29,30,31,32,37,38,39,40,41,42,43,44,45,46,47,54,55,56,57,61,62,67,68,69,74,75,76,162,172,173,174,175,180].includes(seq)) return 'UX-002';
  if ([5,6,7,36,78,79,80,170,171,179].includes(seq)) return 'UX-007';
  if ([19,20,164,165,166,167,168,169,176,177,178].includes(seq)) return 'UX-005';
  if (seq>=50 && seq<=64 || seq===35) return 'UX-002 / UX-006';
  if ([48,49].includes(seq)) return 'UX-002';
  if ([66,70,72,73,155,156,157,158,159,161].includes(seq)) return 'UX-004 / CONTENT-003';
  if (seq>=77 && seq<=84 || seq>=126 && seq<=154) return 'UX-008';
  if ([160,163].includes(seq)) return 'UX-003';
  return 'UX-003 / UX-004';
}
function feature(name) {
  if (/equipamento|treinamento|Evolução/i.test(name)) return ['equipment / character-sheet','SPEC-005 / SPEC-010 / SPEC-017','EPIC-CONTENT'];
  if (/Talentos e|talento|Personalidade|Variante/i.test(name)) return ['talents / custom-content','SPEC-009 / SPEC-010 / SPEC-017','EPIC-OPTIONS'];
  if (/Individualidade|habilidade|especialização|Atributo da Base|qualidade|defeito/i.test(name)) return ['abilities / custom-content','SPEC-003 / SPEC-010 / SPEC-017','EPIC-ABILITIES'];
  if (/Técnic|Technique|Modificação|modification|Grau|Construção/i.test(name)) return ['techniques / custom-content','SPEC-003 / SPEC-010 / SPEC-011 / SPEC-017','EPIC-TECHNIQUES'];
  if (/condição|Damage defenses|Resource temporary|Ficha geral/i.test(name)) return ['character-sheet','SPEC-005 / SPEC-017','EPIC-SHEET'];
  return ['shared/ui / character-sheet','SPEC-005 / SPEC-017','EPIC-SHEET'];
}
for (const thread of data.threads) {
  const id = 'PENPOT-' + pad(thread.seq);
  const start = text.indexOf('## ' + id + '\n');
  const next = text.indexOf('\n## PENPOT-',start+1);
  let section = text.slice(start,next===-1 ? text.length : next);
  const [feat,spec,epic] = feature(thread.boardName || '');
  const target = targetEvidence.targets.find((item) => item.seq === thread.seq);
  if (target && !section.includes('- Target/Node:')) {
    section = section.replace('\n- Thread:', '\n- Target/Node: ' + target.targetName + ' — ' + target.targetShapeId + ' (guia complementar; validar existência atual no MCP antes de implementar).\n- Thread:');
  }
  section = section.replace(/^- Feature:.*$/m,'- Feature: ' + feat + '.')
    .replace(/^- Business Rules relacionadas:.*$/m,'- Business Rules relacionadas: ' + rule(thread.seq) + '; DESIGN-003/004' + (/CALCULATION/.test(section) ? '; CALC-001/002' : '') + '.')
    .replace(/^- SPEC relacionada:.*$/m,'- SPEC relacionada: ' + spec + '.')
    .replace(/^- RQ futuro:.*$/m,'- RQ futuro: a definir após SPEC, no ' + epic + ' de [ROADMAP](ROADMAP.md); não confundir com RQ externo do comentário.');
  const decision = ({2:'DECISION-026',52:'DECISION-029',105:'DECISION-029',108:'DECISION-027',139:'DECISION-027',161:'DECISION-025',162:'DECISION-025'})[thread.seq];
  if (decision && !section.includes('- Decisão vinculada:')) section = section.replace('\nComentário original:', '\n- Decisão vinculada: ' + decision + '.\n\nComentário original:');
  text = text.slice(0,start)+section+(next===-1?'':text.slice(next));
}
text = text.replace(/^> $/gm,'>');
writeFileSync(path.join(root,'docs/PENPOT_NOTES.md'),text,'utf8');
console.log('Penpot traceability refreshed from captured board context; original comments remain preserved in source JSON.');
