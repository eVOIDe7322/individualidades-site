import { z } from "zod";
import { sheetNameSchema } from "../../core/index.ts";

const emptyRecords = () => z.array(z.never());
const unconfiguredResource = () => z.object({ current: z.null(), temporary: z.literal(0) }).strict();
const acceptedRulesetSourceHashes = [
  "1806b11741ff74220bf5d222f58d9380bb2592727f3f8ad4dcca621fb141be57",
  "2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57",
  "8e8bd7cc7b44c855c10c0abdd78b018622d8784f63075e2a42352d3396672d43",
] as const;

/** Initial creation only: no unvalidated content records, choices or effects. */
export const individualidadesInitialSheetStateSchema = z.object({
  schemaVersion: z.literal(1),
  sheetType: z.literal("character"),
  // Preserve the source edition of existing records.
  rulesetSourceHash: z.enum(acceptedRulesetSourceHashes),
  characterName: sheetNameSchema,
  campaign: z.null(),
  experience: z.literal(0),
  attributes: z.object({
    strength: z.literal(1), speed: z.literal(1), intelligence: z.literal(1),
    charisma: z.literal(1), constitution: z.literal(1), technique: z.literal(1), power: z.literal(1),
  }).strict(),
  trainingPointsReceived: z.literal(25),
  resources: z.object({
    health: unconfiguredResource(),
    stamina: unconfiguredResource(),
    individuality: z.object({ current: z.null(), maximum: z.null(), reserved: z.literal(0), temporary: z.literal(0) }).strict(),
  }).strict(),
  combatBonuses: z.object({
    passiveDefense: z.literal(0), movement: z.literal(0), dodge: z.literal(0),
    block: z.literal(0), maxHealth: z.literal(0), maxStamina: z.literal(0),
  }).strict(),
  choices: z.object({ variantId: z.null(), personalityId: z.null(), specializationId: z.null(), focusId: z.null() }).strict(),
  base: z.object({
    concept: z.null(), limits: z.null(), source: z.null(), recovery: z.null(), conversion: z.null(),
    attackAttribute: z.null(), dcAttribute: z.null(), attackBonus: z.literal(0), dcBonus: z.literal(0),
    qualities: emptyRecords(), defects: emptyRecords(),
  }).strict(),
  skills: emptyRecords(), talents: emptyRecords(), chosenAbilities: emptyRecords(),
  basicAbilityChoices: emptyRecords(), techniques: emptyRecords(), conditions: emptyRecords(),
  damageDefenses: emptyRecords(), trainingEntries: emptyRecords(), equipment: emptyRecords(),
  personalityRelationship: z.null(), notes: z.null(), money: z.null(), popularity: z.null(), successPoints: z.null(),
}).strict();

export const individualidadesExperienceSchema = z.number().int().min(0).max(Number.MAX_SAFE_INTEGER);

export type IndividualidadesInitialSheetStateDto = z.infer<typeof individualidadesInitialSheetStateSchema>;
