import { platformAccessListSchema } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";

export async function listPlatformAccess() {
  const client = getSupabaseClient();
  if (!client) throw new Error("Não foi possível carregar os acessos.");
  const { data, error } = await client.functions.invoke("admin-list-access", { body: {} });
  if (error || !data || typeof data !== "object" || !Array.isArray(data.entries)) {
    throw new Error("Não foi possível carregar os acessos.");
  }
  return platformAccessListSchema.parse(data.entries);
}
