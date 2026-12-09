import { useCallback, useEffect, useRef, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { individualidadesEditableSheetSchema, individualidadesSheetChangeSchema, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import { getSupabaseClient } from "../../../authentication";

export type SaveStatus = "saved" | "dirty" | "saving" | "error" | "conflict";
export function useEditableSheet(sheetId: string, userId: string, onStatus: (status: SaveStatus) => void, previewData?: IndividualidadesEditableSheet) {
  const cache = useQueryClient();
  const key = ["individualidades-editable", userId, sheetId];
  const revision = useRef(0);
  const pending = useRef<{ changes: IndividualidadesSheetChange; expected_revision: number; command_id: string } | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<"error" | "conflict" | null>(null);
  const dirty = useRef(false);
  const query = useQuery({ queryKey: key, queryFn: async () => {
    const response = await getSupabaseClient()!.rpc("read_individualidades_sheet", { sheet_id: sheetId });
    if (response.error) throw new Error("Ficha indisponível.");
    const state = individualidadesEditableSheetSchema.parse(response.data);
    const previous = cache.getQueryData<IndividualidadesEditableSheet>(["individualidades-editable", userId, sheetId]);
    if (previous && (dirty.current || pending.current || state.revision < revision.current)) return previous;
    revision.current = state.revision;
    return state;
  }, enabled: !previewData, ...(previewData ? { initialData: previewData, staleTime: Infinity } : {}), retry: false, refetchOnWindowFocus: () => !pending.current && !dirty.current, refetchInterval: () => pending.current || dirty.current ? false : 30000 });
  const saving = useRef(false);
  const markDirty = () => { dirty.current = true; onStatus("dirty"); };
  const markClean = () => { if (!pending.current) { dirty.current = false; setError(null); onStatus("saved"); } };
  useEffect(() => {
    const warn = (event: BeforeUnloadEvent) => { if (dirty.current || pending.current) event.preventDefault(); };
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, []);

  const transmit = useCallback(async () => {
    if (!pending.current || saving.current) return false;
    saving.current = true; setBusy(true); setError(null); onStatus("saving");
    try {
      const result = await getSupabaseClient()!.rpc("save_individualidades_sheet", { sheet_id: sheetId, ...pending.current });
      if (result.error) {
        const kind = result.error.code === "40001" ? "conflict" : "error";
        setError(kind); onStatus(kind); return false;
      }
      const state = individualidadesEditableSheetSchema.parse(result.data);
      revision.current = state.revision;
      cache.setQueryData(["individualidades-editable", userId, sheetId], state);
      pending.current = null; dirty.current = false; onStatus("saved");
      void cache.invalidateQueries({ queryKey: ["sheet-history", userId, sheetId] });
      return true;
    } catch { setError("error"); onStatus("error"); return false; }
    finally { saving.current = false; setBusy(false); }
  }, [cache, sheetId, userId, onStatus]);

  async function save(change: IndividualidadesSheetChange) {
    if (previewData) return false;
    if (pending.current || saving.current) return false;
    const parsed = individualidadesSheetChangeSchema.safeParse(change);
    if (!parsed.success) { setError("error"); onStatus("error"); return false; }
    pending.current = { changes: parsed.data, expected_revision: revision.current, command_id: crypto.randomUUID() };
    const changeData = parsed.data;
    cache.setQueryData<IndividualidadesEditableSheet>(["individualidades-editable", userId, sheetId], previous => {
      if (!previous) return previous;
      if ("catalog" in changeData) return previous;
      if ("calculation_formulas" in changeData) return { ...previous, calculation_formulas: changeData.calculation_formulas };
      if ("values" in changeData) {
        const calculationFormulas = previous.calculation_formulas?.filter(item =>
          !item.key.startsWith("bonuses.") || !Object.hasOwn(changeData.values, `bonus_${item.key.slice("bonuses.".length)}`));
        return individualidadesEditableSheetSchema.parse({ ...previous, values: { ...previous.values, ...changeData.values }, calculation_formulas: calculationFormulas });
      }
      if ("skill" in changeData) return { ...previous, skills: [...previous.skills.filter(s => s.id !== changeData.skill.id), changeData.skill] };
      const collection = changeData.collection;
      const records = previous[collection];
      return individualidadesEditableSheetSchema.parse({ ...previous, [collection]: "removeId" in changeData ? records.filter(r => r.id !== changeData.removeId) : [...records.filter(r => r.id !== changeData.record.id), changeData.record] });
    });
    return transmit();
  }
  async function reload() {
    pending.current = null; dirty.current = false; setError(null);
    const result = await query.refetch();
    onStatus(result.isSuccess ? "saved" : "error");
  }
  return { ...query, ...(previewData ? { data: previewData } : {}), save, markDirty, markClean, busy: busy || Boolean(error && pending.current), error, retry: transmit, reload };
}
