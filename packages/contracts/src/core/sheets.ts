import { z } from "zod";

export const sheetNameSchema = z.string().trim().min(1).max(160);

/** Identity, ownership, system and initial RPG state are resolved on the server. */
export const createSheetCommandSchema = z.object({
  commandId: z.string().uuid(),
  templateVersionId: z.string().uuid(),
  name: sheetNameSchema,
}).strict();

export const createSheetResultSchema = z.object({
  sheetId: z.string().uuid(),
  systemId: z.string().min(1).max(128),
  templateId: z.string().uuid(),
  templateVersionId: z.string().uuid(),
  name: sheetNameSchema,
}).strict();

export type CreateSheetCommand = z.infer<typeof createSheetCommandSchema>;
export type CreateSheetResult = z.infer<typeof createSheetResultSchema>;

export const availableTemplateVersionSchema = z.object({
  templateVersionId: z.string().uuid(), templateId: z.string().uuid(),
  systemId: z.string().min(1), systemName: z.string().min(1), templateName: z.string().min(1),
  versionLabel: z.string().min(1), publishedAt: z.string().datetime({ offset: true }), isCurrent: z.boolean(),
}).strict();
export const sheetSummarySchema = createSheetResultSchema.extend({
  systemName: z.string().min(1), templateName: z.string().min(1), versionLabel: z.string().min(1),
  createdAt: z.string().datetime({ offset: true }), memberRole: z.enum(["OWNER", "EDITOR", "VIEWER"]),
}).strict();
export const availableTemplatesSchema = z.array(availableTemplateVersionSchema);
export const sheetListSchema = z.array(sheetSummarySchema);
export type AvailableTemplateVersion = z.infer<typeof availableTemplateVersionSchema>;
export type SheetSummary = z.infer<typeof sheetSummarySchema>;
export const sheetHistorySchema = z.array(z.object({ revision: z.number().int(), author_id: z.string().uuid(), occurred_at: z.string().datetime({ offset: true }), change_data: z.record(z.string(), z.unknown()) }).strict());

export const sheetMemberRoleSchema = z.enum(["OWNER", "EDITOR", "VIEWER"]);
export const sheetMemberSchema = z.object({
  userId: z.string().uuid(),
  email: z.string().email(),
  role: sheetMemberRoleSchema,
}).strict();
export const sheetMembersSchema = z.array(sheetMemberSchema);
export const manageSheetMemberCommandSchema = z.discriminatedUnion("operation", [
  z.object({ sheetId: z.string().uuid(), operation: z.literal("UPSERT"), email: z.string().trim().email().max(320), role: z.enum(["EDITOR", "VIEWER"]) }).strict(),
  z.object({ sheetId: z.string().uuid(), operation: z.literal("REMOVE"), userId: z.string().uuid() }).strict(),
]);
export type SheetMember = z.infer<typeof sheetMemberSchema>;
export type ManageSheetMemberCommand = z.infer<typeof manageSheetMemberCommandSchema>;
