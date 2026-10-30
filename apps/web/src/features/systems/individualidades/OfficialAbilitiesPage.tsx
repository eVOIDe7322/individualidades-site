import { useRef, useState, useEffect, type FormEvent } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { individualidadesOfficialAbilitySchema, individualidadesOfficialAbilityPublishSchema, type IndividualidadesOfficialAbility } from "@individualidades/contracts/systems/individualidades";
import { getSupabaseClient } from "../../authentication";
import { DriveShell, type WorkspaceIdentity } from "../../../shared/ui/DriveShell";
import core from "../../../shared/ui/Workspace.module.css";
import styles from "./sheet/CatalogDialog.module.css";
import { combatLabels, officialAbilityFields } from "./sheet/index.ts";

export function OfficialAbilitiesPage(identity: WorkspaceIdentity) {
  const cache = useQueryClient();
  const [search, setSearch] = useState("");
  const [kind, setKind] = useState("");
  const [editing, setEditing] = useState<IndividualidadesOfficialAbility | null>(null);
  const [notice, setNotice] = useState("");
  const query = useQuery({ queryKey: ["official-abilities", identity.userId], enabled: identity.isSystemAdmin === true, queryFn: async () => {
    const result = await getSupabaseClient()!.rpc("list_individualidades_official_abilities");
    if (result.error || !Array.isArray(result.data)) throw new Error("Catálogo indisponível.");
    return result.data.map(value => individualidadesOfficialAbilitySchema.parse(value));
  }, retry: false });
  const rows = query.data?.filter(item => (!kind || item.content_type === kind) && `${item.definition.name} ${item.definition.description}`.toLocaleLowerCase("pt-BR").includes(search.toLocaleLowerCase("pt-BR"))) ?? [];
  async function reloadCurrent(id: string) {
    const result = await query.refetch(); const current = result.data?.find(item => item.id === id);
    if (current) setEditing(current);
  }
  return <DriveShell {...identity} search={search} onSearch={setSearch} searchLabel="Pesquisar habilidades oficiais">
    <h1>Habilidades oficiais</h1><p className={core["subtitle"]}>Individualidades · Alterações publicadas atualizam as fichas vinculadas ao catálogo.</p>
    {identity.adminLoading ? <p role="status">Verificando perfil…</p> : !identity.isSystemAdmin ? <section role="alert"><h2>Acesso não autorizado</h2><p>Esta área é exclusiva de administradores do sistema.</p></section> : <>
      {notice && <p role="status">{notice}</p>}
      <div className={core["tools"]}><label>Tipo de habilidade <select aria-label="Tipo de habilidade oficial" value={kind} onChange={e => setKind(e.target.value)}><option value="">Todas</option><option value="basic_ability">Básicas</option><option value="ability">Escolhíveis</option></select></label><span>{rows.length} habilidades</span></div>
      {query.isPending && <p role="status">Carregando catálogo…</p>}
      {query.isError && <p role="alert">Não foi possível carregar o catálogo. <button onClick={() => void query.refetch()}>Tentar novamente</button></p>}
      {query.isSuccess && <table className={core["table"]} aria-label="Habilidades oficiais"><thead><tr><th>Nome</th><th>Tipo</th><th>Especialização</th><th>Nível</th><th>Versão</th><th>Ação</th></tr></thead><tbody>{rows.map(item => <tr key={item.id}><td>{item.definition.name}</td><td>{item.content_type === "basic_ability" ? "Básica" : "Escolhível"}</td><td>{item.definition.specialization ? combatLabels[item.definition.specialization] : "—"}</td><td>{item.definition.minimum_level}</td><td>{item.version}</td><td><button className={core["secondary"]} aria-label={`Editar ${item.definition.name}`} onClick={() => { setNotice(""); setEditing(item); }}>Editar</button></td></tr>)}</tbody></table>}
      {editing && <OfficialAbilityDialog key={`${editing.id}:${editing.version}`} item={editing} onClose={() => setEditing(null)} onReload={() => void reloadCurrent(editing.id)} onPublished={() => {
        setEditing(null); setNotice("Alterações publicadas no catálogo oficial.");
        void cache.invalidateQueries({ queryKey: ["official-abilities"] });
        void cache.invalidateQueries({ queryKey: ["individualidades-editable"] });
        void cache.invalidateQueries({ queryKey: ["individualidades-catalog"] });
      }} />}
    </>}
  </DriveShell>;
}

function OfficialAbilityDialog({ item, onClose, onReload, onPublished }: { item: IndividualidadesOfficialAbility; onClose: () => void; onReload: () => void; onPublished: () => void }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const returnFocus = useRef(document.activeElement as HTMLElement | null);
  const [draft, setDraft] = useState(item.definition);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<"validation" | "conflict" | "save" | null>(null);
  const pending = useRef<ReturnType<typeof individualidadesOfficialAbilityPublishSchema.parse> | null>(null);
  useEffect(() => { const element = dialog.current; element?.showModal(); return () => { element?.close(); queueMicrotask(() => returnFocus.current?.focus()); }; }, []);
  async function submit(event: FormEvent) {
    event.preventDefault();
    const parsed = individualidadesOfficialAbilityPublishSchema.safeParse({ content_id: item.id, expected_version: item.version, command_id: pending.current?.command_id ?? crypto.randomUUID(), definition: { ...draft, name: draft.name.trim() } });
    if (!parsed.success) { setError("validation"); return; }
    pending.current ??= parsed.data;
    setSaving(true); setError(null);
    try {
      const result = await getSupabaseClient()!.rpc("publish_individualidades_official_ability", pending.current);
      if (result.error) { setError(result.error.code === "40001" ? "conflict" : "save"); return; }
      individualidadesOfficialAbilitySchema.parse(result.data); onPublished();
    } catch { setError("save"); }
    finally { setSaving(false); }
  }
  return <dialog ref={dialog} data-mode="create" className={styles["dialog"]} aria-labelledby="official-ability-title" onCancel={event => { event.preventDefault(); if (!saving) onClose(); }}><form onSubmit={event => void submit(event)}>
    <header className={styles["header"]}><span>CONTEÚDO OFICIAL / INDIVIDUALIDADES · VERSÃO {item.version}</span><h2 id="official-ability-title">EDITAR HABILIDADE</h2><button type="button" aria-label="Fechar edição oficial" disabled={saving} onClick={onClose}>×</button></header>
    <p className={styles["intro"]}>{item.content_type === "basic_ability" ? "Básica" : "Escolhível"} · {item.definition.specialization ? combatLabels[item.definition.specialization] : "Individualidades"} · Nível {item.definition.minimum_level}. Salvar publica uma nova versão para todas as fichas vinculadas.</p>
    <fieldset className={styles["form"]} disabled={saving || Boolean(pending.current)}>
      <label className={styles["full"]}>Nome<input aria-label="Nome da habilidade oficial" required maxLength={160} value={draft.name} onChange={e => setDraft(previous => ({ ...previous, name: e.target.value }))} /></label>
      <label className={styles["full"]}>Descrição / efeito<textarea aria-label="Descrição da habilidade oficial" required maxLength={20000} value={draft.description} onChange={e => setDraft(previous => ({ ...previous, description: e.target.value }))} /></label>
      <label className={styles["full"]}>Requisitos<textarea maxLength={4000} value={draft.requirements} onChange={e => setDraft(previous => ({ ...previous, requirements: e.target.value }))} /></label>
      {officialAbilityFields.map(([key,label]) => <label key={key}>{label}<textarea maxLength={4000} value={draft.details[key] ?? ""} onChange={e => setDraft(previous => ({ ...previous, details: { ...previous.details, [key]: e.target.value } }))} /></label>)}
      <label className={styles["full"]}>Referência<input maxLength={1000} value={draft.reference} onChange={e => setDraft(previous => ({ ...previous, reference: e.target.value }))} /></label>
    </fieldset>
    {error && <p role="alert" className={styles["error"]}>{error === "conflict" ? "Outra publicação alterou esta habilidade. Seu rascunho foi mantido; carregue a versão atual antes de editar novamente." : error === "validation" ? "Confira os campos preenchidos." : "Não foi possível confirmar a publicação. Tente novamente."}</p>}
    <footer className={styles["footer"]}><button type="button" disabled={saving} onClick={onClose}>CANCELAR</button>{error === "conflict" ? <button type="button" onClick={onReload}>CARREGAR VERSÃO ATUAL</button> : <button className={styles["primary"]} disabled={saving}>{saving ? "PUBLICANDO…" : error === "save" ? "TENTAR NOVAMENTE" : "SALVAR NO CATÁLOGO"}</button>}</footer>
  </form></dialog>;
}
