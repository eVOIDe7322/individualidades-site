import { z } from "zod";
import { individualidadesCatalogItemSchema } from "./catalog.ts";
import { individualidadesOfficialAbilitySchema } from "./official-abilities.ts";
import { individualidadesEditableValuesSchema, individualidadesSkillEntrySchema, qualitiesRecordSchema, defectsRecordSchema, equipmentRecordSchema, techniquesRecordSchema, talentsRecordSchema, chosen_abilitiesRecordSchema, training_entriesRecordSchema, damage_defensesRecordSchema } from "./editable-sheet.ts";

const templateTalentRecordSchema = talentsRecordSchema.omit({ remaining_uses: true });
const templateAbilityRecordSchema = chosen_abilitiesRecordSchema.omit({ remaining_uses: true });

/** Official catalog references only. The definition text is resolved from the current published catalog. */
export const individualidadesTemplateContentReferenceSchema = z.object({
  contentType: z.enum(["variant", "personality", "talent", "ability", "equipment", "training"]),
  catalogItemId: z.string().uuid(),
  instanceId: z.string().uuid(),
}).strict();

const templateValuesSchema = individualidadesEditableValuesSchema.pick({
  campaign: true,
  experience: true,
  strength: true,
  speed: true,
  intelligence: true,
  charisma: true,
  constitution: true,
  technique: true,
  power: true,
  training_points_received: true,
  individuality_maximum: true,
  bonus_passive_defense: true,
  bonus_movement: true,
  bonus_dodge: true,
  bonus_block: true,
  bonus_health: true,
  bonus_stamina: true,
  specialization: true,
  focus: true,
  personality_relationship: true,
  concept: true,
  limits: true,
  source: true,
  recovery: true,
  conversion: true,
  attack_skill: true,
  attack_attribute: true,
  dc_attribute: true,
  attack_bonus: true,
  dc_bonus: true,
}).strict();

/**
 * Versioned, system-owned initial content. This deliberately is not the editable Sheet DTO:
 * session values, formula overrides, derived basic abilities, and private content are excluded.
 */
export const individualidadesTemplateDefinitionSchema = z.object({
  schemaVersion: z.literal(1),
  rulesetSourceHash: z.string().regex(/^[a-f0-9]{64}$/),
  values: templateValuesSchema,
  skills: z.array(individualidadesSkillEntrySchema),
  officialContent: z.array(individualidadesTemplateContentReferenceSchema),
  qualities: z.array(qualitiesRecordSchema),
  defects: z.array(defectsRecordSchema),
  equipment: z.array(equipmentRecordSchema),
  techniques: z.array(techniquesRecordSchema),
  talents: z.array(templateTalentRecordSchema),
  chosenAbilities: z.array(templateAbilityRecordSchema),
  trainingEntries: z.array(training_entriesRecordSchema),
  damageDefenses: z.array(damage_defensesRecordSchema),
}).strict().superRefine((definition, context) => {
  const ids = new Set<string>();
  for (const [index, technique] of definition.techniques.entries()) {
    if (technique.configuration?.reserve_active || technique.construction?.modifications.some(item => item.origin === "CUSTOM")) {
      context.addIssue({ code: "custom", path: ["techniques", index], message: "Session reservations and private modifications are excluded from Templates" });
    }
  }
  for (const [index, reference] of definition.officialContent.entries()) {
    if (ids.has(reference.instanceId)) {
      context.addIssue({ code: z.ZodIssueCode.custom, path: ["officialContent", index, "instanceId"], message: "Duplicate content instance id" });
    }
    ids.add(reference.instanceId);
    const collection = reference.contentType === "talent" ? definition.talents : reference.contentType === "ability" ? definition.chosenAbilities : reference.contentType === "equipment" ? definition.equipment : reference.contentType === "training" ? definition.trainingEntries : null;
    if (collection && !collection.some(record => record.id === reference.instanceId)) {
      context.addIssue({ code: "custom", path: ["officialContent", index], message: "Official reference must identify a construction record" });
    }
    if (reference.contentType === "variant" && definition.officialContent.filter(item => item.contentType === "variant").length > 1) {
      context.addIssue({ code: z.ZodIssueCode.custom, path: ["officialContent", index], message: "Only one variant may be selected" });
    }
    if (reference.contentType === "personality" && definition.officialContent.filter(item => item.contentType === "personality").length > 1) {
      context.addIssue({ code: z.ZodIssueCode.custom, path: ["officialContent", index], message: "Only one personality may be selected" });
    }
  }
});

export type IndividualidadesTemplateDefinition = z.infer<typeof individualidadesTemplateDefinitionSchema>;
export const individualidadesTemplateCatalogSchema = z.object({ catalog: z.array(individualidadesCatalogItemSchema), basicAbilities: z.array(individualidadesOfficialAbilitySchema) }).strict();
export const individualidadesPublishedTemplateSchema = individualidadesTemplateCatalogSchema.extend({ definition: individualidadesTemplateDefinitionSchema }).strict();
export const individualidadesTemplateRevisionSchema = z.object({ revisionId: z.string().uuid(), definition: individualidadesTemplateDefinitionSchema }).strict();

export const individualidadesTemplateDraftSchema = z.object({
  versionId: z.string().uuid(),
  revisionId: z.string().uuid().nullable(),
  definition: individualidadesTemplateDefinitionSchema,
}).strict();
export const saveIndividualidadesTemplateDraftSchema = z.object({
  templateId: z.string().uuid(), versionId: z.string().uuid(), commandId: z.string().uuid(),
  expectedRevision: z.string().uuid().nullable(), definition: individualidadesTemplateDefinitionSchema,
}).strict();

export const individualidadesTemplateRulesetSourceHash = "2fb7f83ca38b988300ed1ac15dd93837e5eb014dab13565177c274c9d51ffc57";

/** DECISION-063 initializer for a first draft; it is not a published version or a Sheet. */
export function createEmptyIndividualidadesTemplateDefinition(): IndividualidadesTemplateDefinition {
  return individualidadesTemplateDefinitionSchema.parse({
    schemaVersion: 1,
    rulesetSourceHash: individualidadesTemplateRulesetSourceHash,
    values: {
      campaign: null, experience: 0,
      strength: 1, speed: 1, intelligence: 1, charisma: 1, constitution: 1, technique: 1, power: 1,
      training_points_received: 25, individuality_maximum: null,
      bonus_passive_defense: 0, bonus_movement: 0, bonus_dodge: 0, bonus_block: 0, bonus_health: 0, bonus_stamina: 0,
      specialization: null, focus: null, personality_relationship: null,
      concept: null, limits: null, source: null, recovery: null, conversion: null,
      attack_skill: null, attack_attribute: null, dc_attribute: null, attack_bonus: 0, dc_bonus: 0,
    },
    skills: [], officialContent: [], qualities: [], defects: [], equipment: [], techniques: [],
    talents: [], chosenAbilities: [], trainingEntries: [], damageDefenses: [],
  });
}
