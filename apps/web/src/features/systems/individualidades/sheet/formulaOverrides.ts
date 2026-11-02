import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { applyCalculationFormula, calculateTechnique, resourceMaximums, type DescriptionVariables, individualidadesTrainingAttributeBonuses, individualidadesTrainingHealthBonus } from "@individualidades/domain/systems/individualidades";
import { techniqueContext } from "./techniqueEditorState";

export function formulaValue(state: IndividualidadesEditableSheet, key: string, automatic: number | null, variables: DescriptionVariables): number | null {
  const formula = state.calculation_formulas?.find(item => item.key === key)?.formula;
  const result = applyCalculationFormula(formula, automatic, variables);
  return result.invalid ? automatic : result.value;
}

export function applyTechniqueFormulaOverrides(
  state: IndividualidadesEditableSheet,
  techniqueId: string,
  calculation: ReturnType<typeof calculateTechnique>,
  variables: DescriptionVariables,
): ReturnType<typeof calculateTechnique> {
  const prefix = `technique:${techniqueId}:`;
  const read = (key: string, value: number | null) => formulaValue(state, `${prefix}${key}`, value, variables);
  const rangeMatch = /(-?\d+(?:[.,]\d+)?)\s*m\b/i.exec(calculation.range ?? "");
  const rangeValue = rangeMatch ? read("range", Number(rangeMatch[1]!.replace(",", "."))) : null;
  const range = rangeValue === null || !rangeMatch
    ? calculation.range
    : (calculation.range ?? "").replace(rangeMatch[0], `${rangeValue} m`);
  const areaValues = calculation.areaValues.map(item => {
    const part = item.form === "Raio" ? "radius" : item.form === "Linha" ? "line" : "cone";
    return { ...item, value: read(`area.${part}`, item.value) ?? item.value };
  });
  const area = areaValues.length ? areaValues.map(item => `${item.form} ${item.value} m`).join(" / ") : calculation.area;
  const modes = calculation.modes.map(mode => {
    const quantity = read(`mode.${mode.id}.value`, mode.quantity) ?? mode.quantity;
    const facesMatch = /d(\d+)/i.exec(mode.benefit ?? "");
    const faces = facesMatch ? read(`mode.${mode.id}.faces`, Number(facesMatch[1])) : null;
    const cost = read(`mode.${mode.id}.pi`, mode.cost) ?? mode.cost;
    let benefit = mode.benefit;
    if (benefit && quantity !== null && mode.quantity !== null && quantity !== mode.quantity) {
      benefit = benefit.replace(/[-+]?\d+(?=d\d+|\s|$)/, match => `${match.startsWith("+") ? "+" : ""}${quantity}`);
    }
    if (benefit && faces !== null && facesMatch) benefit = benefit.replace(facesMatch[0], `d${faces}`);
    return { ...mode, quantity, cost, benefit };
  });
  return { ...calculation, range, area, areaValues, modes };
}

export function applyTechniqueSpaceFormulaOverrides(
  state: IndividualidadesEditableSheet,
  techniqueId: string,
  spaces: { total: number | null; used: number; free: number | null },
  variables: DescriptionVariables,
  automaticAdditional: number | null,
  automaticDiscount: number,
) {
  const prefix = `technique:${techniqueId}:spaces.`;
  const additional = formulaValue(state, `${prefix}additional`, automaticAdditional, variables) ?? automaticAdditional;
  const discount = formulaValue(state, `${prefix}discount`, automaticDiscount, variables) ?? automaticDiscount;
  const automaticTotal = spaces.total === null || automaticAdditional === null || additional === null ? null : spaces.total - automaticAdditional + additional;
  const total = formulaValue(state, `${prefix}total`, automaticTotal, variables) ?? automaticTotal;
  const automaticUsed = spaces.used + automaticDiscount - discount;
  const used = formulaValue(state, `${prefix}used`, automaticUsed, variables) ?? automaticUsed;
  const automaticFree = total === null ? null : total - used;
  return {
    total,
    used,
    discount,
    free: formulaValue(state, `${prefix}free`, automaticFree, variables) ?? automaticFree,
    additional,
  };
}

export function sheetBaseFormulaVariables(state: IndividualidadesEditableSheet, proficiency: number, level: number): DescriptionVariables {
  const values = state.values;
  const bonus = individualidadesTrainingAttributeBonuses(state.training_entries, state.content);
  return {
    FOR: values.strength + bonus.strength,
    VEL: values.speed + bonus.speed,
    INT: values.intelligence + bonus.intelligence,
    CAR: values.charisma + bonus.charisma,
    CON: values.constitution + bonus.constitution,
    TEC: values.technique + bonus.technique,
    POD: values.power + bonus.power,
    PROF: proficiency,
    NVL: level,
    XP: state.values.experience,
  };
}

export function sheetFormulaVariables(state: IndividualidadesEditableSheet, proficiency: number, level: number): DescriptionVariables {
  const base = sheetBaseFormulaVariables(state,proficiency,level);
  return {
    FOR: formulaValue(state, "attributes.strength", base.FOR, base) ?? base.FOR,
    VEL: formulaValue(state, "attributes.speed", base.VEL, base) ?? base.VEL,
    INT: formulaValue(state, "attributes.intelligence", base.INT, base) ?? base.INT,
    CAR: formulaValue(state, "attributes.charisma", base.CAR, base) ?? base.CAR,
    CON: formulaValue(state, "attributes.constitution", base.CON, base) ?? base.CON,
    TEC: formulaValue(state, "attributes.technique", base.TEC, base) ?? base.TEC,
    POD: formulaValue(state, "attributes.power", base.POD, base) ?? base.POD,
    PROF: proficiency,
    NVL: level,
    XP: state.values.experience,
  };
}

export function sheetTechniqueContext(state: IndividualidadesEditableSheet, variables: DescriptionVariables, combat: { attack:number|null; dc:number|null }) {
  const values = state.values;
  const healthBonus = individualidadesTrainingHealthBonus(state.training_entries,state.content,variables.CON,variables.NVL);
  const maximums = resourceMaximums(variables.FOR, variables.CON, variables.POD, variables.NVL, values.bonus_health+healthBonus, values.bonus_stamina);
  const health = formulaValue(state, "resources.health_max", maximums.health, variables) ?? maximums.health;
  const standardMovement = Math.floor(9 + 1.5 * Math.max(variables.VEL, 0) + values.bonus_movement);
  const movement = formulaValue(state, "combat.movement", standardMovement, variables) ?? standardMovement;
  return {
    ...techniqueContext(state, variables, combat),
    maximumHealth: health,
    movementBonus: movement - (9 + 1.5 * Math.max(variables.VEL, 0)),
  };
}
