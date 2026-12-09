import type { RpgSystemDefinition } from "../../core/index.ts";

export const individualidadesSystemDefinition = Object.freeze({
  id: "individualidades",
  name: "Individualidades",
} satisfies RpgSystemDefinition);

export { individualidadesXpProgression, progressionFromExperience } from "./progression.ts";
export type { IndividualidadesProgression } from "./progression.ts";
export { expansionOfReserveTrainingId, individualidadesPiMaximum } from "./pi-maximum.ts";
export { individualidadesTrainingHealthBonus, individualidadesTrainingStaminaBonus, individualidadesTrainingAttributeBonuses, individualidadesAttributes, individualidadesImproveAttributeTrainingId } from "./training-effects.ts";
export type { IndividualidadesAttribute } from "./training-effects.ts";
export { createIndividualidadesInitialSheet, individualidadesRulesetSourceHash } from "./initial-sheet.ts";
export type { IndividualidadesInitialSheetState } from "./initial-sheet.ts";
export { individualidadesSkills, skillTotal, resourceMaximums } from "./skills.ts";
export { calculateDescription, descriptionVariables } from "./description-calculation.ts";
export { applyCalculationFormula } from "./description-calculation.ts";
export type { DescriptionVariables } from "./description-calculation.ts";
export { individualityCombat, techniqueSpaces, techniqueRange, techniqueReadout, qualityDiscountLimit, modificationDiscount } from "./techniques.ts";
export { techniqueArchetypes, techniqueEffectAttributes, findTechniqueArchetype, findTechniqueAttribute, techniqueLimitations } from "./technique-archetypes.ts";
export type { TechniqueArchetypeId } from "./technique-archetypes.ts";
export { calculateTechnique, techniquePotencyDie, techniqueMastery } from "./technique-calculations.ts";
export type { TechniqueCalculationConfiguration, TechniqueCalculationContext, CalculableTechnique, TechniqueModeResult } from "./technique-calculations.ts";
export { summarizeTechniquePiCommitments, type TechniquePiCommitmentInput } from "./pi-commitments.ts";
