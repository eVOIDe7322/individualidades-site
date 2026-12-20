import type { ReactNode } from "react";
import { Link, useParams, useSearchParams } from "react-router";
import { useQuery } from "@tanstack/react-query";
import type { AvailableTemplateVersion } from "@individualidades/contracts/core";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import styles from "../../shared/ui/Workspace.module.css";
import { listAvailableTemplates } from "./api";
import pageStyles from "./TemplatePreviewPage.module.css";

export interface TemplatePreviewRendererDefinition {
  pages: readonly { id: string; label: string }[];
  render: (template: AvailableTemplateVersion, pageId: string, userId: string) => ReactNode;
}

export function TemplatePreviewPage({ renderers, versionRenderers, ...identity }: WorkspaceIdentity & {
  renderers: Readonly<Record<string, TemplatePreviewRendererDefinition>>;
  versionRenderers?: Readonly<Record<string, TemplatePreviewRendererDefinition>>;
}) {
  const { templateVersionId = "" } = useParams();
  const [params] = useSearchParams();
  const query = useQuery({ queryKey: ["templates", identity.userId], queryFn: listAvailableTemplates, retry: false });
  const template = query.data?.find(item => item.templateVersionId === templateVersionId);
  const renderer = template ? versionRenderers?.[template.templateVersionId] ?? renderers[template.systemId] : undefined;
  const page = renderer?.pages.find(item => item.id === params.get("page")) ?? renderer?.pages[0];

  return <DriveShell {...identity} search="" onSearch={() => undefined}>
    <div className={pageStyles["heading"]}>
      <div><p className={pageStyles["eyebrow"]}>TEMPLATE · PRÉVIA</p><h1>{template?.templateName ?? "Visualizar template"}</h1>
        {template && <p className={styles["subtitle"]}>{template.systemName} · versão {template.versionLabel}{template.isCurrent ? " · Atual" : ""}</p>}</div>
      <div className={pageStyles["actions"]}><Link className={styles["secondary"]} to="/templates">Voltar aos templates</Link>
        {template && <Link className={styles["primary"]} to={`/sheets/new?templateVersion=${template.templateVersionId}`}>Criar ficha</Link>}</div>
    </div>
    <p className={pageStyles["notice"]}>Prévia somente leitura. Nenhuma alteração será salva.</p>
    {query.isPending && <div role="status" aria-label="Carregando template" className={styles["loading"]} />}
    {query.isError && <div role="alert" className={styles["error"]}>Não foi possível carregar o template. <button className={styles["secondary"]} type="button" onClick={() => void query.refetch()}>Tentar novamente</button></div>}
    {query.isSuccess && !template && <section className={styles["empty"]}><h2>Template indisponível</h2><p>Confira se ainda tem acesso a esta versão publicada.</p><Link className={styles["secondary"]} to="/templates">Voltar aos templates</Link></section>}
    {template && renderer && <nav className={pageStyles["tabs"]} aria-label="Páginas do Template">{renderer.pages.map(item => <Link key={item.id} aria-current={page?.id === item.id ? "page" : undefined} to={`/templates/preview/${templateVersionId}?page=${item.id}`}>{item.label}</Link>)}</nav>}
    {template && <main className={pageStyles["preview"]} aria-label={`Prévia de ${template.templateName}`}>
      {renderer && page ? renderer.render(template, page.id, identity.userId) : <section className={styles["empty"]}><h2>Prévia visual indisponível</h2><p>Este sistema ainda não tem uma prévia implementada.</p></section>}
    </main>}
  </DriveShell>;
}
