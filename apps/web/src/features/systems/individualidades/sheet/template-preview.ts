import { individualidadesEditableSheetSchema, type IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { createIndividualidadesInitialSheet, individualidadesSkills } from "@individualidades/domain/systems/individualidades";

/** Read-only rendering of the system's blank-template defaults; never persisted. */
export function createIndividualidadesTemplatePreview(): IndividualidadesEditableSheet {
  const initial = createIndividualidadesInitialSheet("Prévia do template");
  return individualidadesEditableSheetSchema.parse({
    revision: 0,
    values: {
      character_name: initial.characterName, campaign: initial.campaign, experience: initial.experience,
      strength: initial.attributes.strength, speed: initial.attributes.speed, intelligence: initial.attributes.intelligence,
      charisma: initial.attributes.charisma, constitution: initial.attributes.constitution, technique: initial.attributes.technique,
      power: initial.attributes.power, training_points_received: initial.trainingPointsReceived,
      health_current: initial.resources.health.current, health_temporary: initial.resources.health.temporary,
      stamina_current: initial.resources.stamina.current, stamina_temporary: initial.resources.stamina.temporary,
      individuality_current: initial.resources.individuality.current, individuality_maximum: initial.resources.individuality.maximum,
      individuality_reserved: initial.resources.individuality.reserved, individuality_temporary: initial.resources.individuality.temporary,
      bonus_passive_defense: initial.combatBonuses.passiveDefense, bonus_movement: initial.combatBonuses.movement,
      bonus_dodge: initial.combatBonuses.dodge, bonus_block: initial.combatBonuses.block,
      bonus_health: initial.combatBonuses.maxHealth, bonus_stamina: initial.combatBonuses.maxStamina,
      specialization: null, focus: null, variant: null, personality: null, personality_relationship: initial.personalityRelationship,
      personality_uses: 0, concept: initial.base.concept, limits: initial.base.limits, source: initial.base.source,
      recovery: initial.base.recovery, conversion: initial.base.conversion, attack_skill: null,
      attack_attribute: initial.base.attackAttribute, dc_attribute: initial.base.dcAttribute,
      attack_bonus: initial.base.attackBonus, dc_bonus: initial.base.dcBonus, notes: initial.notes, money: initial.money,
      popularity: initial.popularity, success_points: initial.successPoints, available_creations: null,
    },
    skills: individualidadesSkills.map(([id]) => ({ id, trained: false, others: 0 })),
    calculation_formulas: [], content: [], basic_abilities: [], conditions: [], damage_defenses: [], qualities: [], defects: [],
    training_entries: [], equipment: [], techniques: [], talents: [], chosen_abilities: [],
  });
}
