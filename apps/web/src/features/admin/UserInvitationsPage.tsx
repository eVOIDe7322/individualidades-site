import { useEffect, useRef, useState, type FormEvent } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Link } from "react-router";
import { getSupabaseClient } from "../authentication";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import core from "../../shared/ui/Workspace.module.css";
import { listPlatformAccess } from "./api";
import styles from "./UserInvitationsPage.module.css";

function accessLabel(status: "ACTIVE" | "DISABLED" | "PENDING" | "REVOKED") {
  switch (status) {
    case "ACTIVE": return "Ativo";
    case "DISABLED": return "Conta desativada";
    case "PENDING": return "Aguardando primeiro acesso";
    case "REVOKED": return "Revogado";
  }
}

function invitationLabel(status: "NONE" | "SENT" | "CONFIRMED" | "UNCONFIRMED") {
  switch (status) {
    case "NONE": return "Sem conta";
    case "SENT": return "Convite enviado";
    case "CONFIRMED": return "Conta confirmada";
    case "UNCONFIRMED": return "Conta não confirmada";
  }
}

export function UserInvitationsPage(identity: WorkspaceIdentity) {
  const queryClient = useQueryClient();
  const accessQueryKey = ["admin", identity.userId, "platform-access"];
  const access = useQuery({ queryKey: accessQueryKey, queryFn: listPlatformAccess, enabled: identity.isSystemAdmin === true, retry: false });
  const [email, setEmail] = useState("");
  const [reason, setReason] = useState("");
  const [sending, setSending] = useState(false);
  const [error, setError] = useState(false);
  const [revokeTarget, setRevokeTarget] = useState<string | null>(null);
  const [revokeReason, setRevokeReason] = useState("");
  const [revoking, setRevoking] = useState(false);
  const [revokeError, setRevokeError] = useState(false);
  const [revokedEmail, setRevokedEmail] = useState<string | null>(null);
  const revokeDialog = useRef<HTMLDialogElement>(null);
  const [sent, setSent] = useState<"accepted" | "already_registered" | "invitation_pending" | "account_disabled" | "account_setup_required" | null>(null);

  useEffect(() => {
    const dialog = revokeDialog.current;
    if (revokeTarget && dialog && !dialog.open) dialog.showModal();
    else if (!revokeTarget && dialog?.open) dialog.close();
  }, [revokeTarget]);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (sending) return;
    setSending(true);
    setError(false);
    setSent(null);
    try {
      const client = getSupabaseClient();
      if (!client) throw new Error("Unavailable");
      const { data, error: invokeError } = await client.functions.invoke("admin-invite", {
        body: { email: email.trim(), reason: reason.trim() },
      });
      let outcome: unknown = data?.status;
      if (invokeError) {
        const context = (invokeError as Error & { context?: unknown }).context;
        if (context instanceof Response) {
          const body: unknown = await context.clone().json().catch(() => null);
          if (body && typeof body === "object" && "status" in body) outcome = body.status;
        }
      }
      if (outcome !== "accepted" && outcome !== "already_registered" && outcome !== "invitation_pending" && outcome !== "account_disabled" && outcome !== "account_setup_required") throw new Error("Unavailable");
      setEmail("");
      setReason("");
      setSent(outcome);
      void queryClient.invalidateQueries({ queryKey: accessQueryKey });
    } catch {
      setError(true);
    } finally {
      setSending(false);
    }
  }

  async function revokeAccess(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!revokeTarget || revoking) return;
    setRevoking(true);
    setRevokeError(false);
    try {
      const client = getSupabaseClient();
      if (!client) throw new Error("Unavailable");
      const { error: rpcError } = await client.rpc("admin_set_email_authorization", {
        email: revokeTarget,
        allowed: false,
        reason: revokeReason.trim(),
      });
      if (rpcError) throw rpcError;
      setRevokedEmail(revokeTarget);
      setRevokeTarget(null);
      setRevokeReason("");
      void queryClient.invalidateQueries({ queryKey: accessQueryKey });
    } catch {
      setRevokeError(true);
    } finally {
      setRevoking(false);
    }
  }

  function openRevokeDialog(email: string) {
    setRevokeError(false);
    setRevokedEmail(null);
    setRevokeReason("");
    setRevokeTarget(email);
  }

  return <DriveShell {...identity} search="" onSearch={() => undefined}>
    <div className={styles["heading"]}>
      <div><p className={styles["eyebrow"]}>ADMINISTRAÇÃO</p><h1>Usuários e acesso</h1><p className={core["subtitle"]}>Consulte quem está autorizado a acessar a plataforma e envie novos convites.</p></div>
      <Link className={core["secondary"]} to="/sheets">Voltar às fichas</Link>
    </div>
    {identity.adminLoading ? <p role="status">Verificando permissões…</p>
      : !identity.isSystemAdmin ? <section className={core["error"]} role="alert"><h2>Acesso não autorizado</h2><p>Esta área é exclusiva de administradores do sistema.</p></section>
        : <>
          <section className={styles["accessPanel"]} aria-labelledby="platform-access-heading">
            <div className={styles["sectionHeading"]}>
              <div><h2 id="platform-access-heading">Pessoas autorizadas</h2><p>Este acesso é à plataforma; não concede acesso automático a fichas.</p></div>
              <button className={core["secondary"]} type="button" onClick={() => void access.refetch()} disabled={access.isFetching}>{access.isFetching ? "Atualizando…" : "Atualizar lista"}</button>
            </div>
            {access.isLoading ? <p role="status">Carregando acessos…</p>
              : access.isError ? <div className={styles["error"]} role="alert"><p>Não foi possível carregar a lista de acessos.</p><button className={core["secondary"]} type="button" onClick={() => void access.refetch()}>Tentar novamente</button></div>
                : access.data?.length ? <div className={styles["tableWrap"]}><table className={styles["accessTable"]}>
                  <thead><tr><th scope="col">Email</th><th scope="col">Acesso</th><th scope="col">Convite/conta</th><th scope="col">Autorizado em</th><th scope="col">Ações</th></tr></thead>
                  <tbody>{access.data.map(entry => <tr key={entry.email}>
                    <td>{entry.email}</td>
                    <td><span className={`${styles["status"]} ${styles[`status_${entry.accessStatus}`]}`}>{accessLabel(entry.accessStatus)}</span></td>
                    <td>{invitationLabel(entry.invitationStatus)}</td>
                    <td><time dateTime={entry.authorizedAt}>{new Intl.DateTimeFormat("pt-BR", { dateStyle: "medium" }).format(new Date(entry.authorizedAt))}</time></td>
                    <td>{entry.email.toLocaleLowerCase() === identity.userLabel.toLocaleLowerCase()
                      ? <span className={styles["selfAccess"]}>Sua conta</span>
                      : entry.accessStatus !== "REVOKED" && <button className={styles["revokeButton"]} type="button" onClick={() => openRevokeDialog(entry.email)}>Remover acesso</button>}</td>
                  </tr>)}</tbody>
                </table></div> : <p className={styles["empty"]}>Nenhuma pessoa foi autorizada ainda.</p>}
            {revokedEmail && <p className={styles["success"]} role="status">Acesso removido de {revokedEmail}. A conta e os dados existentes não foram excluídos.</p>}
          </section>
          <div className={styles["layout"]}>
            <form className={styles["form"]} onSubmit={event => void submit(event)}>
              <h2>Novo convite</h2>
              <label htmlFor="invite-email">Email da pessoa</label>
              <input id="invite-email" type="email" autoComplete="off" required maxLength={320} value={email} onChange={event => setEmail(event.target.value)} placeholder="nome@exemplo.com" disabled={sending} />
              <label htmlFor="invite-reason">Motivo do convite</label>
              <textarea id="invite-reason" required maxLength={500} rows={3} value={reason} onChange={event => setReason(event.target.value)} placeholder="Ex.: participante da campanha de sábado" disabled={sending} />
              <p className={styles["hint"]}>O convite é enviado pela plataforma. Não há cadastro público; apenas o email informado recebe autorização para entrar.</p>
              {error && <p className={styles["error"]} role="alert">Não foi possível concluir o convite. Confira o email e tente novamente mais tarde.</p>}
              {sent && <p className={sent === "account_disabled" || sent === "account_setup_required" ? styles["error"] : styles["success"]} role={sent === "account_disabled" || sent === "account_setup_required" ? "alert" : "status"}>
                {sent === "accepted" && (import.meta.env.DEV
                  ? <>Acesso autorizado. O convite foi capturado no Mailpit local e não foi enviado ao email real. <a href="http://127.0.0.1:55344" target="_blank" rel="noreferrer">Abrir caixa de teste</a>. Depois que a pessoa aceitar e entrar, adicione o email em Compartilhar na ficha.</>
                  : "Acesso autorizado e convite enviado. A pessoa precisa aceitar o convite e entrar na plataforma; depois, adicione o email em Compartilhar na ficha. O convite não compartilha a ficha automaticamente.")}
                {sent === "already_registered" && "Email autorizado. Essa pessoa já tem uma conta ativa e não precisa de outro convite; agora adicione o email em Compartilhar na ficha."}
                {sent === "invitation_pending" && (import.meta.env.DEV
                  ? <>Já existe um convite pendente. Confira a mensagem no <a href="http://127.0.0.1:55344" target="_blank" rel="noreferrer">Mailpit local</a>; ela não chega à caixa real. A pessoa precisa concluir o convite e entrar na plataforma; depois, adicione-a em Compartilhar na ficha.</>
                  : "Já existe um convite pendente para esse email. A pessoa precisa concluir o convite e entrar na plataforma; depois, adicione-a em Compartilhar na ficha.")}
                {sent === "account_disabled" && "A conta existente está desativada. Um System Admin precisa reativar o acesso à plataforma antes que ela possa entrar ou receber acesso a uma ficha."}
                {sent === "account_setup_required" && "A identidade já existe, mas ainda não está pronta para acessar a plataforma. Confira o estado dessa conta no diretório administrativo."}
              </p>}
              <button className={core["primary"]} type="submit" disabled={sending}>{sending ? "Enviando convite…" : "Enviar convite"}</button>
            </form>
            <aside className={styles["info"]}>
              <h2>Como funciona</h2>
              <ol><li>O email é autorizado individualmente.</li><li>A pessoa recebe um convite para confirmar a conta.</li><li>Depois, o Owner compartilha com ela as fichas desejadas.</li></ol>
              <p>A autorização do convite não concede acesso automático a fichas, templates ou bibliotecas privadas.</p>
            </aside>
          </div>
        </>}
    <dialog ref={revokeDialog} className={styles["revokeDialog"]} aria-labelledby="revoke-access-title" onCancel={event => { event.preventDefault(); if (!revoking) setRevokeTarget(null); }}>
      <form onSubmit={event => void revokeAccess(event)}>
        <h2 id="revoke-access-title">Remover acesso à plataforma?</h2>
        <p><strong>{revokeTarget}</strong> deixará de entrar na plataforma. A conta e as fichas não serão excluídas.</p>
        <label htmlFor="revoke-reason">Motivo</label>
        <textarea id="revoke-reason" required minLength={3} maxLength={500} rows={3} value={revokeReason} onChange={event => setRevokeReason(event.target.value)} placeholder="Ex.: não participa mais da plataforma" disabled={revoking} />
        <small>O motivo fica registrado na auditoria administrativa. Não inclua senhas ou outros dados secretos.</small>
        {revokeError && <p className={styles["error"]} role="alert">Não foi possível remover o acesso. Verifique sua permissão e tente novamente.</p>}
        <div className={styles["dialogActions"]}>
          <button className={core["secondary"]} type="button" disabled={revoking} onClick={() => setRevokeTarget(null)}>Cancelar</button>
          <button className={styles["dangerButton"]} type="submit" disabled={revoking || revokeReason.trim().length < 3}>{revoking ? "Removendo…" : "Remover acesso"}</button>
        </div>
      </form>
    </dialog>
  </DriveShell>;
}
