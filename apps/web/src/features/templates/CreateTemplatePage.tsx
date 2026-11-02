import { useRef, useState, type FormEvent } from "react";
import { Link } from "react-router";
import { useQueryClient } from "@tanstack/react-query";
import { createTemplateResultSchema } from "@individualidades/contracts/core";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import { getSupabaseClient } from "../authentication";
import { useUnsavedChangesGuard } from "../../shared/ui/useUnsavedChangesGuard";
import core from "../../shared/ui/Workspace.module.css";
import styles from "./TemplateManagementPage.module.css";
import pageStyles from "./CreateTemplatePage.module.css";

export function CreateTemplatePage(identity: WorkspaceIdentity) {
  const cache = useQueryClient(); const [name, setName] = useState(""); const [author, setAuthor] = useState("");
  const [busy, setBusy] = useState(false); const [error, setError] = useState(""); const [created, setCreated] = useState(false);
  const pending = useRef<{ name: string; author: string; id: string } | null>(null);
  useUnsavedChangesGuard(!created && Boolean(name || author));
  async function submit(event: FormEvent) {
    event.preventDefault(); if (busy) return;
    const normalized = { name: name.trim(), author: author.trim() };
    if (!pending.current || pending.current.name !== normalized.name || pending.current.author !== normalized.author) pending.current = { ...normalized, id: crypto.randomUUID() };
    setBusy(true); setError("");
    try {
      const result = await getSupabaseClient()!.rpc("create_template", { template_name: normalized.name, author_email: normalized.author, command_id: pending.current.id });
      if (result.error) throw new Error(); createTemplateResultSchema.parse(result.data); setCreated(true);
      await cache.invalidateQueries({ queryKey: ["managed-templates", identity.userId] });
    } catch { setError("Não foi possível criar o Template. Confira o nome, a conta autora e sua permissão."); } finally { setBusy(false); }
  }
  return <DriveShell {...identity} search="" onSearch={() => undefined}>
    <h1 className={core["pageTitle"]}>Criar Template</h1>
    {identity.adminLoading ? <p role="status">Conferindo acesso…</p> : !identity.isSystemAdmin ? <p role="alert">Sua conta não pode criar Templates.</p> : created ? <section className={styles["panel"]}><h2>Template criado</h2><p>O primeiro rascunho está disponível para a conta autora indicada.</p><Link to="/templates/manage">Voltar à gestão de Templates</Link></section> :
      <form className={`${styles["panel"]} ${pageStyles["form"]}`} onSubmit={event => void submit(event)}>
        <h2>Novo Template</h2><p>Defina o sistema e quem preparará suas versões.</p>
        <fieldset disabled={busy}>
          <label>Nome do Template<input required maxLength={160} value={name} onChange={event => setName(event.target.value)} /></label>
          <label>Sistema<select value="individualidades" onChange={() => undefined}><option value="individualidades">Individualidades</option></select></label>
          <label>Email da conta autora<input type="email" required maxLength={320} autoComplete="off" value={author} onChange={event => setAuthor(event.target.value)} /></label>
          <p>A conta autora deve estar ativa e autorizada à plataforma. O Template começa com um rascunho vazio, sem publicação ou concessão de uso.</p>
        </fieldset>
        {error && <p role="alert" className={styles["error"]}>{error}</p>}
        <div className={styles["dialogActions"]}><Link to="/templates/manage" className={core["secondary"]}>Cancelar</Link><button className={core["primary"]} disabled={busy || !name.trim()}>{busy ? "Criando…" : "Criar Template"}</button></div>
      </form>}
  </DriveShell>;
}
