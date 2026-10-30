import { createSheetCommandSchema, type CreateSheetCommand } from "@individualidades/contracts/core";
type CommandStorage = Pick<Storage, "getItem" | "setItem" | "removeItem">;
const key = (userId: string) => `fichas:pending-creation:${userId}`;

export function readPendingCreation(userId: string, storage: CommandStorage): CreateSheetCommand | null {
  try {
    const raw = storage.getItem(key(userId));
    if (!raw) return null;
    const result = createSheetCommandSchema.safeParse(JSON.parse(raw));
    return result.success ? result.data : null;
  } catch { return null; }
}
export function savePendingCreation(userId: string, command: CreateSheetCommand, storage: CommandStorage) {
  storage.setItem(key(userId), JSON.stringify(createSheetCommandSchema.parse(command)));
}
export function clearPendingCreation(userId: string, storage: CommandStorage) {
  try { storage.removeItem(key(userId)); } catch { /* A retained command remains safe to replay. */ }
}
