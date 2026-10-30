import { availableTemplatesSchema } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";

export async function listAvailableTemplates() {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc("list_available_templates");
  if (error) throw new Error("Não foi possível carregar os templates disponíveis.");
  return availableTemplatesSchema.parse(data);
}
