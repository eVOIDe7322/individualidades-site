import { findTechniqueArchetype, findTechniqueAttribute } from "./technique-archetypes.ts";
import type { DescriptionVariables } from "./description-calculation.ts";

/** Inputs only. No generated totals, actor authority or private library IDs. */
export interface TechniqueCalculationConfiguration {
  version: 1;
  range_mode: "distance" | "body" | "personal" | "touch" | "attack" | "manual" | null;
  resolution: "attack" | "resistance" | "none" | "manual" | null;
  target_kind: "self" | "creature" | "ally" | "position" | "area" | "object" | "manual" | null;
  duration_kind: "instant" | "lasting" | "sustained" | "concentrated" | "permanent" | "manual" | null;
  payment_kind: "consumption" | "reserve" | "continuous" | "manual" | null;
  application: "damage" | "barrier" | "rd" | "support" | "movement" | "control" | "healing" | "structure" | "manual" | null;
  equivalent: string | null;
  passive_mode: "natural" | "reserve" | "conditional" | "reactive" | "automatic" | null;
  area_form: "Raio" | "Linha" | "Cone" | null;
  damage_type: string; movement_mode: string; benefit_test: string;
  control_direction: "push" | "pull" | "both" | "manual" | null;
  reaction_count: number; frequency: string; maintenance_interval: string;
  attack_item_id: string | null; attack_name: string; attack_damage: string; attack_source: string;
  cost_mode: "standard" | "manual"; efficiency: number; efficiency_source: string;
  manual_potent_cost: number | null; manual_extreme_cost: number | null;
  manual_result: string; manual_potent_result: string; manual_extreme_result: string; manual_reason: string;
  extreme_consequence?: string;
  review_fields: readonly string[];
}
interface Modification {
  name: string; origin: string;
  config: { forms: readonly string[]; precision: "attack" | "dc" | null; effect: string; action: string; trigger: string; timing: string; duration: string; target: string };
}
export interface CalculableTechnique {
  archetype: string | null; effect_attribute: string | null; action: string | null;
  range: string | null; area: string | null; duration: string | null; targets: string | null; cost: number;
  closure: string | null; resistance: string | null; trigger: string | null; timing: string | null; payment?: string | null;
  configuration: TechniqueCalculationConfiguration | null;
  construction: { modifications: readonly Modification[]; extras: readonly { kind: string; spaces: number; source: string; limitation_type?: string | undefined }[] } | null;
}
export interface TechniqueCalculationContext {
  variables: DescriptionVariables;
  combat: { attack: number | null; dc: number | null };
  maximumHealth?: number | null;
  movementBonus?: number | null;
}
export interface TechniqueModeResult {
  id: "basic" | "potent" | "extreme";
  name: string;
  benefit: string | null;
  quantity: number | null;
  cost: number | null;
  calculation: string;
  extraCosts: readonly string[];
}
const pendingText = "Pendente";
const knownNumber = (value: number) => Number.isFinite(value) && Math.abs(value) <= 1e12;
export const techniquePotencyDie = (attribute: number) => Number.isInteger(attribute) && attribute >= 1 && attribute <= 10 ? [4,6,8,10,12][Math.floor((attribute - 1) / 2)]! : null;
export const techniqueMastery = (proficiency: number) => [2,3].includes(proficiency) ? 0 : [4,5].includes(proficiency) ? 1 : proficiency === 6 ? 2 : null;
const format = (value: number) => String(Math.floor(value));
/** CALC-126–128. Explicit product decision: floor only the completed expression. */
export function calculateTechnique(record: CalculableTechnique, context: TechniqueCalculationContext) {
  const cfg = record.configuration;
  const archetype = findTechniqueArchetype(record.archetype);
  const attributeKey = findTechniqueAttribute(record.effect_attribute);
  const attribute = attributeKey ? context.variables[attributeKey] : null;
  const mastery = techniqueMastery(context.variables.PROF);
  const die = attribute === null ? null : techniquePotencyDie(attribute);
  const modifications = record.construction?.modifications ?? [];
  const has = (name: string) => modifications.find(m => m.origin === "OFFICIAL" && m.name === name);
  const problems: { field: string; message: string }[] = [];
  const problem = (field: string, message: string) => { if (!problems.some(p=>p.field === field && p.message === message)) problems.push({field,message}); };
  if (!archetype && cfg?.application !== "manual") problem("archetype", "Selecione um Arquétipo ou registre um efeito manual.");
  if (!attributeKey) problem("effect_attribute", "Selecione o atributo do efeito.");
  for (const field of cfg?.review_fields ?? []) problem(field, "Revise esta escolha após a troca de Arquétipo.");
  const distanceAttribute = attribute !== null && knownNumber(attribute) ? Math.max(0, attribute) : null;
  let range: string | null = null;
  const widened = Boolean(has("Alcance ampliado"));
  if (cfg?.range_mode === "distance" || cfg?.range_mode === "body") {
    if (distanceAttribute !== null) {
      const raw = cfg.range_mode === "distance" ? 9 + 1.5 * distanceAttribute : 1.5 + .5 * distanceAttribute;
      range = `${format(raw * (widened ? 2 : 1))} m`;
    }
  } else if (cfg?.range_mode === "personal") range = "Pessoal";
  else if (cfg?.range_mode === "touch") range = "Toque";
  else if (cfg?.range_mode === "attack") range = record.range?.trim() || "Do ataque utilizado";
  else if (cfg?.range_mode === "manual") {
    range = record.range?.trim() || null;
    if (widened && range) {
      const numeric = /^\s*(\d+(?:[.,]\d+)?)\s*(?:m|metros?)?\s*$/i.exec(range);
      if (numeric && knownNumber(Number(numeric[1]!.replace(",",".")))) range = `${format(Number(numeric[1]!.replace(",",".")) * 2)} m`;
      else problem("range_mode", "Alcance textual: registre manualmente a ampliação ou escolha uma referência calculável.");
    }
  }
  if (!range) problem("range_mode", "Defina a forma de alcance.");
  if (widened && ["personal","touch","attack"].includes(cfg?.range_mode ?? "")) problem("range_mode", "A ampliação deste alcance depende da Base; registre o resultado manual.");
  const areaMod = has("Área");
  const forms = areaMod ? areaMod.config.forms : cfg?.area_form ? [cfg.area_form] : [];
  const usesArea = archetype?.id === "area" || Boolean(areaMod);
  const areaValues = usesArea && distanceAttribute !== null ? forms.map(form=>({ form, value: Math.floor(((form === "Raio" ? 3 : 6) + .5 * distanceAttribute) * (has("Grande área") ? 3 : 1)) })) : [];
  let area = areaValues.length ? areaValues.map(v=>`${v.form} ${v.value} m`).join(" / ") : record.area?.trim() || null;
  if (usesArea && (!forms.length || areaMod && forms.length !== 2)) problem("area_form", areaMod ? "Escolha duas formas para Área." : "Selecione a forma da área.");
  if (has("Grande área") && !usesArea) {
    area = has("Grande área")!.config.effect.trim() || area;
    if (!area) problem("area_form", "Registre a área original ou uma dimensão manual com origem.");
  }
  const application = cfg?.application ?? null;
  const isReaction = archetype?.id === "reacao" || archetype?.id === "passiva" && cfg?.passive_mode === "reactive";
  const isReserve = archetype?.id === "passiva" && cfg?.passive_mode === "reserve";
  const natural = archetype?.id === "passiva" && cfg?.passive_mode === "natural";
  if (archetype?.id === "passiva" || isReaction && application !== "damage" || archetype?.id === "invocacao" && application !== "structure") {
    const equivalent = findTechniqueArchetype(cfg?.equivalent);
    if (!equivalent && !natural) problem("application", "Selecione o efeito equivalente ou registre o resultado manual.");
  }
  if (application === "manual" && !cfg?.manual_result.trim()) problem("manual_result", "Registre o resultado manual.");
  if ((application === "manual" || cfg?.cost_mode === "manual") && !cfg?.manual_reason.trim()) problem("manual_reason", "Registre a origem do ajuste manual.");
  if (application === "movement" && !cfg?.movement_mode.trim()) problem("movement_mode", "Registre a modalidade da Base.");
  if (application === "support" && !cfg?.benefit_test.trim()) problem("benefit_test", "Defina a rolagem beneficiada.");
  if (application === "control" && !cfg?.control_direction) problem("control_direction", "Defina a direção permitida.");
  const resolution = usesArea ? "resistance" : cfg?.resolution;
  if (application === "damage" && !["attack","resistance","manual"].includes(resolution ?? "")) problem("resolution", "Selecione a resolução.");
  if (application === "damage" && !cfg?.damage_type.trim()) problem("damage_type", "Selecione o tipo de dano.");
  if (resolution === "resistance" && !record.resistance?.trim()) problem("resistance", "Selecione a perícia de resistência.");
  if (!cfg?.target_kind) problem("target_kind", "Selecione os alvos.");
  if (!cfg?.duration_kind) problem("duration_kind", "Selecione a duração.");
  if (!cfg?.payment_kind) problem("payment_kind", "Selecione o pagamento.");
  if (cfg?.target_kind === "manual" && !record.targets?.trim()) problem("target_kind", "Registre os alvos.");
  if (cfg?.duration_kind && !["instant", "permanent"].includes(cfg.duration_kind) && !record.duration?.trim()) problem("duration_kind", "Registre a duração.");
  if (cfg?.payment_kind === "manual" && !record.payment?.trim()) problem("payment_kind", "Registre o pagamento.");
  if (!record.action?.trim()) problem("action", "Registre a ativação.");
  if ((cfg?.payment_kind === "continuous" || cfg?.duration_kind === "sustained" && cfg.payment_kind !== "reserve") && !cfg.maintenance_interval.trim()) problem("maintenance_interval", "Registre o intervalo de manutenção.");
  if (["sustained","concentrated"].includes(cfg?.duration_kind ?? "") && !record.closure?.trim()) problem("closure", "Registre o encerramento.");
  const reactive = isReaction || Boolean(has("Reação")) || Boolean(has("Reação Repetível")) || cfg?.passive_mode === "conditional" || cfg?.passive_mode === "automatic" || Boolean(has("Automática"));
  const reactionModification=modifications.find(m=>m.origin==="OFFICIAL"&&["Reação","Reação Repetível","Automática"].includes(m.name));
  if (reactive && !(reactionModification?.config.trigger.trim() || record.trigger?.trim())) problem("trigger", "Registre o gatilho.");
  if (reactive && !(reactionModification?.config.timing.trim() || record.timing?.trim())) problem("timing", "Registre o momento.");
  if (reactive && !(reactionModification?.config.timing.trim() || cfg?.frequency.trim())) problem("frequency", "Registre a frequência.");
  if (archetype?.id === "passiva" && !cfg?.passive_mode) problem("passive_mode", "Selecione o funcionamento da Passiva.");
  const weapon = archetype?.id === "golpe";
  if (weapon && !(cfg?.attack_name.trim() && cfg.attack_damage.trim() && cfg.attack_source.trim())) problem("attack", "Selecione a arma/golpe e registre seu dano normal com origem.");
  const precision = has("Precisão")?.config.precision;
  const attack = context.combat.attack === null ? null : context.combat.attack + (precision === "attack" ? 2 : 0);
  const dc = context.combat.dc === null ? null : context.combat.dc + (precision === "dc" ? 1 : 0);
  const limitations = record.construction?.extras.filter(e=>e.kind === "limitation" && e.limitation_type) ?? [];
  const piExtra = limitations.filter(e=>e.limitation_type === "pi").reduce((n,e)=>n + [1,2,4][e.spaces-1]!,0);
  const extraCosts: string[] = [];
  for (const e of limitations) {
    if (e.limitation_type === "pe") extraCosts.push(`${[1,2,4][e.spaces-1]} PE`);
    if (e.limitation_type === "autodano") {
      if (context.maximumHealth != null) extraCosts.push(`${Math.max(1,Math.floor(context.maximumHealth * [.05,.1,.2][e.spaces-1]!))} PV de Autodano`);
      else problem("limitations", "Autodano depende dos PV máximos atuais.");
    }
  }
  const costAmbiguous = piExtra > 0 && (cfg?.efficiency ?? 0) > 0 && cfg?.cost_mode !== "manual";
  if (costAmbiguous) problem("efficiency", "PI adicional com Eficiência: registre custos manuais até definir a ordem desse caso.");
  if (cfg?.efficiency && !cfg.efficiency_source.trim()) problem("efficiency_source", "Registre o Aprimoramento de Eficiência.");
  const diceEffect = ["damage","barrier","healing","structure"].includes(application ?? "");
  if (diceEffect && (die === null || mastery === null)) problem("effect_attribute", "DP/Maestria fora da tabela ou sem dados: registre resultado manual.");
  if (has("Potência aumentada") && !diceEffect) problem("modifications", "Potência aumentada não aumenta valores fixos; revise esta Modificação.");
  let base: number | null = null;
  if (application === "damage") base = (isReaction ? 2 : 3) + (mastery ?? 0);
  if (application === "barrier" || application === "structure") base = 4 + (mastery ?? 0);
  if (application === "healing") base = 2 + (mastery ?? 0);
  if (application === "rd" && attribute !== null && attribute >= 0 && mastery !== null) base = attribute / 2 + mastery;
  if (application === "support") base = 3;
  if (application === "movement" && distanceAttribute !== null) base = 3 * distanceAttribute;
  if (application === "control" && distanceAttribute !== null) base = 2 * distanceAttribute;
  if (diceEffect && base !== null) base += (has("Potência aumentada") ? 2 : 0) + (application === "damage" && has("Rajada") ? 1 : 0);
  if (["movement","control"].includes(application ?? "") && base !== null && distanceAttribute !== null && has("Mobilidade adicional")) base += 3 * distanceAttribute;
  const half = isReserve || isReaction && application !== "damage";
  const damageFactor = application === "damage" ? weapon ? .5 : resolution === "resistance" ? .75 : 1 : 1;
  const fixedIntensity = archetype?.id === "passiva";
  const modes: TechniqueModeResult[] = ([ ["basic",fixedIntensity ? "Fixa" : "Básica",1,2,1], ["potent","Potencializada",1.5,4,3], ["extreme","Extrema",2,8,6] ] as const).filter(([id])=>fixedIntensity || natural ? id === "basic" : true).map(([id,name,factor,originalCost,floorCost])=>{
    let quantity = base === null || diceEffect && (die === null || mastery === null) ? null : Math.floor(base * factor * (half ? .5 : 1) * damageFactor);
    if (quantity !== null && (diceEffect || half)) quantity = Math.max(1,quantity);
    if (quantity !== null && !knownNumber(quantity)) quantity = null;
    const manual = id === "basic" ? cfg?.manual_result : id === "potent" ? cfg?.manual_potent_result : cfg?.manual_extreme_result;
    let benefit = quantity === null ? null : diceEffect ? `${quantity}d${die}${application === "healing" ? " PV curados" : application === "barrier" || application === "structure" ? " PV" : ""}` : application === "rd" ? `RD ${quantity}` : application === "support" ? `+${quantity}${cfg?.benefit_test ? ` · ${cfg.benefit_test}` : ""}` : `${quantity} m`;
    if (application === "manual" || natural) { benefit = manual?.trim() || null; quantity = null; }
    if (weapon && benefit && application !== "manual") benefit = cfg?.attack_damage.trim() ? `${cfg.attack_damage} + ${benefit}` : null;
    const cost = natural ? 0 : !cfg?.payment_kind || costAmbiguous ? null : cfg.cost_mode === "manual" ? id === "basic" ? record.cost : id === "potent" ? cfg.manual_potent_cost : cfg.manual_extreme_cost : Math.max(floorCost, originalCost - cfg.efficiency) + piExtra;
    const calculation = base === null ? "Sem fórmula definida." : `${base} ${diceEffect ? "DP" : application === "rd" ? "RD" : application === "support" ? "de bônus" : "m"} × ${factor}${half ? " × 0,5 (equivalente)" : ""}${damageFactor !== 1 ? ` × ${damageFactor} (${weapon ? "arma/golpe" : "resistência"})` : ""} → piso final${quantity === null ? "" : ` = ${quantity}`}${weapon ? "; dano normal do ataque uma vez" : ""}.`;
    return {id,name:natural ? "Livre" : name,benefit,quantity,cost,calculation,extraCosts};
  });
  if (application !== "manual" && modes.some(m=>m.benefit === null)) problem("application", "Resultado depende de escolhas ou dados ainda pendentes.");
  const additional: { name: string; value: string }[] = [];
  if (["barrier","structure"].includes(application ?? "")) additional.push({name:"RD inicial",value:"0"});
  if (has("Perfuração")) additional.push({name:"Ignora RD",value:String(Math.floor(3 + context.variables.PROF))});
  if (distanceAttribute !== null) {
    for (const name of ["Empurrão pequeno","Movimento breve"]) if (has(name)) additional.push({name,value:`${format(Math.max(1.5,.75 * distanceAttribute))} m`});
    if (has("Proteção de aliado")) {
      const cap = context.movementBonus != null ? 9 + 1.5 * Math.max(0,context.variables.VEL) + context.movementBonus : null;
      if (cap === null) problem("movement", "Interceptação depende do deslocamento atual da ficha.");
      else additional.push({name:"Interceptação",value:`${format(Math.max(0,Math.min(1.5 * distanceAttribute,cap)))} m`});
    }
  }
  if (has("Alvo adicional limitado")) additional.push({name:"Segundo alvo",value:modes.map((m,i)=>`${m.name}: ${m.quantity === null || base === null ? pendingText : Math.max(1,Math.floor(base * [1,1.5,2][i]! * (half ? .5 : 1) * damageFactor * .5))}${diceEffect ? `d${die}` : application === "support" ? " de bônus" : ""}`).join(" · ")});
  if (has("Rajada")) additional.push({name:"Rajada",value:"Divida o total entre até 3 golpes; mínimo 1 dado por golpe. Arma e bônus externos uma vez no total."});
  const action = has("Automática") ? "Sem ação" : has("Reação") ? `Reação ou ${record.action || "ação original"}` : has("Ação Bônus") ? `Bônus ou ${record.action || "ação original"}` : record.action?.trim() || null;
  const duration = cfg?.review_fields.includes("duration_kind") ? null : modifications.find(m=>m.config.duration.trim())?.config.duration || record.duration?.trim() || null;
  const targets = cfg?.review_fields.includes("target_kind") ? null : modifications.find(m=>m.config.target.trim())?.config.target || record.targets?.trim() || null;
  if (cfg?.review_fields.includes("range_mode")) range = null;
  if (cfg?.review_fields.some(f=>["application","resolution","attack","modifications"].includes(f))) for (const mode of modes) { mode.benefit=null; mode.quantity=null; }
  return { archetype, attributeKey, attribute, die, mastery, proficiency:context.variables.PROF, application, range, area, areaValues, action, duration, targets, attack, dc, resolution, modes, additional, problems, usesArea, reactive, weapon, natural,
    payment: cfg?.review_fields.includes("payment_kind") ? null : cfg?.payment_kind === "reserve" ? "Reserva" : cfg?.payment_kind === "continuous" ? "Consumo Contínuo" : cfg?.payment_kind === "consumption" ? "Consumo" : cfg?.payment_kind === "manual" ? record.payment?.trim() || null : null,
  };
}
