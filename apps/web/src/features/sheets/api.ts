import { createSheetCommandSchema, createSheetResultSchema, manageSheetMemberCommandSchema, sheetListSchema, sheetMembersSchema, sheetSummarySchema, type CreateSheetCommand, type ManageSheetMemberCommand } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";

type MembershipRpcResult = { data: unknown; error: { message: string } | null };
type MembershipRpcClient = {
  rpc(name: "list_sheet_members", args: { target_sheet: string }): PromiseLike<MembershipRpcResult>;
  rpc(name: "manage_sheet_member", args: { target_sheet: string; operation: "UPSERT" | "REMOVE"; target_email: string | null; target_user_id: string | null; target_role: "EDITOR" | "VIEWER" | null }): PromiseLike<MembershipRpcResult>;
};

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

export async function listSheetMembers(sheetId: string) {
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  // The generated DB types use non-null strings for every RPC argument, while this
  // protocol sends null for the mutually exclusive UPSERT/REMOVE fields. Keep that
  // nullability adapter local to the Sheets API instead of editing generated types.
  const rpcClient = client as unknown as MembershipRpcClient;
  const { data, error } = await rpcClient.rpc("list_sheet_members", { target_sheet: sheetId });
  if (error) throw new Error("Não foi possível carregar as pessoas com acesso.");
  return sheetMembersSchema.parse(data);
}

export async function manageSheetMember(command: ManageSheetMemberCommand) {
  const request = manageSheetMemberCommandSchema.parse(command);
  const client = getSupabaseClient();
  if (!client) throw new Error("Acesso indisponível.");
  const rpcClient = client as unknown as MembershipRpcClient;
  const { error } = await rpcClient.rpc("manage_sheet_member", {
    target_sheet: request.sheetId,
    operation: request.operation,
    target_email: request.operation === "UPSERT" ? request.email : null,
    target_user_id: request.operation === "REMOVE" ? request.userId : null,
    target_role: request.operation === "UPSERT" ? request.role : null,
  });
  if (error) throw new Error("Não foi possível atualizar o compartilhamento. Confira se a conta tem acesso à plataforma.");
}
