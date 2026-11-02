import { useEffect, useMemo, useRef, useState, type FormEvent } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Link, useLocation } from "react-router";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import core from "../../shared/ui/Workspace.module.css";
import { createTemplateDraft, listManagedTemplates, listTemplateAuthorRecoveryCandidates, listTemplateGrants, listTemplateVersions, manageTemplateGrant, publishTemplateDraft, recoverTemplateAuthor, retireTemplateVersion, setCurrentTemplateVersion } from "./api";
import styles from "./TemplateManagementPage.module.css";
import { ModalDialog } from "../../shared/ui/ModalDialog";
import { discardTemplateDraft } from "./api";

export function TemplateManagementPage(identity: WorkspaceIdentity) {
  const client = useQueryClient(); const location = useLocation();
  const managed = useQuery({ queryKey: ["managed-templates", identity.userId], queryFn: listManagedTemplates, retry: false });
  const recoveryKey = ["template-author-recovery", identity.userId];
  const recoveryCandidates = useQuery({ queryKey: recoveryKey, queryFn: listTemplateAuthorRecoveryCandidates, enabled: identity.isSystemAdmin === true, retry: false });
  const [selectedId, setSelectedId] = useState("");
  const selected = managed.data?.find(item => item.templateId === selectedId) ?? managed.data?.[0];
  const templateId = selected?.templateId ?? "";
  const grantsKey = ["template-grants", identity.userId, templateId];
  const versionsKey = ["template-versions", identity.userId, templateId];
  const grants = useQuery({ queryKey: grantsKey, queryFn: () => listTemplateGrants(templateId), enabled: Boolean(templateId), retry: false });
  const versions = useQuery({ queryKey: versionsKey, queryFn: () => listTemplateVersions(templateId), enabled: Boolean(templateId), retry: false });
  const availableSources = useMemo(() => (versions.data ?? []).filter(version => version.status === "PUBLISHED"), [versions.data]);
  const [email, setEmail] = useState("");
  const [reason, setReason] = useState("");
  const [sourceId, setSourceId] = useState("");
  const [recoveryTarget, setRecoveryTarget] = useState("");
  const [recoveryEmail, setRecoveryEmail] = useState("");
  const [recoveryReason, setRecoveryReason] = useState("");
  const [notice, setNotice] = useState(typeof location.state?.templateNotice === "string" ? location.state.templateNotice : "");
  const [error, setError] = useState("");
  const [removeTarget, setRemoveTarget] = useState<{ userId: string; email: string } | null>(null);
  const [removeReason, setRemoveReason] = useState("");
  const [retireTarget, setRetireTarget] = useState<string | null>(null);
  const [working, setWorking] = useState(false);
  const [discard, setDiscard] = useState<{ id: string; head: string | null; commandId: string } | null>(null);
  const removalDialog = useRef<HTMLDialogElement>(null);
  const retireDialog = useRef<HTMLDialogElement>(null);
  const draftCommand = useRef<{ templateId: string; sourceId: string; commandId: string } | null>(null);

  useEffect(() => {
    if (!selectedId && managed.data?.length) setSelectedId(managed.data[0]!.templateId);
  }, [managed.data, selectedId]);
  useEffect(() => {
    if (sourceId && !availableSources.some(version => version.versionId === sourceId)) setSourceId("");
  }, [availableSources, sourceId]);
  useEffect(() => {
    const dialog = removalDialog.current;
    if (removeTarget && dialog && !dialog.open) dialog.showModal();
    else if (!removeTarget && dialog?.open) dialog.close();
  }, [removeTarget]);
  useEffect(() => {
    const dialog = retireDialog.current;
    if (retireTarget && dialog && !dialog.open) dialog.showModal();
    else if (!retireTarget && dialog?.open) dialog.close();
  }, [retireTarget]);

  async function refresh() {
    await Promise.all([
      client.invalidateQueries({ queryKey: ["managed-templates", identity.userId] }),
      client.invalidateQueries({ queryKey: grantsKey }), client.invalidateQueries({ queryKey: versionsKey }),
      client.invalidateQueries({ queryKey: ["templates", identity.userId] }),
      client.invalidateQueries({ queryKey: recoveryKey }),
    ]);
  }
  async function perform<T>(action: () => Promise<T>, success: string | ((result: T) => string)) {
    setWorking(true); setError(""); setNotice("");
    try { const result = await action(); setNotice(typeof success === "function" ? success(result) : success); await refresh(); }
    catch { setError("Não foi possível concluir. Confira a permissão e tente novamente."); }
    finally { setWorking(false); }
  }
  async function addGrant(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (working) return;
    setWorking(true); setError(""); setNotice("");
    try {
      const result = await manageTemplateGrant(templateId, "ADD", { email: email.trim() }, reason.trim());
      if (!result.completed) { setError("Não foi possível conceder acesso. Confira se a conta está ativa e autorizada à plataforma."); return; }
      setEmail(""); setReason(""); setNotice(result.changed ? "Acesso concedido." : "Essa pessoa já tinha acesso."); await refresh();
    } catch { setError("Não foi possível conceder acesso. Confira a permissão e tente novamente."); }
    finally { setWorking(false); }
  }
  async function confirmRemoval(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!removeTarget) return;
    const target = removeTarget;
    setWorking(true);
    try {
      const result = await manageTemplateGrant(templateId, "REMOVE", { userId: target.userId }, removeReason.trim());
      setRemoveTarget(null); setRemoveReason("");
      setError(""); setNotice(result.changed ? "Acesso removido." : "Não foi possível localizar esse acesso.");
      await refresh();
    } catch { setError("Não foi possível remover o acesso. Confira a permissão e tente novamente."); }
    finally { setWorking(false); }
  }
  async function startDraft() {
    if (!sourceId) return;
    if (!draftCommand.current || draftCommand.current.templateId !== templateId || draftCommand.current.sourceId !== sourceId) {
      draftCommand.current = { templateId, sourceId, commandId: crypto.randomUUID() };
    }
    const command = draftCommand.current;
    await perform(async () => {
      const result = await createTemplateDraft(templateId, sourceId, command.commandId);
      draftCommand.current = null;
      return result;
    }, "Rascunho criado com uma cópia da versão escolhida. O conteúdo não é editável nesta entrega.");
  }
  async function submitRecovery(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!recoveryTarget || working) return;
    setWorking(true); setError(""); setNotice("");
    try {
      await recoverTemplateAuthor(recoveryTarget, recoveryEmail, recoveryReason);
      setRecoveryEmail(""); setRecoveryReason(""); setRecoveryTarget(""); setNotice("Autoria recuperada e registrada na auditoria.");
      await refresh();
    } catch { setError("Não foi possível recuperar a autoria. Confira a elegibilidade da nova pessoa e tente novamente."); }
    finally { setWorking(false); }
  }
  return <DriveShell {...identity} search="" onSearch={() => undefined}>
    <div className={styles["heading"]}><div><p className={styles["eyebrow"]}>TEMPLATES</p><h1>Templates que gerencio</h1><p className={core["subtitle"]}>Controle quem pode usar cada modelo e publique versões sem alterar fichas existentes.</p></div><Link className={core["secondary"]} to="/templates">Ver templates disponíveis</Link></div>
    {identity.isSystemAdmin && <p><Link className={core["primary"]} to="/admin/templates/new">Criar Template</Link></p>}
    {managed.isPending && <p role="status">Carregando templates…</p>}
    {managed.isError && <div className={core["error"]} role="alert">Não foi possível carregar seus templates. <button className={core["secondary"]} type="button" onClick={() => void managed.refetch()}>Tentar novamente</button></div>}
    {identity.isSystemAdmin && <section className={styles["adminRecovery"]} aria-labelledby="author-recovery-heading">
      <div><h2 id="author-recovery-heading">Recuperar autoria</h2><p>Use somente quando o autor atual perdeu acesso à plataforma. A operação exige motivo e fica auditada.</p></div>
      {recoveryCandidates.isLoading ? <p role="status">Verificando Templates elegíveis…</p> : recoveryCandidates.isError ? <p className={styles["error"]} role="alert">Não foi possível carregar a lista de recuperação.</p>
        : recoveryCandidates.data?.length ? <form onSubmit={event => void submitRecovery(event)}>
          <label htmlFor="recover-template">Template</label><select id="recover-template" required value={recoveryTarget} onChange={event => setRecoveryTarget(event.target.value)}><option value="">Selecione um Template</option>{recoveryCandidates.data.map(candidate => <option value={candidate.templateId} key={candidate.templateId}>{candidate.systemName} · {candidate.templateName}{candidate.authorEmail ? ` · ${candidate.authorEmail}` : ""}</option>)}</select>
          <label htmlFor="recover-author-email">Email da nova pessoa autora</label><input id="recover-author-email" type="email" autoComplete="off" required maxLength={320} value={recoveryEmail} onChange={event => setRecoveryEmail(event.target.value)} placeholder="pessoa@exemplo.com" />
          <label htmlFor="recover-author-reason">Motivo</label><textarea id="recover-author-reason" required minLength={3} maxLength={500} rows={2} value={recoveryReason} onChange={event => setRecoveryReason(event.target.value)} /><p className={styles["hint"]}>Não inclua emails ou credenciais no motivo.</p>
          <button className={core["secondary"]} type="submit" disabled={working || !recoveryTarget || recoveryReason.trim().length < 3}>{working ? "Recuperando…" : "Recuperar autoria"}</button>
        </form> : <p>Nenhum Template precisa de recuperação de autoria.</p>}
    </section>}
    {managed.isSuccess && managed.data.length === 0 && <section className={core["empty"]}><h2>Nenhum template sob sua autoria</h2><p>A gestão aparece para quem é autor designado de um Template.</p></section>}
    {managed.isSuccess && selected && <>
      {managed.data.length > 1 && <label className={styles["templatePicker"]}>Template<select value={templateId} onChange={event => setSelectedId(event.target.value)}>{managed.data.map(item => <option key={item.templateId} value={item.templateId}>{item.systemName} · {item.templateName}</option>)}</select></label>}
      <section className={styles["summary"]}><div><span>{selected.systemName}</span><h2>{selected.templateName}</h2></div><p>Versão atual: {selected.currentVersionLabel ? `v${selected.currentVersionLabel}` : "não definida"}</p></section>
      {error && <p className={styles["error"]} role="alert">{error}</p>}{notice && <p className={styles["success"]} role="status">{notice}</p>}
      <div className={styles["columns"]}>
        <section className={styles["panel"]} aria-labelledby="template-grants-heading">
          <div className={styles["sectionHeading"]}><div><h2 id="template-grants-heading">Pessoas com acesso</h2><p>O grant permite usar este Template. Ele não compartilha fichas existentes.</p></div><button type="button" className={core["quietButton"]} onClick={() => void grants.refetch()} disabled={grants.isFetching}>Atualizar</button></div>
          {grants.isLoading ? <p role="status">Carregando acessos…</p> : grants.isError ? <p className={styles["error"]} role="alert">Não foi possível carregar a lista de acessos.</p>
            : grants.data?.length ? <ul className={styles["grantList"]}>{grants.data.map(grant => <li key={grant.userId}><div><strong>{grant.email}</strong><span>{grant.eligible ? "Conta ativa" : "A conta não pode usar o Template no momento"}</span></div><button type="button" className={styles["remove"]} onClick={() => { setRemoveReason(""); setRemoveTarget({ userId: grant.userId, email: grant.email }); }}>Remover</button></li>)}</ul>
              : <p className={styles["empty"]}>Nenhuma pessoa recebeu acesso.</p>}
          <form className={styles["grantForm"]} onSubmit={event => void addGrant(event)}>
            <h3>Conceder acesso</h3><label htmlFor="template-grant-email">Email completo</label><input id="template-grant-email" type="email" autoComplete="off" required maxLength={320} value={email} onChange={event => setEmail(event.target.value)} disabled={working} placeholder="pessoa@exemplo.com" />
            <label htmlFor="template-grant-reason">Motivo</label><textarea id="template-grant-reason" required minLength={3} maxLength={500} rows={2} value={reason} onChange={event => setReason(event.target.value)} disabled={working} placeholder="Ex.: participante da campanha" />
            <p className={styles["hint"]}>A conta precisa existir, estar ativa e já ter acesso à plataforma. A busca não revela se um email não autorizado está cadastrado. Não inclua emails ou credenciais no motivo.</p>
            <button className={core["primary"]} type="submit" disabled={working || reason.trim().length < 3}>{working ? "Salvando…" : "Conceder acesso"}</button>
          </form>
        </section>
        <section className={styles["panel"]} aria-labelledby="template-versions-heading">
          <div className={styles["sectionHeading"]}><div><h2 id="template-versions-heading">Versões</h2><p>Cada versão publicada é imutável. Fichas existentes mantêm sua origem.</p></div><button type="button" className={core["quietButton"]} onClick={() => void versions.refetch()} disabled={versions.isFetching}>Atualizar</button></div>
          <div className={styles["draftForm"]}><label htmlFor="template-base-version">Criar rascunho a partir de</label><select id="template-base-version" value={sourceId} onChange={event => setSourceId(event.target.value)} disabled={availableSources.length === 0 || working}><option value="">Selecione uma versão publicada</option>{availableSources.map(version => <option value={version.versionId} key={version.versionId}>v{version.versionLabel}{version.isCurrent ? " · Atual" : ""}</option>)}</select><button type="button" className={core["secondary"]} disabled={!sourceId || working} onClick={() => void startDraft()}>Criar rascunho</button><p className={styles["hint"]}>O rascunho recebe uma cópia do conteúdo escolhido e ainda não possui número. Abra o rascunho para preparar e visualizar o conteúdo inicial.</p></div>
          {versions.isLoading ? <p role="status">Carregando versões…</p> : versions.isError ? <p className={styles["error"]} role="alert">Não foi possível carregar as versões.</p>
            : <ul className={styles["versionList"]}>{versions.data?.map(version => <li key={version.versionId}>
              <div><strong>{version.status === "DRAFT" ? "Rascunho" : `Versão ${version.versionLabel}`}{version.isCurrent ? " · Atual" : ""}</strong>
                <span>{version.status === "DRAFT" ? (version.sourceVersionId ? `Cópia de v${version.sourceVersionLabel ?? "—"}` : "Inicial vazio") : version.status === "RETIRED" ? "Retirada · não pode ser republicada" : "Publicada"}</span></div>
              <div className={styles["versionActions"]}>{version.status === "DRAFT" ? <><Link className={core["secondary"]} to={`/templates/${templateId}/versions/${version.versionId}/edit`}>Editar conteúdo</Link><button type="button" className={styles["remove"]} disabled={working} onClick={() => setDiscard({ id: version.versionId, head: version.headRevisionId ?? null, commandId: crypto.randomUUID() })}>Descartar</button></> : <Link className={core["secondary"]} to={`/templates/${templateId}/versions/${version.versionId}/edit?mode=preview&history=1`}>Ver conteúdo e histórico</Link>}{version.status === "DRAFT" && !version.headRevisionId && <button className={core["secondary"]} type="button" disabled={working} onClick={() => void perform(() => publishTemplateDraft(templateId, version.versionId, version.headRevisionId), result => `Versão ${result.versionLabel} publicada.`)}>Publicar</button>}
                {version.status === "PUBLISHED" && <>{!version.isCurrent && <button className={core["secondary"]} type="button" disabled={working} onClick={() => void perform(() => setCurrentTemplateVersion(templateId, version.versionId), `Versão ${version.versionLabel} marcada como atual.`)}>Marcar atual</button>}<button className={styles["remove"]} type="button" disabled={working} onClick={() => setRetireTarget(version.versionId)}>Retirar</button></>}</div>
            </li>)}</ul>}
        </section>
      </div>
    </>}
    {discard && <ModalDialog size="compact" className={styles["dialog"]} labelledBy="discard-template-title" dismissible={!working} onRequestClose={() => setDiscard(null)}><div style={{ padding: 28 }}><h2 id="discard-template-title">Descartar rascunho?</h2><p>O conteúdo e todas as revisões deste rascunho serão excluídos permanentemente.</p><p>Versões publicadas e fichas existentes permanecem preservadas.</p><div className={styles["dialogActions"]}><button type="button" disabled={working} onClick={() => setDiscard(null)}>Cancelar</button><button type="button" className={styles["danger"]} disabled={working} onClick={() => { const target = discard; void perform(async () => { await discardTemplateDraft(templateId, target.id, target.head, target.commandId); client.removeQueries({ queryKey: ["template-draft", identity.userId, templateId, target.id] }); client.removeQueries({ queryKey: ["template-editorial-history", identity.userId, target.id] }); setDiscard(null); }, "Rascunho descartado."); }}>{working ? "Descartando…" : "Descartar permanentemente"}</button></div></div></ModalDialog>}
    <dialog ref={removalDialog} className={styles["dialog"]} aria-labelledby="grant-remove-title" onCancel={event => { event.preventDefault(); if (!working) setRemoveTarget(null); }}>
      <form onSubmit={event => void confirmRemoval(event)}><h2 id="grant-remove-title">Remover acesso ao Template?</h2><p><strong>{removeTarget?.email}</strong> não poderá criar novas fichas com este modelo. Fichas existentes permanecem intactas.</p><label htmlFor="grant-remove-reason">Motivo</label><textarea id="grant-remove-reason" required minLength={3} maxLength={500} rows={3} value={removeReason} onChange={event => setRemoveReason(event.target.value)} disabled={working} /><p className={styles["hint"]}>Não inclua emails ou credenciais no motivo.</p><div className={styles["dialogActions"]}><button className={core["secondary"]} type="button" disabled={working} onClick={() => setRemoveTarget(null)}>Cancelar</button><button className={styles["danger"]} type="submit" disabled={working || removeReason.trim().length < 3}>{working ? "Removendo…" : "Remover acesso"}</button></div></form>
    </dialog>
    <dialog ref={retireDialog} className={styles["dialog"]} aria-labelledby="version-retire-title" onCancel={event => { event.preventDefault(); if (!working) setRetireTarget(null); }}>
      <form onSubmit={event => { event.preventDefault(); if (!retireTarget) return; const id = retireTarget; void perform(() => retireTemplateVersion(templateId, id), "Versão retirada. Sheets existentes continuam preservadas."); setRetireTarget(null); }}><h2 id="version-retire-title">Retirar versão publicada?</h2><p>Ela deixa de ser selecionável para novas fichas. A retirada não pode ser desfeita.</p><div className={styles["dialogActions"]}><button className={core["secondary"]} type="button" disabled={working} onClick={() => setRetireTarget(null)}>Cancelar</button><button className={styles["danger"]} type="submit" disabled={working}>Retirar versão</button></div></form>
    </dialog>
  </DriveShell>;
}
