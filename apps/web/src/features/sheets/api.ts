import { createSheetCommandSchema, createSheetResultSchema, sheetListSchema, sheetSummarySchema, type CreateSheetCommand } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";

export async function listSheets() {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc("list_my_sheets");
  if (error) throw new Error("Não foi possível carregar suas fichas.");
  return sheetListSchema.parse(data);
}

export async function readSheet(sheetId: string) {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc("read_sheet", { sheet_id: sheetId });
  if (error) throw new Error("Ficha indisponível ou sem permissão de acesso.");
  return sheetSummarySchema.parse(data);
}

export async function createSheet(command: CreateSheetCommand) {
  const request = createSheetCommandSchema.parse(command);
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const { data, error } = await client.rpc("create_sheet_from_template", {
    command_id: request.commandId, template_version_id: request.templateVersionId, name: request.name,
  });
  if (error) throw new Error("Não foi possível confirmar a criação. Tente novamente com o mesmo pedido.");
  return createSheetResultSchema.parse(data);
}
