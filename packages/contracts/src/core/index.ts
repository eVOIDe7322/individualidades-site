import { z } from "zod";

/** DTO de metadados, não contrato de dados de Sheet ou engine de RPG. */
export const rpgSystemDefinitionSchema = z.object({
  id: z.string(),
  name: z.string(),
}).strict();

export type RpgSystemDefinitionDto = z.infer<typeof rpgSystemDefinitionSchema>;

export { createSheetCommandSchema, createSheetResultSchema, sheetNameSchema } from "./sheets.ts";
export type { CreateSheetCommand, CreateSheetResult } from "./sheets.ts";
export { availableTemplateVersionSchema, availableTemplatesSchema, sheetSummarySchema, sheetListSchema } from "./sheets.ts";
export type { AvailableTemplateVersion, SheetSummary } from "./sheets.ts";
export { sheetHistorySchema } from "./sheets.ts";
export { sheetMemberRoleSchema, sheetMemberSchema, sheetMembersSchema, manageSheetMemberCommandSchema } from "./sheets.ts";
export type { SheetMember, ManageSheetMemberCommand } from "./sheets.ts";
export { managedTemplateSchema, managedTemplatesSchema, templateGrantSchema, templateGrantsSchema, templateVersionSchema, templateVersionsSchema, manageTemplateGrantResultSchema, createTemplateDraftResultSchema, publishTemplateDraftResultSchema, templateAuthorRecoveryCandidateSchema, templateAuthorRecoveryCandidatesSchema } from "./template-management.ts";
export type { ManagedTemplate, TemplateGrant, TemplateVersion, TemplateAuthorRecoveryCandidate } from "./template-management.ts";
export { createTemplateResultSchema, templateRevisionResultSchema, templateEditorialHistorySchema, discardTemplateDraftResultSchema } from "./template-management.ts";
export { platformAccessEntrySchema, platformAccessListSchema } from "./platform-access.ts";
export type { PlatformAccessEntry } from "./platform-access.ts";
