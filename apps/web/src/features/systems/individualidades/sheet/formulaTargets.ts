import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { applyCalculationFormula, calculateTechnique, individualidadesSkills, individualityCombat, modificationDiscount, progressionFromExperience, resourceMaximums, skillTotal, techniqueSpaces, individualidadesPiMaximum, individualidadesTrainingHealthBonus, individualidadesTrainingStaminaBonus, individualidadesTrainingAttributeBonuses, summarizeTechniquePiCommitments } from "@individualidades/domain/systems/individualidades";
import { applyTechniqueFormulaOverrides, sheetTechniqueContext } from "./formulaOverrides";

export type FormulaTarget = { key: string; label: string; automatic: number | null; group: string };

export function formulaTargets(state: IndividualidadesEditableSheet): FormulaTarget[] {
  const v = state.values;
  const piMaximum = individualidadesPiMaximum(v.individuality_maximum, state.training_entries, state.content);
  const trainingAttributes = individualidadesTrainingAttributeBonuses(state.training_entries, state.content);
  const baseAttributes = { strength:v.strength+trainingAttributes.strength, speed:v.speed+trainingAttributes.speed, intelligence:v.intelligence+trainingAttributes.intelligence, charisma:v.charisma+trainingAttributes.charisma, constitution:v.constitution+trainingAttributes.constitution, technique:v.technique+trainingAttributes.technique, power:v.power+trainingAttributes.power };
  const formulas = new Map((state.calculation_formulas ?? []).map(item => [item.key, item.formula]));
  const base = progressionFromExperience(v.experience);
  const baseVariables = { FOR:baseAttributes.strength, VEL:baseAttributes.speed, INT:baseAttributes.intelligence, CAR:baseAttributes.charisma, CON:baseAttributes.constitution, TEC:baseAttributes.technique, POD:baseAttributes.power, PROF:base.proficiency, NVL:base.level, XP:v.experience };
  const attributes = {
    strength:applyCalculationFormula(formulas.get("attributes.strength"),baseAttributes.strength,baseVariables).value ?? baseAttributes.strength,
    speed:applyCalculationFormula(formulas.get("attributes.speed"),baseAttributes.speed,baseVariables).value ?? baseAttributes.speed,
    intelligence:applyCalculationFormula(formulas.get("attributes.intelligence"),baseAttributes.intelligence,baseVariables).value ?? baseAttributes.intelligence,
    charisma:applyCalculationFormula(formulas.get("attributes.charisma"),baseAttributes.charisma,baseVariables).value ?? baseAttributes.charisma,
    constitution:applyCalculationFormula(formulas.get("attributes.constitution"),baseAttributes.constitution,baseVariables).value ?? baseAttributes.constitution,
    technique:applyCalculationFormula(formulas.get("attributes.technique"),baseAttributes.technique,baseVariables).value ?? baseAttributes.technique,
    power:applyCalculationFormula(formulas.get("attributes.power"),baseAttributes.power,baseVariables).value ?? baseAttributes.power,
  };
  const adjustedVariables = { ...baseVariables, FOR:attributes.strength, VEL:attributes.speed, INT:attributes.intelligence, CAR:attributes.charisma, CON:attributes.constitution, TEC:attributes.technique, POD:attributes.power };
  const levelResult = applyCalculationFormula(formulas.get("progression.level"), base.level, adjustedVariables);
  const level = levelResult.invalid ? base.level : levelResult.value ?? base.level;
  const proficiencyResult = applyCalculationFormula(formulas.get("progression.proficiency"), base.proficiency, { ...adjustedVariables, NVL:level });
  const proficiency = proficiencyResult.invalid ? base.proficiency : proficiencyResult.value ?? base.proficiency;
  const variables = { ...adjustedVariables, PROF:proficiency, NVL:level };
  const formula = (key: string, automatic: number | null) => {
    const result = applyCalculationFormula(formulas.get(key), automatic, variables);
    return result.invalid ? automatic : result.value;
  };
  const skills = Object.fromEntries(individualidadesSkills.map(([id]) => [id, state.skills.find(s => s.id === id) ?? { id, trained:false, others:0 }])) as Record<string, { id:string; trained:boolean; others:number }>;
  const skillTotalValue = (id: string) => {
    const definition = individualidadesSkills.find(([key]) => key === id)!;
    const row = skills[id]!;
    const attribute = ({ FOR:attributes.strength, VEL:attributes.speed, INT:attributes.intelligence, CAR:attributes.charisma, CON:attributes.constitution, TEC:attributes.technique, POD:attributes.power } as const)[definition[3]];
    const automatic = skillTotal(attribute, row.trained, proficiency, row.others);
    return formula(`skills.${id}.total`, automatic) ?? automatic;
  };
  const attackSkill = state.skills.find(s => s.id === v.attack_skill);
  const rawCombat = individualityCombat(v, attributes, Boolean(v.attack_skill && attackSkill?.trained), proficiency);
  const attackBase = formula("combat.attack_base", rawCombat.attackBase);
  const dcBase = formula("combat.dc_base", rawCombat.dcBase);
  const combat = { ...rawCombat, attackBase, dcBase, attack:formula("combat.attack", attackBase === null ? null : attackBase + v.attack_bonus), dc:formula("combat.dc", dcBase === null ? null : dcBase + v.dc_bonus), dodge:formula("combat.dodge", skillTotalValue("dodge") + v.bonus_dodge), block:formula("combat.block", skillTotalValue("fight") + v.bonus_block) };
  const context = sheetTechniqueContext(state, variables, combat);
  const piCommitments = summarizeTechniquePiCommitments(state.techniques.map(record => {
    const cfg = record.configuration;
    const raw = cfg ? calculateTechnique(record, context) : null;
    const calculated = raw ? applyTechniqueFormulaOverrides(state, record.id, raw, variables) : null;
    return { archetype:record.archetype, payment_kind:cfg?.payment_kind ?? null, passive_mode:cfg?.passive_mode ?? null, reserve_active:cfg?.reserve_active ?? false, basic_cost:calculated?.modes.find(mode => mode.id === "basic")?.cost ?? null };
  }));
  const effectivePassive = formula("resources.individuality_passive", piCommitments.passive);
  const automaticReserved = piCommitments.reserved === null || effectivePassive === null ? null : piCommitments.reserved + effectivePassive;
  const totalReserved = automaticReserved === null ? null : v.individuality_reserved + automaticReserved;
  const effectiveReserved = formula("resources.individuality_reserved", totalReserved);
  const individualityInPlay = piMaximum === null || effectiveReserved === null ? null : piMaximum - effectiveReserved;
  const healthBonus = v.bonus_health + individualidadesTrainingHealthBonus(state.training_entries, state.content, attributes.constitution, level);
  const staminaBonus = v.bonus_stamina + individualidadesTrainingStaminaBonus(state.training_entries, state.content);
  const max = resourceMaximums(attributes.strength, attributes.constitution, attributes.power, level, healthBonus, staminaBonus);
  const targets: FormulaTarget[] = [
    { key:"attributes.strength", label:"Força · total", automatic:baseAttributes.strength, group:"Atributos" },
    { key:"attributes.speed", label:"Velocidade · total", automatic:baseAttributes.speed, group:"Atributos" },
    { key:"attributes.intelligence", label:"Inteligência · total", automatic:baseAttributes.intelligence, group:"Atributos" },
    { key:"attributes.charisma", label:"Carisma · total", automatic:baseAttributes.charisma, group:"Atributos" },
    { key:"attributes.constitution", label:"Constituição · total", automatic:baseAttributes.constitution, group:"Atributos" },
    { key:"attributes.technique", label:"Técnica · total", automatic:baseAttributes.technique, group:"Atributos" },
    { key:"attributes.power", label:"Poder · total", automatic:baseAttributes.power, group:"Atributos" },
    { key:"progression.level", label:"Nível", automatic:base.level, group:"Progressão" },
    { key:"progression.proficiency", label:"Proficiência", automatic:base.proficiency, group:"Progressão" },
    { key:"progression.available_training_points", label:"PT disponíveis", automatic:v.training_points_received - state.training_entries.reduce((total, entry) => total + entry.points, 0), group:"Progressão" },
    { key:"resources.health_max", label:"PV máximos", automatic:max.health, group:"Recursos" },
    { key:"resources.stamina_max", label:"PE máximos", automatic:max.stamina, group:"Recursos" },
    { key:"resources.individuality_reserved", label:"PI reservado", automatic:totalReserved, group:"Recursos" },
    { key:"resources.individuality_passive", label:"Passivas em Reserva · componente do PI reservado", automatic:piCommitments.passive, group:"Recursos" },
    { key:"resources.individuality_in_play", label:"PI máximo em jogo", automatic:individualityInPlay, group:"Recursos" },
    { key:"combat.passive_defense", label:"Defesa passiva", automatic:6 + attributes.speed + (skills["dodge"]!.trained ? proficiency : 0) + v.bonus_passive_defense, group:"Combate" },
    { key:"combat.movement", label:"Deslocamento", automatic:Math.floor(9 + 1.5 * Math.max(attributes.speed, 0) + v.bonus_movement), group:"Combate" },
    { key:"combat.dodge", label:"Esquiva", automatic:skillTotalValue("dodge") + v.bonus_dodge, group:"Combate" },
    { key:"combat.block", label:"Bloqueio", automatic:skillTotalValue("fight") + v.bonus_block, group:"Combate" },
    { key:"combat.attack_base", label:"Ataque base", automatic:rawCombat.attackBase, group:"Combate" },
    { key:"combat.dc_base", label:"CD base", automatic:rawCombat.dcBase, group:"Combate" },
    { key:"combat.attack", label:"Ataque final", automatic:rawCombat.attack, group:"Combate" },
    { key:"combat.dc", label:"CD final", automatic:rawCombat.dc, group:"Combate" },
    ...individualidadesSkills.map(([id, label, , abbreviation]) => { const row = skills[id]!; const attribute = ({ FOR:attributes.strength, VEL:attributes.speed, INT:attributes.intelligence, CAR:attributes.charisma, CON:attributes.constitution, TEC:attributes.technique, POD:attributes.power } as const)[abbreviation]; return { key:`skills.${id}.total`, label:`${label} · ${abbreviation}`, automatic:skillTotal(attribute, row.trained, proficiency, row.others), group:"Perícias" }; }),
  ];
  for (const record of state.techniques) {
    const prefix = `technique:${record.id}:`;
    const construction = record.construction ?? { version:1 as const, extras:[], modifications:[] };
    const spaces = techniqueSpaces(record.grade, construction, state.qualities);
    const discount = construction.modifications.reduce((total, item) => total + modificationDiscount(item, state.qualities), 0);
    targets.push(
      { key:`${prefix}spaces.total`, label:`${record.name} · Espaços totais`, automatic:spaces.total, group:"Técnicas" },
      { key:`${prefix}spaces.used`, label:`${record.name} · Espaços usados`, automatic:spaces.used, group:"Técnicas" },
      { key:`${prefix}spaces.discount`, label:`${record.name} · Descontos de Qualidade`, automatic:discount, group:"Técnicas" },
      { key:`${prefix}spaces.additional`, label:`${record.name} · Espaços adicionais`, automatic:construction.extras.reduce((n, item) => n + item.spaces, 0), group:"Técnicas" },
      { key:`${prefix}spaces.free`, label:`${record.name} · Espaços livres`, automatic:spaces.free, group:"Técnicas" },
    );
    if (!record.configuration) continue;
    const calc = calculateTechnique(record, context);
    const range = /(-?\d+(?:[.,]\d+)?)\s*m\b/i.exec(calc.range ?? "");
    if (range) targets.push({ key:`${prefix}range`, label:`${record.name} · Alcance (m)`, automatic:Number(range[1]!.replace(",", ".")), group:"Técnicas" });
    for (const area of calc.areaValues) {
      const part = area.form === "Raio" ? "radius" : area.form === "Linha" ? "line" : "cone";
      targets.push({ key:`${prefix}area.${part}`, label:`${record.name} · ${area.form} (m)`, automatic:area.value, group:"Técnicas" });
    }
    for (const mode of calc.modes) {
      targets.push(
        { key:`${prefix}mode.${mode.id}.value`, label:`${record.name} · ${mode.name} · benefício numérico`, automatic:mode.quantity, group:"Técnicas" },
        { key:`${prefix}mode.${mode.id}.pi`, label:`${record.name} · ${mode.name} · PI`, automatic:mode.cost, group:"Técnicas" },
      );
      const faces = /d(\d+)/i.exec(mode.benefit ?? "");
      if (faces) targets.push({ key:`${prefix}mode.${mode.id}.faces`, label:`${record.name} · ${mode.name} · faces do dado`, automatic:Number(faces[1]), group:"Técnicas" });
    }
  }
  return targets;
}
