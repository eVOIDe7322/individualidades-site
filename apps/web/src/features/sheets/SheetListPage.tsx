import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Link } from "react-router";
import { DriveShell, type WorkspaceIdentity } from "../../shared/ui/DriveShell";
import styles from "../../shared/ui/Workspace.module.css";
import { listSheets } from "./api";

export function SheetListPage({ view = "mine", ...identity }: WorkspaceIdentity & { view?: "mine" | "shared" }) {
  const [search, setSearch] = useState("");
  const [grid, setGrid] = useState(false);
  const query = useQuery({ queryKey: ["sheets", identity.userId], queryFn: listSheets, retry: false });
  const visibleSheets = query.data?.filter(sheet => view === "shared" ? sheet.memberRole !== "OWNER" : sheet.memberRole === "OWNER") ?? [];
  const rows = visibleSheets.filter(s => `${s.name} ${s.systemName}`.toLocaleLowerCase().includes(search.toLocaleLowerCase()));
  const title = view === "shared" ? "Compartilhadas comigo" : "Minhas fichas";
  return <DriveShell {...identity} search={search} onSearch={setSearch}>
    <h1>{title}</h1><p className={styles["subtitle"]}>{view === "shared" ? "Fichas compartilhadas com sua conta." : "Suas fichas, reunidas em um só lugar."}</p>
    {query.isPending && <div role="status" aria-label="Carregando fichas" className={styles["loading"]} />}
    {query.isError && <div role="alert" className={styles["error"]}>Não foi possível carregar suas fichas. <button className={styles["secondary"]} onClick={() => void query.refetch()}>Tentar novamente</button></div>}
    {query.isSuccess && <>
      <div className={styles["tools"]}><span>{rows.length} {rows.length === 1 ? "ficha" : "fichas"}</span><div><button className={styles["quietButton"]} aria-pressed={!grid} onClick={() => setGrid(false)}>Lista</button><button className={styles["quietButton"]} aria-pressed={grid} onClick={() => setGrid(true)}>Grade</button></div></div>
      {rows.length === 0 ? <section className={styles["empty"]}>
        <h2>{search ? "Nenhuma ficha encontrada." : view === "shared" ? "Ainda não há fichas compartilhadas com você." : "Você ainda não possui fichas."}</h2>
        <p>{search ? "Tente outro nome ou sistema." : view === "shared" ? "Quando alguém compartilhar uma ficha com sua conta, ela aparecerá aqui." : "Crie sua primeira ficha através de um template."}</p>
        {view === "mine" && <Link className={styles["primary"]} to="/sheets/new">＋ Nova ficha</Link>}
      </section>
        : grid ? <div className={styles["grid"]}>{rows.map(s => <Link className={styles["file"]} key={s.sheetId} to={`/sheets/${s.sheetId}`}><span className={styles["badge"]}>{s.systemName}</span><h2>{s.name}</h2><p>{s.templateName} · v{s.versionLabel}</p></Link>)}</div>
          : <table className={styles["table"]}><thead><tr><th>Nome</th><th>Sistema</th><th>Template</th><th>Seu acesso</th></tr></thead><tbody>{rows.map(s => <tr key={s.sheetId}><td><Link to={`/sheets/${s.sheetId}`}>{s.name}</Link></td><td>{s.systemName}</td><td>{s.templateName} · v{s.versionLabel}</td><td>{s.memberRole === "OWNER" ? "Proprietário" : s.memberRole === "EDITOR" ? "Editor" : "Leitor"}</td></tr>)}</tbody></table>}
    </>}
  </DriveShell>;
}
