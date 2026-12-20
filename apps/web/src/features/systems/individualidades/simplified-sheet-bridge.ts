import type { SupabaseClient } from "@supabase/supabase-js";

export const sheetChannel = "individualidades-simplificada-v1";
const table = "individualidades_sheet_cloud";
type Snapshot = { version: 1; characters: unknown[] };
type Request =
  | { channel: typeof sheetChannel; id: number; operation: "read" }
  | { channel: typeof sheetChannel; id: number; operation: "write"; revision: number; snapshot: Snapshot };

function isSnapshot(value: unknown): value is Snapshot {
  if (!value || typeof value !== "object") return false;
  const record = value as Record<string, unknown>;
  return record["version"] === 1 && Array.isArray(record["characters"]) && record["characters"].length > 0;
}

export function isSheetRequest(value: unknown): value is Request {
  if (!value || typeof value !== "object") return false;
  const data = value as Record<string, unknown>;
  if (data["channel"] !== sheetChannel || !Number.isSafeInteger(data["id"])) return false;
  if (data["operation"] === "read") return true;
  const revision = data["revision"];
  return data["operation"] === "write" && typeof revision === "number" && Number.isSafeInteger(revision)
    && revision >= 0 && revision < 2147483647 && isSnapshot(data["snapshot"]);
}

export async function exchangeSheet(client: SupabaseClient, owner: string, request: Request) {
  const sheets = client.from(table);
  if (request.operation === "read") {
    const { data, error } = await sheets.select("revision,snapshot").eq("owner_id", owner).maybeSingle();
    if (error) throw new Error("Não foi possível abrir suas fichas na nuvem.");
    if (!data) return { revision: 0, data: null };
    if (!Number.isSafeInteger(data.revision) || data.revision <= 0 || !isSnapshot(data.snapshot)) {
      throw new Error("A cópia da nuvem tem formato incompatível.");
    }
    return { revision: data.revision, data: data.snapshot };
  }

  const revision = request.revision + 1;
  const update = { revision, snapshot: request.snapshot };
  const { data, error } = await (request.revision === 0
    ? sheets.insert({ owner_id: owner, ...update })
    : sheets.update(update).eq("owner_id", owner).eq("revision", request.revision))
    .select("revision").maybeSingle();
  if (error?.code === "23505" || (!error && !data)) return { conflict: true };
  if (error || data?.revision !== revision) throw new Error("Não foi possível salvar na nuvem. Você pode exportar a ficha em JSON.");
  return { revision };
}

export async function exchangeNativeSheet(client: SupabaseClient, sheetId: string, request: Request) {
  if (request.operation === "read") {
    const { data, error } = await client.rpc("read_individualidades_simplified_sheet", { target_sheet: sheetId });
    if (error || !data || !Number.isSafeInteger(data.revision)) throw new Error("Não foi possível abrir esta ficha.");
    if (data.character === null) return { revision: data.revision, data: null };
    if (!data.character || data.character.id !== sheetId) throw new Error("A ficha tem formato incompatível.");
    return { revision: data.revision, data: { version: 1, active: sheetId, characters: [data.character] } };
  }
  if (request.snapshot.characters.length !== 1) throw new Error("Este modelo salva um personagem por ficha.");
  const character = request.snapshot.characters[0];
  if (!character || typeof character !== "object" || !("id" in character) || character.id !== sheetId) {
    throw new Error("O personagem não corresponde à ficha aberta.");
  }
  const { data, error } = await client.rpc("save_individualidades_simplified_sheet", {
    target_sheet: sheetId,
    expected_revision: request.revision,
    character_data: character,
  });
  if (!error && data?.conflict === true) return { conflict: true };
  if (error || data?.revision !== request.revision + 1) throw new Error("Não foi possível salvar esta ficha. Você pode exportá-la em JSON.");
  return { revision: data.revision };
}
