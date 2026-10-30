import { normalizeSheetName } from "../../core/index.ts";

export const individualidadesRulesetSourceHash = "1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57";

/** Creation-only format. Future editing commands need their own concrete schemas. */
export interface IndividualidadesInitialSheetState {
  readonly schemaVersion: 1;
  readonly sheetType: "character";
  readonly rulesetSourceHash: typeof individualidadesRulesetSourceHash;
  readonly characterName: string;
  readonly campaign: null;
  readonly experience: 0;
  readonly attributes: {
    readonly strength: 1; readonly speed: 1; readonly intelligence: 1;
    readonly charisma: 1; readonly constitution: 1; readonly technique: 1; readonly power: 1;
  };
  readonly trainingPointsReceived: 25;
  readonly resources: {
    readonly health: { readonly current: null; readonly temporary: 0 };
    readonly stamina: { readonly current: null; readonly temporary: 0 };
    readonly individuality: { readonly current: null; readonly maximum: null; readonly reserved: 0; readonly temporary: 0 };
  };
  readonly combatBonuses: {
    readonly passiveDefense: 0; readonly movement: 0; readonly dodge: 0;
    readonly block: 0; readonly maxHealth: 0; readonly maxStamina: 0;
  };
  readonly choices: {
    readonly variantId: null; readonly personalityId: null;
    readonly specializationId: null; readonly focusId: null;
  };
  readonly base: {
    readonly concept: null; readonly limits: null; readonly source: null;
    readonly recovery: null; readonly conversion: null;
    readonly attackAttribute: null; readonly dcAttribute: null;
    readonly attackBonus: 0; readonly dcBonus: 0;
    readonly qualities: readonly never[]; readonly defects: readonly never[];
  };
  readonly skills: readonly never[];
  readonly talents: readonly never[];
  readonly chosenAbilities: readonly never[];
  readonly basicAbilityChoices: readonly never[];
  readonly techniques: readonly never[];
  readonly conditions: readonly never[];
  readonly damageDefenses: readonly never[];
  readonly trainingEntries: readonly never[];
  readonly equipment: readonly never[];
  readonly personalityRelationship: null;
  readonly notes: null;
  readonly money: null;
  readonly popularity: null;
  readonly successPoints: null;
}

/** DECISION-063. Does not select content or apply RPG effects. */
export function createIndividualidadesInitialSheet(name: string): IndividualidadesInitialSheetState {
  return {
    schemaVersion: 1,
    sheetType: "character",
    rulesetSourceHash: individualidadesRulesetSourceHash,
    characterName: normalizeSheetName(name),
    campaign: null,
    experience: 0,
    attributes: { strength: 1, speed: 1, intelligence: 1, charisma: 1, constitution: 1, technique: 1, power: 1 },
    trainingPointsReceived: 25,
    resources: {
      health: { current: null, temporary: 0 },
      stamina: { current: null, temporary: 0 },
      individuality: { current: null, maximum: null, reserved: 0, temporary: 0 },
    },
    combatBonuses: { passiveDefense: 0, movement: 0, dodge: 0, block: 0, maxHealth: 0, maxStamina: 0 },
    choices: { variantId: null, personalityId: null, specializationId: null, focusId: null },
    base: {
      concept: null, limits: null, source: null, recovery: null, conversion: null,
      attackAttribute: null, dcAttribute: null, attackBonus: 0, dcBonus: 0,
      qualities: [], defects: [],
    },
    skills: [], talents: [], chosenAbilities: [], basicAbilityChoices: [], techniques: [],
    conditions: [], damageDefenses: [], trainingEntries: [], equipment: [],
    personalityRelationship: null, notes: null, money: null, popularity: null, successPoints: null,
  };
}
