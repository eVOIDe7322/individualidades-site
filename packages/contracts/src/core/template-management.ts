import { z } from "zod";

export const managedTemplateSchema = z.object({
  templateId: z.string().uuid(), systemId: z.string().min(1), systemName: z.string().min(1),
  templateName: z.string().min(1), currentVersionId: z.string().uuid().nullable(), currentVersionLabel: z.string().nullable(),
}).strict();
export const managedTemplatesSchema = z.array(managedTemplateSchema);
export const templateGrantSchema = z.object({ userId: z.string().uuid(), email: z.string().email(), eligible: z.boolean() }).strict();
export const templateGrantsSchema = z.array(templateGrantSchema);
export const templateVersionSchema = z.object({
  versionId: z.string().uuid(), versionLabel: z.string().nullable(), status: z.enum(["DRAFT", "PUBLISHED", "RETIRED"]),
  sourceVersionId: z.string().uuid().nullable(), sourceVersionLabel: z.string().nullable(), isCurrent: z.boolean(),
  headRevisionId: z.string().uuid().nullable().optional(),
  createdAt: z.string().datetime({ offset: true }),
}).strict();
export const templateVersionsSchema = z.array(templateVersionSchema);
export const manageTemplateGrantResultSchema = z.object({ completed: z.boolean(), changed: z.boolean().optional() }).strict();
export const createTemplateDraftResultSchema = z.object({ versionId: z.string().uuid(), sourceVersionId: z.string().uuid(), status: z.literal("DRAFT") }).strict();
export const publishTemplateDraftResultSchema = z.object({ versionId: z.string().uuid(), versionLabel: z.string().min(1) }).strict();
export const templateAuthorRecoveryCandidateSchema = z.object({ templateId: z.string().uuid(), templateName: z.string().min(1), systemName: z.string().min(1), authorEmail: z.string().email().nullable() }).strict();
export const templateAuthorRecoveryCandidatesSchema = z.array(templateAuthorRecoveryCandidateSchema);
export type ManagedTemplate = z.infer<typeof managedTemplateSchema>;
export type TemplateGrant = z.infer<typeof templateGrantSchema>;
export type TemplateVersion = z.infer<typeof templateVersionSchema>;
export type TemplateAuthorRecoveryCandidate = z.infer<typeof templateAuthorRecoveryCandidateSchema>;

export const createTemplateResultSchema = z.object({ templateId: z.string().uuid(), versionId: z.string().uuid(), revisionId: z.string().uuid() }).strict();
export const templateRevisionResultSchema = z.object({ versionId: z.string().uuid(), revisionId: z.string().uuid() }).strict();
export const discardTemplateDraftResultSchema = z.object({ versionId: z.string().uuid(), discarded: z.literal(true) }).strict();
export const templateEditorialHistorySchema = z.array(z.object({
  revisionId: z.string().uuid(), sequence: z.number().int().positive(), authorId: z.string().uuid(),
  createdAt: z.string().datetime({ offset: true }), checksum: z.string().regex(/^[a-f0-9]{64}$/),
}).strict());
