import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Link, useSearchParams } from "react-router";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import styles from "../../shared/ui/Workspace.module.css";
import { listAvailableTemplates } from "./api";

type AdditionalTemplate = { title: string; description: string; href: string };

export function TemplateListPage({ additionalTemplate, ...identity }: WorkspaceIdentity & { additionalTemplate?: AdditionalTemplate }) {
  const [params] = useSearchParams();
  const [search, setSearch] = useState(params.get("q") ?? "");
  const query = useQuery({ queryKey: ["templates", identity.userId], queryFn: listAvailableTemplates, retry: false });
  const rows = query.data?.filter(t => `${t.templateName} ${t.systemName} ${t.versionLabel}`.toLocaleLowerCase().includes(search.toLocaleLowerCase())) ?? [];
  const additional = additionalTemplate && additionalTemplate.title.toLocaleLowerCase().includes(search.trim().toLocaleLowerCase()) ? additionalTemplate : null;
  return <DriveShell {...identity} search={search} onSearch={setSearch}>
    <h1>Templates</h1><p className={styles["subtitle"]}>Comece uma ficha a partir de um modelo publicado.</p>
    {query.isPending && <div role="status" aria-label="Carregando templates" className={styles["loading"]} />}
    {query.isError && <div role="alert" className={styles["error"]}>Não foi possível carregar os templates disponíveis. <button className={styles["secondary"]} onClick={() => void query.refetch()}>Tentar novamente</button></div>}
    {query.isSuccess && rows.length === 0 && !additional && <section className={styles["empty"]}><h2>Nenhum template disponível.</h2><p>{search ? "Tente outro nome ou sistema." : "Os templates aparecem quando seu autor libera o acesso para sua conta."}</p></section>}
    {rows.map(t => { const current = t.isCurrent; return <section key={t.templateVersionId} className={styles["section"]}>
      <h2>{t.systemName} · {current ? "Versão atual" : "Outra versão publicada"}</h2>
      <div className={styles["template"]}><span className={styles["templateIcon"]} aria-hidden="true">▤</span><div><span className={styles["badge"]}>v{t.versionLabel}</span><h3>{t.templateName}</h3><p>{t.systemName}</p><div className={styles["templateActions"]}><Link className={styles["secondary"]} to={`/templates/preview/${t.templateVersionId}`}>Visualizar template</Link><Link className={styles["primary"]} to={`/sheets/new?templateVersion=${t.templateVersionId}`}>Criar ficha</Link></div></div></div>
    </section>; })}
    {additional && <section className={styles["section"]}>
      <h2>Outra versão publicada</h2>
      <div className={styles["template"]}><span className={styles["templateIcon"]} aria-hidden="true">▤</span><div>
        <span className={styles["badge"]}>Simplificada</span><h3>{additional.title}</h3><p>{additional.description}</p>
        <div className={styles["templateActions"]}><Link className={styles["primary"]} to={additional.href}>Abrir ficha</Link></div>
      </div></div>
    </section>}
    {rows.length > 0 && <p className={styles["hint"]}>Novas versões de template não alteram suas fichas automaticamente.</p>}
  </DriveShell>;
}
