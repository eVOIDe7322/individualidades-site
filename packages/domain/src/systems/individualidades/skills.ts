/** Current book V1.0 §6.1 (PDF 91–92), Penpot GERAL-10/11/12/13. */
export const individualidadesSkills = [
  ["acrobatics", "Acrobacia", "speed", "VEL"], ["athletics", "Atletismo", "strength", "FOR"],
  ["performance", "Atuação", "charisma", "CAR"], ["diplomacy", "Diplomacia", "charisma", "CAR"],
  ["deception", "Enganação", "charisma", "CAR"], ["dodge", "Esquiva", "speed", "VEL"],
  ["fortitude", "Fortitude", "constitution", "CON"], ["stealth", "Furtividade", "speed", "VEL"],
  ["history", "História", "intelligence", "INT"], ["initiative", "Iniciativa", "speed", "VEL"],
  ["inspiration", "Inspiração", "charisma", "CAR"], ["intimidation", "Intimidação", "charisma", "CAR"],
  ["investigation", "Investigação", "intelligence", "INT"], ["fight", "Luta", "technique", "TEC"],
  ["medicine", "Medicina", "intelligence", "INT"], ["perception", "Percepção", "intelligence", "INT"],
  ["prediction", "Previsão", "technique", "TEC"], ["provocation", "Provocação", "charisma", "CAR"],
  ["reflex", "Reflexo", "speed", "VEL"], ["survival", "Sobrevivência", "intelligence", "INT"],
  ["tactics", "Tática", "intelligence", "INT"], ["technology", "Tecnologia", "intelligence", "INT"],
  ["will", "Vontade", "power", "POD"],
] as const;

export function skillTotal(attribute: number, trained: boolean, proficiency: number, others: number) {
  return Math.floor(attribute + (trained ? proficiency : 0) + others);
}

/** User decision: round the completed expression down; no intermediate rounding. */
export function resourceMaximums(strength: number, constitution: number, power: number, level: number, healthBonus: number, staminaBonus: number) {
  return {
    health: Math.floor((strength / 2 + constitution + 1) * 2 + 10 + (level - 1) * (constitution + strength / 2) + healthBonus),
    stamina: Math.floor((level === 1 ? constitution / 2 + power + 1 : level + constitution / 2 + power) + staminaBonus),
  };
}
