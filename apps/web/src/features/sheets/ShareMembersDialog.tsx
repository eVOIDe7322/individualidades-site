import { useEffect, useRef, useState, type FormEvent, type KeyboardEvent } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import type { SheetMember } from "@individualidades/contracts/core";
import { listSheetMembers, manageSheetMember } from "./api";
import styles from "./ShareMembersDialog.module.css";

type MemberAction =
  | { operation: "UPSERT"; email: string; role: "EDITOR" | "VIEWER" }
  | { operation: "REMOVE"; userId: string };

export function ShareMembersDialog({ sheetId, onClose }: { sheetId: string; onClose: () => void }) {
  const [email, setEmail] = useState("");
  const [role, setRole] = useState<"EDITOR" | "VIEWER">("EDITOR");
  const [confirmRemove, setConfirmRemove] = useState<string | null>(null);
  const [error, setError] = useState("");
  const dialogRef = useRef<HTMLElement>(null);
  const client = useQueryClient();
  const members = useQuery({ queryKey: ["sheet-members", sheetId], queryFn: () => listSheetMembers(sheetId), retry: false });
  useEffect(() => {
    const previous = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    dialogRef.current?.querySelector<HTMLElement>("button, input, select")?.focus();
    const onEscape = (event: globalThis.KeyboardEvent) => {
      if (event.key === "Escape") { event.preventDefault(); onClose(); }
    };
    document.addEventListener("keydown", onEscape);
    return () => { document.removeEventListener("keydown", onEscape); previous?.focus(); };
  }, [onClose]);
  const mutation = useMutation({
    mutationFn: (command: MemberAction) => manageSheetMember(command.operation === "UPSERT"
      ? { ...command, sheetId }
      : { ...command, sheetId }),
    onSuccess: async () => {
      setEmail(""); setConfirmRemove(null); setError("");
      await client.invalidateQueries({ queryKey: ["sheet-members", sheetId] });
    },
    onError: (cause: Error) => setError(cause.message),
  });

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    mutation.mutate({ operation: "UPSERT", email: email.trim(), role });
  }

  function updateRole(member: SheetMember, nextRole: "EDITOR" | "VIEWER") {
    if (nextRole === member.role) return;
    setError("");
    mutation.mutate({ operation: "UPSERT", email: member.email, role: nextRole });
  }

  function remove(userId: string) {
    setError("");
    mutation.mutate({ operation: "REMOVE", userId });
  }

  function keepFocusInside(event: KeyboardEvent<HTMLElement>) {
    if (event.key !== "Tab" || !dialogRef.current) return;
    const controls = [...dialogRef.current.querySelectorAll<HTMLElement>('button:not(:disabled), input:not(:disabled), select:not(:disabled)')];
    const first = controls.at(0); const last = controls.at(-1);
    if (!first || !last) return;
    if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last.focus(); }
    else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first.focus(); }
  }

  return <div className={styles["overlay"]}>
    <section ref={dialogRef} className={styles["dialog"]} role="dialog" aria-modal="true" aria-labelledby="share-title" aria-describedby="share-description" onKeyDown={keepFocusInside}>
      <header className={styles["header"]}><div><h2 id="share-title">Compartilhar ficha</h2><p id="share-description">Adicione uma conta que já tenha acesso à plataforma.</p></div><button type="button" onClick={onClose} aria-label="Fechar">×</button></header>
      <form className={styles["addForm"]} onSubmit={submit}>
        <label htmlFor="member-email">Email</label>
        <div className={styles["addControls"]}><input id="member-email" type="email" autoComplete="off" required maxLength={320} value={email} onChange={event => setEmail(event.target.value)} placeholder="nome@exemplo.com"/><select aria-label="Papel" value={role} onChange={event => setRole(event.target.value as "EDITOR" | "VIEWER")}><option value="EDITOR">Editor</option><option value="VIEWER">Leitor</option></select><button type="submit" disabled={mutation.isPending}>{mutation.isPending ? "Salvando…" : "Adicionar"}</button></div>
        <p className={styles["hint"]}>Convide pela Administração e aguarde a pessoa aceitar e entrar na plataforma. Depois, volte aqui e adicione o mesmo email; o convite da plataforma não compartilha a ficha automaticamente.</p>
      </form>
      {error && <p className={styles["error"]} role="alert">{error}</p>}
      <div className={styles["listHeading"]}><h3>Pessoas com acesso</h3><span>{members.data?.length ?? ""}</span></div>
      {members.isPending ? <p className={styles["state"]} role="status">Carregando acessos…</p>
        : members.isError ? <p className={styles["error"]} role="alert">Não foi possível carregar as pessoas com acesso.</p>
          : <ul className={styles["members"]}>{(members.data ?? []).map(member => <li key={member.userId}>
            <div className={styles["memberIdentity"]}><span className={styles["avatar"]} aria-hidden="true">{member.email.slice(0, 1).toUpperCase()}</span><span><strong>{member.email}</strong></span></div>
            {member.role === "OWNER" ? <span className={styles["ownerRole"]}>Proprietário</span> : <div className={styles["memberActions"]}>
              <select aria-label={`Papel de ${member.email}`} value={member.role} disabled={mutation.isPending} onChange={event => updateRole(member, event.target.value as "EDITOR" | "VIEWER")}><option value="EDITOR">Editor</option><option value="VIEWER">Leitor</option></select>
              {confirmRemove === member.userId ? <span className={styles["confirm"]}><button type="button" disabled={mutation.isPending} onClick={() => remove(member.userId)}>Remover</button><button type="button" onClick={() => setConfirmRemove(null)}>Cancelar</button></span> : <button type="button" className={styles["remove"]} aria-label={`Remover acesso de ${member.email}`} onClick={() => setConfirmRemove(member.userId)}>Remover</button>}
            </div>}
          </li>)}</ul>}
      <footer className={styles["footer"]}><button type="button" onClick={onClose}>Concluído</button></footer>
    </section>
  </div>;
}
