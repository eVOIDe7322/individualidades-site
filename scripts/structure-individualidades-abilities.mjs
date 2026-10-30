// RQ-013: build-time editorial mapping to the existing admin form; never runtime NLP.
import {readFileSync,writeFileSync} from 'node:fs';
import {individualidadesContentDefinitionSchema} from '../packages/contracts/src/systems/individualidades/index.ts';
const keys=['activation','frequency','range','duration','resource','resistance'];
const stripRequirement=text=>text.replace(/^Pré-requisitos?:\s*/i,'').trim();
const append=(old,text)=>old&&old.toLocaleLowerCase('pt-BR').includes(text.toLocaleLowerCase('pt-BR'))?old:[old,text].filter(Boolean).join(' ');

export function structureDefinition(input) {
 const result=structuredClone(input),removed=[];
 result.requirements=stripRequirement(result.requirements);
 let body=result.description.trim();
 for(let n=0;n<20;n++) {
  const first=body.match(/^(.+?\.(?=\s|$)|.+$)/s)?.[0];
  if(!first)break;
  let key,value=first;
  if(/^Pré-requisitos?:/i.test(first)) {result.requirements=append(result.requirements,stripRequirement(first));key='requirements';}
  else if(/^Enfoque:/.test(first)) {result.requirements=append(result.requirements,first);key='requirements';}
  else if(/^(?:Passiva|Passiva; reação para repetir a rolagem|Ação (?:bônus|livre|padrão|completa)(?: no próprio turno)?|Reação(?: ou parte (?:da|de uma) defesa| própria)?|Parte (?:do|da|de) .{1,85}|Ativação: .{1,100}|Preparação: .{1,60})\.$/.test(first)) {key='activation';value=first.replace(/^Ativação:\s*/,'');}
  else if(/^(?:Custo: .+|Custo normal .+|Sem custo(?: adicional| de Estamina)?|Sem custo para o bônus; 2 PI para repetir|\d+ PI da defesa \+ custo normal da técnica \+ \d+ PI|\d+\s*(?:PI|PE|Estamina)(?: adicional| adicionais| da barreira \+ \d+ PI)?)\.$/.test(first)) {key='resource';value=first.replace(/^Custo:\s*/,'');}
  else if(/^(?:Usos?(?: por Cena)?:|Recarga:)/.test(first)) {key='frequency';value=first.replace(/^Usos?:\s*/,'');}
  else break;
  if(key!=='requirements')result.details[key]=append(result.details[key],value);
  removed.push({text:first,field:key});body=body.slice(first.length).trimStart();
 }
 if(!body)throw Error('Metadata cannot replace the whole effect: '+input.name);
 result.description=body[0].toLocaleUpperCase('pt-BR')+body.slice(1);
 // Contextual constraints remain in the effect; copied field values never remove clauses.
 const ranges=[...body.matchAll(/\ba até \{[^}]+\} metros(?: de um aliado)?/g)].map(m=>m[0].slice(2));
 for(const match of body.matchAll(/\b[Pp]ercorra até \{[^}]+\} metros/g))ranges.push('Movimento: '+match[0].replace(/^[Pp]ercorra /,''));
 if(ranges.length)result.details.range=append(result.details.range,[...new Set(ranges)].join('; ')+'.');
 const durations=[...body.matchAll(/(?:até o (?:fim|início) (?:do|da) (?:seu |sua )?(?:próximo |próxima |primeiro |segundo |terceiro )?(?:turno|Cena|combate|cena|rodada)(?: de cada beneficiado| deles| delas)?|por [123] rodadas)/g)].map(m=>m[0]);
 if(durations.length)result.details.duration=append(result.details.duration,[...new Set(durations)].join('; ')+'.');
 const resistances=[...body.matchAll(/(?:Fortitude|Vontade|Reflexo)(?: do alvo)? contra CD (?:\{[^}]+\}|\d+)/g)].map(m=>m[0]);
 if(resistances.length)result.details.resistance=append(result.details.resistance,[...new Set(resistances)].join('; ')+'.');
 if(!result.details.activation){const trigger=body.match(/^(Antes da iniciativa|No início do combate|Ao entrar em combate|Em um acerto crítico|Após um crítico|Como ação (?:bônus|padrão)),/);if(trigger)result.details.activation=trigger[1]+'.';}
 if(!result.details.frequency){const frequency=body.match(/^Uma vez por (?:turno|rodada|Cena|combate|descanso longo),/i);if(frequency)result.details.frequency=frequency[0].slice(0,-1)+'.';}
 if(input.name==='RESISTÊNCIA TREINADA')result.details.frequency='Repetição: uma vez por combate.';
 for(const key of keys)if(result.details[key])result.details[key]=result.details[key][0].toLocaleUpperCase('pt-BR')+result.details[key].slice(1);
 individualidadesContentDefinitionSchema.parse(result);
 return {definition:result,removed};
}

// Exact metadata from current PDF pp. 28–29, 35–36, 42–43. Effects remain reviewed summaries.
function basicMetadata(item) {
 const {specialization,minimum_level:level}=item.definition;
 const metadata={activation:'Passiva.',resource:'Sem custo adicional.'};
 if(['ofensiva','suporte'].includes(specialization)&&[5,7].includes(level))metadata.frequency='Uma vez por turno.';
 if(level===12){metadata.frequency='Uma vez por combate.';if(specialization==='tatica'){metadata.duration='3 rodadas.';metadata.frequency+=' Durante a ativação, uma vez por rodada.';}}
 if(specialization==='tatica'&&level===7){metadata.activation='Reação ou parte de uma defesa.';metadata.resource='2 PI.';}
 if(specialization==='tatica'&&level===9){metadata.activation='Reação.';metadata.resource='4 PI.';metadata.frequency='Uma vez por combate.';}
 if(['ofensiva','suporte'].includes(specialization)&&level===9){metadata.activation='Ação bônus.';metadata.resource=specialization==='ofensiva'?'Custo normal da técnica + 2 PI.':'Custo normal da aplicação + 2 PI.';metadata.frequency='Recarga: 3 turnos.';}
 return metadata;
}

export function structuredSourceItems() {
 const initial=JSON.parse(readFileSync('docs/sources/rq007-individualidades-catalog.json','utf8'));
 const basics=JSON.parse(readFileSync('docs/sources/rq008-basic-ability-seed-2026-10-28.json','utf8'));
 const overlay=JSON.parse(readFileSync('docs/sources/rq011-ability-formatting.json','utf8'));
 const items=structuredClone([...initial.items.filter(i=>['ability','talent'].includes(i.content_type)),...basics.items]);
 for(const item of items)for(const edit of overlay.patches.find(p=>p.id===item.id)?.edits??[]) {if(edit.path.length===1)item.definition[edit.path[0]]=edit.after;else item.definition.details[edit.path[1]]=edit.after;}
 return {source_hash:initial.source_hash,items};
}

export function buildStructuredOverlay() {
 const {source_hash,items}=structuredSourceItems(),patches=[];
 for(const item of items){
  const before=item.definition;
  const {definition:after,removed}=structureDefinition(before);
  if(item.content_type==='basic_ability')after.details={...after.details,...basicMetadata(item)};
  individualidadesContentDefinitionSchema.parse(after);
  const edits=[];
  for(const key of ['description','requirements'])if(before[key]!==after[key])edits.push({path:[key],before:before[key],after:after[key]});
  for(const key of keys)if((before.details[key]??null)!==(after.details[key]??null))edits.push({path:['details',key],before:before.details[key]??null,after:after.details[key]??null});
  const guards=[...['description','requirements'].map(key=>({path:[key],before:before[key]})),...keys.map(key=>({path:['details',key],before:before.details[key]??null}))];
  if(edits.length)patches.push({id:item.id,content_type:item.content_type,name:before.name,source_page:item.source_page,guards,edits,removed});
 }
 return {source_hash,reviewed:items.length,formFields:['description','requirements',...keys],basicMetadataPages:[28,29,35,36,42,43],patches};
}
if(process.argv[1]?.replaceAll('\\','/').endsWith('/structure-individualidades-abilities.mjs')) {
 const report=buildStructuredOverlay();writeFileSync('docs/sources/rq013-structured-abilities.json',JSON.stringify(report,null,2)+'\n');
 console.log(JSON.stringify({reviewed:report.reviewed,changedItems:report.patches.length,byType:Object.fromEntries(['ability','talent','basic_ability'].map(t=>[t,report.patches.filter(p=>p.content_type===t).length]))}));
}
