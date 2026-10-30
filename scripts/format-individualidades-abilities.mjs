// RQ-011: reviewed editorial overlay. Originals and PDF are never rewritten.
import { readFileSync, writeFileSync, existsSync } from "node:fs";
import { calculateDescription } from "../packages/domain/src/systems/individualidades/index.ts";
import { individualidadesContentDefinitionSchema } from "../packages/contracts/src/systems/individualidades/index.ts";

const attributes = { Força:"FOR", Velocidade:"VEL", Inteligência:"INT", Carisma:"CAR", Constituição:"CON", Técnica:"TEC", Poder:"POD" };
const values = { FOR:3,VEL:3,INT:3,CAR:3,CON:3,TEC:3,POD:3,PROF:2,NVL:3 };
const canonical = text => text.replace(/Bônus de Proficiência|bônus de proficiência|Proficiência|proficiência/g,"PROF").replace(/Força|Velocidade|Inteligência|Carisma|Constituição|Técnica|Poder/g,word=>attributes[word]);
const macro = text => `{${canonical(text)}}`;
const atom = "(?:\\d+(?:[.,]\\d+)?|Bônus de Proficiência|bônus de proficiência|Proficiência|proficiência|Força|Velocidade|Inteligência|Carisma|Constituição|Técnica|Poder)";
const arithmetic = new RegExp(`\\b${atom}(?:\\s*[+×*/−-]\\s*${atom})+`,"g");
const outside = (text, operation) => text.split(/(\{[^}]*\})/g).map(part=>part.startsWith("{")?part:operation(part)).join("");

export function formatAbilityText(text) {
  // Explicit exceptions are editorial, not a general natural-language rules engine.
  text = outside(text,part=>part
    .replace("Receba +1 PV por nível.","Receba +{NVL} PV.")
    .replace("aumentam em 2 por nível.","aumentam em {2 * NVL}.")
    // The user's global floor instruction supersedes the historical ceil wording.
    .replace("aumentam em metade do seu nível, arredondada para cima.","aumentam em {NVL / 2}.")
    .replace("até a metade do seu bônus de proficiência","até {PROF / 2}")
    .replace(/Metade do Bônus de Proficiência|metade do Bônus de Proficiência, arredondada para baixo|metade da proficiência|metade do seu bônus de proficiência/g,"{PROF / 2}")
    .replace("Receba o seu bônus de proficiência em perícias adicionais","Receba {PROF} perícias adicionais")
    .replace("usos iguais ao Bônus de Proficiência","usos iguais a {PROF}")
    .replace("Usos: Bônus de Proficiência por", "Usos: {PROF} por")
  );
  text = outside(text,part=>part.replace(/\[[^\]]+\]|\([^()]*(?:\([^()]*\)[^()]*)*\)/g,block=>{
    const expression=block.slice(1,-1).replaceAll("[","(").replaceAll("]",")");
    const normalized=canonical(expression);
    return /FOR|VEL|INT|CAR|CON|TEC|POD|PROF|NVL/.test(normalized)&&calculateDescription(normalized,values)?`{${normalized}}`:block;
  }));
  text = outside(text,part=>part.replace(arithmetic,(expression,index)=>{
    if (/[Cc]usto(?: normal)? (?:da |de )?$/.test(part.slice(0,index))) return expression;
    const normalized=canonical(expression);
    return /\b(?:FOR|VEL|INT|CAR|CON|TEC|POD|PROF|NVL)\b/.test(normalized)&&calculateDescription(normalized,values)?macro(expression):expression;
  }));
  text = outside(text,part=>part
    .replace(/até Proficiência\b/g,"até {PROF}")
    .replace(/acrescente Proficiência\b/g,"acrescente {PROF}")
    .replace(/acrescente Força ao dano/g,"acrescente {FOR} ao dano")
    .replace(/somar sua Proficiência aos ataques/g,"somar {PROF} aos ataques")
    .replace(/em Poder, mínimo/g,"em {POD}, mínimo")
    .replace(/concedida por Constituição nesse Bloqueio/g,"concedida por {CON} nesse Bloqueio")
    .replace(/(\d+d\d+\s*[+×]\s*)(Constituição|Poder)\b/g,(_,dice,attribute)=>dice+macro(attribute))
  );
  return text;
}

export function buildFormattingOverlay() {
  const catalog=JSON.parse(readFileSync("docs/sources/rq007-individualidades-catalog.json","utf8"));
  const basics=JSON.parse(readFileSync("docs/sources/rq008-basic-ability-seed-2026-10-28.json","utf8"));
  const reviewed=[...catalog.items.filter(item=>["ability","talent","personality"].includes(item.content_type)),...basics.items];
  const patches=[];
  for(const item of reviewed) {
    const fields=[["description",item.definition.description],...Object.entries(item.definition.details).map(([key,text])=>[`details.${key}`,text])];
    const definition=structuredClone(item.definition);
    const edits=[];
    for(const [field,before] of fields) {
      if(typeof before!=="string")continue;
      const after=formatAbilityText(before);
      if(before===after)continue;
      const path=field.split(".");
      if(path.length===1)definition[field]=after;else definition.details[path[1]]=after;
      edits.push({path,before,after});
    }
    individualidadesContentDefinitionSchema.parse(definition);
    if(edits.length)patches.push({id:item.id,content_type:item.content_type,name:item.definition.name,source_page:item.source_page,edits});
  }
  return {source_hash:catalog.source_hash,reviewed:reviewed.length,patches};
}

if(process.argv[1]?.replaceAll("\\","/").endsWith("/format-individualidades-abilities.mjs")) {
  const overlay=buildFormattingOverlay();
  const focusPath="apps/web/src/features/systems/individualidades/sheet/focusAbilities.ts";
  const originalPath="docs/sources/rq011-focus-original.json";
  if(!existsSync(originalPath)) {
    const original=JSON.parse(readFileSync(focusPath,"utf8").split("export const focusAbilities = ")[1].split(" as const satisfies")[0]);
    writeFileSync(originalPath,JSON.stringify({source_hash:overlay.source_hash,focuses:original},null,2)+"\n");
  }
  const original=JSON.parse(readFileSync(originalPath,"utf8")).focuses;
  const formatted=Object.fromEntries(Object.entries(original).map(([focus,stages])=>[focus,stages.map(stage=>({...stage,description:formatAbilityText(stage.description)}))]));
  writeFileSync(focusPath,`import type { CombatFocus } from "./combatChoices";\n\n// Current PDF pp. 27–28, 34–35, 41–42; reviewed RQ-011 formatting overlay.\nexport const focusAbilities = ${JSON.stringify(formatted,null,2)} as const satisfies Record<CombatFocus, readonly { title: string; level: number; description: string }[]>;\n`);
  const focusEdits=[];
  for(const [focus,stages] of Object.entries(original))for(let i=0;i<stages.length;i++)if(stages[i].description!==formatted[focus][i].description)focusEdits.push({focus,level:stages[i].level,before:stages[i].description,after:formatted[focus][i].description});
  const report={...overlay,focusStagesReviewed:27,focusEdits,roundingOverride:"Vitalidade Avançada PE: historical ceil replaced by floor per explicit user instruction; original retained in before text",contextualValues:"Technique-selected attributes, other creatures, die rolls and prerequisite thresholds remain contextual/literal"};
  writeFileSync("docs/sources/rq011-ability-formatting.json",JSON.stringify(report,null,2)+"\n");
  console.log(JSON.stringify({reviewed:overlay.reviewed,changedItems:overlay.patches.length,changedFields:overlay.patches.reduce((n,p)=>n+p.edits.length,0),focusStagesReviewed:27,focusEdits:focusEdits.length}));
}
