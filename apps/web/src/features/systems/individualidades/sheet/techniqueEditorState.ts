import { createTechniqueConfiguration, type IndividualidadesEditableSheet, type TechniqueConfiguration } from "@individualidades/contracts/systems/individualidades";
import { findTechniqueArchetype, findTechniqueAttribute, resourceMaximums, type DescriptionVariables } from "@individualidades/domain/systems/individualidades";

export type TechniqueDraft = IndividualidadesEditableSheet["techniques"][number];
export const targetLabels = { self:"Próprio usuário", creature:"Uma criatura", ally:"Um aliado", position:"Posição ao alcance", area:"Criaturas na área", object:"Objeto", manual:"Manual" } as const;
export const paymentLabels = { consumption:"Consumo", reserve:"Reserva", continuous:"Consumo Contínuo", manual:"Manual" } as const;
export const durationLabels = { instant:"Instantânea", lasting:"Duradoura", permanent:"Permanente", sustained:"Sustentada", concentrated:"Concentrada", manual:"Manual" } as const;
export const rangeLabels = { distance:"À distância", body:"Corporal ampliado", personal:"Pessoal", touch:"Toque", attack:"Do ataque", manual:"Manual" } as const;
export const applicationLabels = { damage:"Dano", barrier:"PV de Barreira", rd:"RD", support:"Bônus de Suporte", movement:"Deslocamento", control:"Controle", healing:"Cura", structure:"PV da estrutura", manual:"Resultado manual" } as const;
export const damageTypes = ["Ácido","Corte","Eletricidade","Energia","Interno","Fogo","Frio","Contusão","Mental","Necrótico","Perfuração","Veneno","Verdadeiro"] as const;

export function initializeTechnique(record: TechniqueDraft): TechniqueDraft {
  if (record.configuration) return { ...structuredClone(record), action: findTechniqueArchetype(record.archetype)?.id === "passiva" && record.action === "Passiva" ? "Sem ação" : record.action };
  const config = createTechniqueConfiguration();
  const arch = findTechniqueArchetype(record.archetype);
  if (arch) {
    config.application=arch.application; config.resolution=arch.resolution; config.target_kind=arch.target;
    config.range_mode=record.range?.trim() ? "manual" : arch.range;
    config.duration_kind=record.duration === "Instantânea" ? "instant" : record.duration?.trim() ? "manual" : arch.duration;
    config.payment_kind=record.payment === "Consumo" ? "consumption" : record.payment === "Reserva" ? "reserve" : record.payment === "Consumo Contínuo" ? "continuous" : "manual";
  } else { config.application="manual"; config.range_mode="manual"; config.duration_kind="manual"; config.payment_kind="manual"; config.target_kind="manual"; config.resolution="manual"; }
  config.cost_mode="manual"; config.manual_reason="Registro anterior à MD-02; parâmetros preservados.";
  return { ...structuredClone(record), action: findTechniqueArchetype(record.archetype)?.id === "passiva" && record.action === "Passiva" ? "Sem ação" : record.action, configuration:config };
}

export function chooseTechniqueArchetype(record: TechniqueDraft, name: string): TechniqueDraft {
  const next=findTechniqueArchetype(name);
  const cfg=record.configuration ?? createTechniqueConfiguration();
  if (!next) return {...record,archetype:name,configuration:{...cfg,application:"manual"}};
  const prior=findTechniqueArchetype(record.archetype);
  const first=!record.archetype?.trim();
  const review: TechniqueConfiguration["review_fields"] = [];
  if (!first && cfg.range_mode && cfg.range_mode!=="manual" && cfg.range_mode!==next.range) review.push("range_mode");
  if (!first && cfg.target_kind && cfg.target_kind!=="manual" && cfg.target_kind!==next.target) review.push("target_kind");
  if (!first && cfg.duration_kind && cfg.duration_kind!=="manual" && cfg.duration_kind!==next.duration) review.push("duration_kind");
  if (!first && next.id==="golpe" && !cfg.attack_damage) review.push("attack");
  const duration=next.duration==="instant" ? "Instantânea" : next.id==="reforco" ? "Até o início do próximo turno · 1 ataque" : next.id==="suporte" ? "Até o início do próximo turno · 1 rolagem" : ["barreira","criacao","invocacao"].includes(next.id) ? "Até o fim da Cena" : record.duration;
  return { ...record, archetype:next.name,
    action:first ? next.action : prior?.action===record.action ? next.action : record.action,
    duration:first ? duration : record.duration,
    targets:first ? targetLabels[next.target] : record.targets,
    payment:first ? "Consumo" : record.payment,
    configuration:{...cfg, range_mode:first ? next.range : cfg.range_mode ?? next.range,
      application:next.application, resolution:next.resolution, target_kind:first ? next.target : cfg.target_kind ?? next.target,
      duration_kind:first ? next.duration : cfg.duration_kind ?? next.duration, payment_kind:first ? "consumption" : cfg.payment_kind,
      cost_mode:first ? "standard" : cfg.cost_mode, equivalent:null, passive_mode:null, review_fields:review,
      frequency:next.id==="reacao" ? cfg.frequency || "1 por rodada" : cfg.frequency,
    } };
}

export function techniqueContext(state: IndividualidadesEditableSheet, values: DescriptionVariables, combat: {attack:number|null;dc:number|null}) {
  const v=state.values;
  return { variables:values, combat, maximumHealth:v ? resourceMaximums(v.strength,v.constitution,v.power,values.NVL,v.bonus_health,v.bonus_stamina).health : null, movementBonus:v?.bonus_movement ?? null };
}
export { findTechniqueAttribute };
