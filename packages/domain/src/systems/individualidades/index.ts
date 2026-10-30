import type { RpgSystemDefinition } from "../../core/index.ts";

export const individualidadesSystemDefinition = Object.freeze({
  id: "individualidades",
  name: "Individualidades",
} satisfies RpgSystemDefinition);

export { individualidadesXpProgression, progressionFromExperience } from "./progression.ts";
export type { IndividualidadesProgression } from "./progression.ts";
export { createIndividualidadesInitialSheet, individualidadesRulesetSourceHash } from "./initial-sheet.ts";
export type { IndividualidadesInitialSheetState } from "./initial-sheet.ts";
export { individualidadesSkills, skillTotal, resourceMaximums } from "./skills.ts";
export { calculateDescription, descriptionVariables } from "./description-calculation.ts";
export type { DescriptionVariables } from "./description-calculation.ts";
