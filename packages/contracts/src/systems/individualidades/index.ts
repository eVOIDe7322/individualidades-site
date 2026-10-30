import { z } from "zod";
export * from "./catalog.ts";
export * from "./official-abilities.ts";
import { rpgSystemDefinitionSchema } from "../../core/index.ts";

export const individualidadesSystemDefinitionSchema = rpgSystemDefinitionSchema.extend({
  id: z.literal("individualidades"),
});

export { individualidadesExperienceSchema, individualidadesInitialSheetStateSchema } from "./initial-sheet.ts";
export type { IndividualidadesInitialSheetStateDto } from "./initial-sheet.ts";

export { individualidadesEditableValuesSchema, individualidadesEditableSheetSchema, individualidadesSheetChangeSchema, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "./editable-sheet.ts";
