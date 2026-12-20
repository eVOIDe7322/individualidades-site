import { useState, type FormEvent } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Link, useNavigate, useSearchParams } from "react-router";
import { createSheetCommandSchema, type CreateSheetCommand } from "@individualidades/contracts/core";
import { createSheet, readPendingCreation, savePendingCreation, clearPendingCreation } from "../sheets";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import styles from "../../shared/ui/Workspace.module.css";
import { listAvailableTemplates } from "./api";

export function NewSheetPage({ versionLabels, ...identity }: WorkspaceIdentity & { versionLabels?: Readonly<Record<string, string>> }) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [params] = useSearchParams();
  const [pending, setPending] = useState<CreateSheetCommand | null>(() => readPendingCreation(identity.userId, sessionStorage));
  const [name, setName] = useState(pending?.name ?? "");
  const [selectedId, setSelectedId] = useState(pending?.templateVersionId ?? params.get("templateVersion") ?? "");
  const [systemId, setSystemId] = useState("");
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const query = useQuery({ queryKey: ["templates", identity.userId], queryFn: listAvailableTemplates, retry: false });
  const rows = query.data ?? [];
  const defaults = rows.filter(t => !systemId || t.systemId === systemId);
  const selected = selectedId
    ? rows.find(t => t.templateVersionId === selectedId)
    : defaults.find(t => t.systemId === defaults[0]?.systemId && t.isCurrent) ?? defaults[0];
  const activeSystem = systemId || selected?.systemId || rows[0]?.systemId || "";
  const systems = [...new Map(rows.map(t => [t.systemId, t.systemName])).entries()];
  const versions = rows.filter(t => t.systemId === activeSystem);
  const mutation = useMutation({ mutationFn: createSheet, retry: false });

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (mutation.isPending) return;
    setError("");
    const parsed = createSheetCommandSchema.safeParse(pending ?? { commandId: crypto.randomUUID(), templateVersionId: selected?.templateVersionId, name });
    if (!parsed.success) { setError("Escolha um template e informe um nome de até 160 caracteres."); return; }
    try { savePendingCreation(identity.userId, parsed.data, sessionStorage); }
    catch { setError("Não foi possível guardar seu pedido neste navegador. Verifique as permissões de armazenamento e tente novamente."); return; }
    setPending(parsed.data);
    try {
      const result = await mutation.mutateAsync(parsed.data);
      clearPendingCreation(identity.userId, sessionStorage);
      await queryClient.invalidateQueries({ queryKey: ["sheets", identity.userId] });
      navigate(`/sheets/${result.sheetId}`);
    } catch { setError("Não foi possível confirmar a criação. Verifique o mesmo pedido para evitar uma ficha duplicada."); }
  }

  function startAnother() {
    clearPendingCreation(identity.userId, sessionStorage); setPending(null); setName(""); setError(""); mutation.reset();
  }

  return <DriveShell {...identity} search={search} onSearch={setSearch} onSearchSubmit={() => navigate(`/templates?q=${encodeURIComponent(search)}`)}>
    <h1>Criar ficha</h1><p className={styles["subtitle"]}>Escolha um sistema e um template para começar.</p>
    {query.isPending && <div role="status" aria-label="Carregando templates" className={styles["loading"]} />}
    {query.isError && <div role="alert" className={styles["error"]}>Não foi possível carregar os templates. <button className={styles["secondary"]} onClick={() => void query.refetch()}>Tentar novamente</button></div>}
    {query.isSuccess && rows.length === 0 && !pending && <section className={styles["empty"]}><h2>Nenhum template disponível.</h2><p>Solicite acesso ao autor do template.</p><Link to="/templates" className={styles["secondary"]}>Voltar aos templates</Link></section>}
    {(rows.length > 0 || pending) && <form onSubmit={event => void submit(event)}>
      {pending && <div role="status" className={styles["hint"]}>Há um pedido de criação aguardando confirmação. Verifique o mesmo pedido antes de começar outra ficha.</div>}
      <fieldset className={styles["section"]} disabled={Boolean(pending) || mutation.isPending}><legend>1 Sistema</legend><select className={styles["select"]} aria-label="Sistema" value={activeSystem} onChange={e => { setSystemId(e.target.value); setSelectedId(""); }}>{systems.map(([id, label]) => <option value={id} key={id}>{label}</option>)}</select></fieldset>
      <fieldset className={styles["section"]} disabled={Boolean(pending) || mutation.isPending}><legend>2 Template</legend><div className={styles["template"]}><span aria-hidden="true" className={styles["templateIcon"]}>▤</span><div><h2>{selected?.templateName ?? (pending ? "Pedido anterior" : "Escolha um template")}</h2><p>{selected?.systemName ?? (pending ? "Confirme o pedido para consultar a ficha." : "A versão solicitada está indisponível.")}</p><label htmlFor="template-version">Template e versão</label><select id="template-version" className={styles["select"]} value={selected?.templateVersionId ?? ""} onChange={e => setSelectedId(e.target.value)}><option value="" disabled>Escolha um template</option>{versions.map(t => <option key={t.templateVersionId} value={t.templateVersionId}>{t.templateName} · v{t.versionLabel}{versionLabels?.[t.templateVersionId] ? ` · ${versionLabels[t.templateVersionId]}` : ""}</option>)}</select></div></div></fieldset>
      <section className={styles["section"]}><label htmlFor="sheet-name">3 Nome da ficha</label><input className={styles["input"]} id="sheet-name" value={name} onChange={e => setName(e.target.value)} maxLength={160} disabled={Boolean(pending) || mutation.isPending} autoComplete="off" required /></section>
      {error && <div role="alert" className={styles["error"]}>{error}</div>}
      <div className={styles["actions"]}><button className={styles["primary"]} disabled={mutation.isPending || (!selected && !pending)}>{mutation.isPending ? "Criando…" : pending ? "Verificar criação" : "Criar ficha"}</button><Link className={styles["secondary"]} to="/templates" aria-disabled={mutation.isPending} onClick={e => { if (mutation.isPending) e.preventDefault(); }}>Voltar aos templates</Link>
        {pending && !mutation.isPending && <button type="button" className={styles["quietButton"]} onClick={startAnother}>Começar outra ficha</button>}</div>
      {pending && !mutation.isPending && <p className={styles["hint"]}>Seu pedido anterior pode já ter sido concluído. Confira Minhas fichas antes de começar outro.</p>}
    </form>}
  </DriveShell>;
}

