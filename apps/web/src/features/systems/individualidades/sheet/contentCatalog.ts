import { individualidadesCatalogItemSchema } from "@individualidades/contracts/systems/individualidades";
import { getSupabaseClient } from "../../../authentication";

export const contentCatalogQuery = (sheetId: string, userId: string) => ({
  queryKey: ["individualidades-catalog", userId, sheetId],
  queryFn: async () => {
    const response = await getSupabaseClient()!.rpc("read_individualidades_catalog", { sheet_id: sheetId });
    if (response.error || !Array.isArray(response.data)) throw new Error("Catálogo indisponível.");
    return response.data.map(item => individualidadesCatalogItemSchema.parse(item));
  }, retry: false, refetchInterval: 30000,
});
