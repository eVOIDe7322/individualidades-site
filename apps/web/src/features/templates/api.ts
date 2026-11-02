import { availableTemplatesSchema, createTemplateDraftResultSchema, manageTemplateGrantResultSchema, managedTemplatesSchema, publishTemplateDraftResultSchema, templateAuthorRecoveryCandidatesSchema, templateGrantsSchema, templateVersionsSchema } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";
import { discardTemplateDraftResultSchema } from "@individualidades/contracts/core";

export async function listAvailableTemplates() {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc("list_available_templates");
  if (error) throw new Error("Não foi possível carregar os templates disponíveis.");
  return availableTemplatesSchema.parse(data);
}

async function call<T>(name: string, args: Record<string, unknown>, parse: (data: unknown) => T): Promise<T> {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc(name, args);
  if (error) throw new Error("Não foi possível concluir a operação. Confira o acesso e tente novamente.");
  return parse(data);
}
export const listManagedTemplates = () => call("list_managed_templates", {}, data => managedTemplatesSchema.parse(data));
export const discardTemplateDraft = (templateId: string, versionId: string, head: string | null, commandId: string) => call("template_authoring", { operation: "DISCARD", template_id: templateId, version_id: versionId, expected_revision: head, command_id: commandId }, data => discardTemplateDraftResultSchema.parse(data));
export const listTemplateGrants = (templateId: string) => call("list_template_grants", { template_id: templateId }, data => templateGrantsSchema.parse(data));
export const listTemplateVersions = (templateId: string) => call("list_template_versions", { template_id: templateId }, data => templateVersionsSchema.parse(data));
export const manageTemplateGrant = (templateId: string, operation: "ADD" | "REMOVE", target: { email: string } | { userId: string }, reason: string) => call("manage_template_grant", {
  template_id: templateId, operation, target_email: "email" in target ? target.email : null,
  target_user_id: "userId" in target ? target.userId : null, reason,
}, data => manageTemplateGrantResultSchema.parse(data));
export const createTemplateDraft = (templateId: string, sourceVersionId: string, commandId: string) => call("create_template_draft", {
  template_id: templateId, source_version_id: sourceVersionId, command_id: commandId,
}, data => createTemplateDraftResultSchema.parse(data));
export const publishTemplateDraft = (templateId: string, versionId: string, expectedRevision?: string | null) => call(expectedRevision ? "publish_template_revision" : "publish_template_draft", {
  template_id: templateId, version_id: versionId, ...(expectedRevision ? { expected_revision: expectedRevision } : {}),
}, data => publishTemplateDraftResultSchema.parse(data));
export async function setCurrentTemplateVersion(templateId: string, versionId: string) {
  await call("set_current_template_version", { template_id: templateId, version_id: versionId }, data => data);
}
export async function retireTemplateVersion(templateId: string, versionId: string) {
  await call("retire_template_version", { template_id: templateId, version_id: versionId }, data => data);
}
export const listTemplateAuthorRecoveryCandidates = () => call("list_template_author_recovery_candidates", {}, data => templateAuthorRecoveryCandidatesSchema.parse(data));
export async function recoverTemplateAuthor(templateId: string, email: string, reason: string) {
  await call("recover_template_author", { template_id: templateId, target_email: email.trim(), reason: reason.trim() }, data => data);
}
