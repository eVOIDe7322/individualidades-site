import { templateEditorialHistorySchema, templateRevisionResultSchema } from "@individualidades/contracts/core";
import { individualidadesTemplateCatalogSchema, individualidadesPublishedTemplateSchema, individualidadesTemplateRevisionSchema, individualidadesTemplateDefinitionSchema, individualidadesTemplateDraftSchema, type IndividualidadesTemplateDefinition } from "@individualidades/contracts/systems/individualidades";
import { getSupabaseClient } from "../../authentication";

export class TemplateOperationError extends Error { constructor(readonly code: string) { super(code === "40001" ? "O rascunho foi alterado em outra sessão. Sua edição foi preservada." : "Não foi possível concluir a operação. Confira seu acesso e tente novamente."); } }
async function rpc(name: string, args: Record<string, unknown>) {
  const client = getSupabaseClient(); if (!client) throw new TemplateOperationError("42501");
  const result = await client.rpc(name, args); if (result.error) throw new TemplateOperationError(result.error.code); return result.data;
}
export const readTemplateCatalog = async (id: string) => individualidadesTemplateCatalogSchema.parse(await rpc("read_individualidades_template_catalog", { template_id: id }));
export const readPublishedTemplate = async (id: string) => individualidadesPublishedTemplateSchema.parse(await rpc("read_individualidades_template_preview", { version_id: id }));
export const readDraft = async (templateId: string, versionId: string) => individualidadesTemplateDraftSchema.parse(await rpc("template_authoring", { operation: "READ", template_id: templateId, version_id: versionId }));
export const readTemplateHistory = async (templateId: string, versionId: string) => templateEditorialHistorySchema.parse(await rpc("template_authoring", { operation: "HISTORY", template_id: templateId, version_id: versionId }));
export const saveDraft = async (templateId: string, versionId: string, revisionId: string | null, commandId: string, definition: IndividualidadesTemplateDefinition) => templateRevisionResultSchema.parse(await rpc("template_authoring", { operation: "SAVE", template_id: templateId, version_id: versionId, expected_revision: revisionId, command_id: commandId, definition: individualidadesTemplateDefinitionSchema.parse(definition) }));
export const restoreTemplateRevision = async (templateId: string, versionId: string, revisionId: string | null, sourceId: string, commandId: string, published: boolean) => templateRevisionResultSchema.parse(await rpc("template_authoring", { operation: published ? "COPY_REVISION" : "RESTORE", template_id: templateId, version_id: versionId, expected_revision: revisionId, source_revision: sourceId, command_id: commandId }));
export const readTemplateRevision = async (templateId: string, versionId: string, revisionId: string) => individualidadesTemplateRevisionSchema.parse(await rpc("template_authoring", { operation: "READ_REVISION", template_id: templateId, version_id: versionId, source_revision: revisionId }));
