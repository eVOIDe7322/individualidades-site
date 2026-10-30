import { useQuery } from "@tanstack/react-query";
import { sheetHistorySchema } from "@individualidades/contracts/core";
import { getSupabaseClient } from "../authentication";
import styles from "./SheetEditor.module.css";

export function HistoryPanel({ sheetId, userId, userLabel, onClose }: { sheetId: string; userId: string; userLabel: string; onClose: () => void }) {
  const query = useQuery({ queryKey: ["sheet-history", userId, sheetId], queryFn: async () => {
    const result = await getSupabaseClient()!.rpc("read_sheet_history", { sheet_id: sheetId });
    if (result.error) throw new Error("Histórico indisponível");
    return sheetHistorySchema.parse(result.data);
  }, retry: false });
  return <aside className={styles["panel"]} aria-label="Histórico de alterações"><div><h2>Histórico</h2><button onClick={onClose} aria-label="Fechar histórico">×</button></div>
    {query.isPending && <p role="status">Carregando histórico…</p>}{query.isError && <p role="alert">Não foi possível consultar o histórico. <button onClick={() => void query.refetch()}>Tentar novamente</button></p>}
    {query.data?.length === 0 && <p>A ficha ainda não tem alterações.</p>}
    {query.data?.map(r => <section key={r.revision} className={styles["revision"]}><strong>Revisão {r.revision}</strong><p>{r.author_id === userId ? userLabel : "Outro editor"}</p><time dateTime={r.occurred_at}>{new Intl.DateTimeFormat("pt-BR", { dateStyle: "short", timeStyle: "short" }).format(new Date(r.occurred_at))}</time><p>Alteração registrada na ficha.</p></section>)}
  </aside>;
}
