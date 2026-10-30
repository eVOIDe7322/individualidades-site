import { useRef, type ReactNode } from "react";
import { NavLink } from "react-router";
import styles from "./Workspace.module.css";

export interface WorkspaceIdentity {
  userId: string;
  userLabel: string;
  onSignOut: () => void;
  isSystemAdmin?: boolean;
  adminLoading?: boolean;
}

export function DriveShell({ children, search, onSearch, onSearchSubmit, userLabel, onSignOut, isSystemAdmin, searchLabel = "Pesquisar fichas e templates" }: WorkspaceIdentity & {
  children: ReactNode; search: string; onSearch: (value: string) => void; onSearchSubmit?: () => void; searchLabel?: string;
}) {
  const menu = useRef<HTMLDialogElement>(null);
  const navigation = <>
    <NavLink className={styles["primary"] ?? ""} to="/sheets/new">＋ Nova ficha</NavLink>
    <nav onClick={() => menu.current?.close()}>
      <NavLink to="/" end>Início</NavLink>
      <NavLink to="/sheets" end>Minhas fichas</NavLink>
      <button disabled>Compartilhadas comigo</button>
      <NavLink to="/templates">Templates</NavLink>
      <button disabled>Minha biblioteca</button>
      <button disabled>Recentes</button>
      <button disabled>Favoritas</button>
      <button disabled>Lixeira</button><hr /><button disabled>Configurações</button>
      {isSystemAdmin && <><hr /><NavLink to="/admin/official-abilities">Habilidades oficiais</NavLink></>}
    </nav>
  </>;
  return <div className={styles["workspace"]}>
    <a href="#workspace-content" className={styles["skipLink"]}>Ir para o conteúdo</a>
    <header className={styles["topbar"]}>
      <button className={styles["menuButton"]} aria-label="Abrir navegação" onClick={() => menu.current?.showModal()}>☰</button>
      <NavLink to="/" className={styles["brand"] ?? ""}><span aria-hidden="true">▤</span> Fichas</NavLink>
      <input type="search" aria-label={searchLabel} placeholder={`${searchLabel}…`} value={search} onChange={e => onSearch(e.target.value)} onKeyDown={e => { if (e.key === "Enter") onSearchSubmit?.(); }} className={styles["search"]} />
      <span className={styles["avatar"]} title={userLabel}>{userLabel.slice(0, 1).toLocaleUpperCase()}</span>
      <button onClick={onSignOut} className={styles["quietButton"]}>Sair</button>
    </header>
    <aside className={styles["sidebar"]} aria-label="Navegação principal">{navigation}</aside>
    <dialog ref={menu} aria-label="Navegação principal" className={`${styles["sidebar"]} ${styles["navigationDialog"]}`}>
      <button className={styles["quietButton"]} onClick={() => menu.current?.close()}>Fechar navegação</button>{navigation}
    </dialog>
    <main id="workspace-content" className={styles["content"]}>{children}</main>
  </div>;
}
