import { useCallback, useEffect, useState, type ReactNode } from "react";
import { useQuery } from "@tanstack/react-query";
import { Link, useParams, useSearchParams } from "react-router";
import type { SheetSummary } from "@individualidades/contracts/core";
import type { WorkspaceIdentity } from "../../shared/ui/DriveShell";
import { readSheet } from "./api";
import { HistoryPanel } from "./HistoryPanel";
import { ShareMembersDialog } from "./ShareMembersDialog";
import styles from "./SheetEditor.module.css";

export interface SheetRendererDefinition {
  pages: readonly { id: string; label: string }[];
  editable?: boolean;
  render: (sheet: SheetSummary, page: string, userId: string, onSaveStatus: (status: "saved" | "dirty" | "saving" | "error" | "conflict") => void) => ReactNode;
}

export function SheetEditor({ renderers, versionRenderers, ...identity }: WorkspaceIdentity & {
  renderers: Readonly<Record<string, SheetRendererDefinition>>;
  versionRenderers?: Readonly<Record<string, SheetRendererDefinition>>;
}) {
  const { sheetId = "" } = useParams();
  const [params] = useSearchParams();
  const [details, setDetails] = useState(false);
  const [history, setHistory] = useState(false);
  const [share, setShare] = useState(false);
  const closeShare = useCallback(() => setShare(false), []);
  const [saveStatus, setSaveStatus] = useState<"saved" | "dirty" | "saving" | "error" | "conflict">("saved");
  const query = useQuery({ queryKey: ["sheet", identity.userId, sheetId], queryFn: () => readSheet(sheetId), retry: false });
  useEffect(() => {
    if (query.data?.name) document.title = `${query.data.name} · Fichas`;
    else if (query.isError) document.title = "Ficha indisponível · Fichas";
  }, [query.data?.name, query.isError]);
  if (query.isPending) return <main className={styles["unavailable"]} role="status">Carregando ficha…</main>;
  if (query.isError) return <main className={styles["unavailable"]}><h1>Ficha indisponível</h1><p role="alert">Não foi possível abrir a ficha. Confira seu acesso e tente novamente.</p><button onClick={() => void query.refetch()}>Tentar novamente</button> <Link to="/sheets">Voltar às fichas</Link></main>;
  const sheet = query.data;
  const renderer = versionRenderers?.[sheet.templateVersionId] ?? renderers[sheet.systemId];
  const page = renderer?.pages.find(p => p.id === params.get("page")) ?? renderer?.pages[0];
  return <div className={styles["editor"]}>
    <a className={styles["skip"]} href="#sheet-content">Ir para a ficha</a>
    <header className={styles["topbar"]}><Link to="/sheets" aria-label="Voltar às minhas fichas" className={styles["back"]}>←</Link><span className={styles["systemIcon"]} aria-hidden="true">▤</span><div className={styles["identity"]}><h1>{sheet.name}</h1><p>{sheet.systemName} · {sheet.templateName} · v{sheet.versionLabel}</p></div><span className={styles["saved"]} role="status" aria-label="Estado do salvamento">{{saved:"✓ Salvo",dirty:"Alterações não salvas",saving:"Salvando…",error:"Erro ao salvar",conflict:"Conflito de revisão"}[saveStatus]}</span><span className={styles["mode"]}>{renderer?.editable && sheet.memberRole !== "VIEWER" ? "Edição" : "Somente leitura"}</span><button onClick={identity.onSignOut}>Sair</button></header>
    <div className={styles["toolbar"]}><details><summary>Arquivo</summary><Link to="/sheets">Voltar às minhas fichas</Link><Link to="/sheets/new">Nova ficha por template</Link>{identity.isSystemAdmin && <><Link to="/admin/users/invitations">Convidar usuários</Link><Link to="/admin/official-abilities">Habilidades oficiais</Link></>}</details><button aria-expanded={details} aria-controls="sheet-details" onClick={() => { setHistory(false); setDetails(v => !v); }}>Detalhes da ficha</button>{sheet.memberRole !== "VIEWER" && <button aria-expanded={history} onClick={() => { setDetails(false); setHistory(v => !v); }}>Histórico</button>}{sheet.memberRole === "OWNER" && <button aria-haspopup="dialog" aria-expanded={share} onClick={() => setShare(true)}>Compartilhar</button>}</div>
    <div className={styles["body"]}><main id="sheet-content" className={styles["canvas"]}>{renderer && page ? renderer.render(sheet, page.id, identity.userId, setSaveStatus) : <section className={styles["unavailable"]}><h2>Sistema indisponível</h2><p>Esta versão da aplicação ainda não oferece suporte para abrir esta ficha.</p><Link to="/sheets">Voltar às fichas</Link></section>}</main>
      <div className={styles["rail"]}><button aria-label="Detalhes da ficha" title="Detalhes da ficha" aria-expanded={details} onClick={() => setDetails(v => !v)}>ⓘ</button></div>
      {history && <HistoryPanel sheetId={sheetId} userId={identity.userId} userLabel={identity.userLabel} onClose={() => setHistory(false)} />}
      {details && <aside id="sheet-details" className={styles["panel"]}><div><h2>Detalhes</h2><button onClick={() => setDetails(false)} aria-label="Fechar detalhes">×</button></div><dl><dt>Sistema</dt><dd>{sheet.systemName}</dd><dt>Template</dt><dd>{sheet.templateName}</dd><dt>Versão de origem</dt><dd>{sheet.versionLabel}</dd><dt>Criada em</dt><dd>{new Intl.DateTimeFormat("pt-BR", { dateStyle: "medium" }).format(new Date(sheet.createdAt))}</dd><dt>Seu acesso</dt><dd>{sheet.memberRole === "OWNER" ? "Proprietário" : sheet.memberRole === "EDITOR" ? "Editor" : "Leitor"}</dd></dl></aside>}
    </div>
    {renderer && page && <nav className={styles["tabs"]} aria-label="Páginas da ficha">{renderer.pages.map(p => <Link key={p.id} aria-current={page.id === p.id ? "page" : undefined} to={`?page=${p.id}`}>{p.label}</Link>)}<span>{renderer.pages.indexOf(page) + 1} de {renderer.pages.length}</span></nav>}
    {share && sheet.memberRole === "OWNER" && <ShareMembersDialog sheetId={sheetId} onClose={closeShare} />}
  </div>;
}
