import { useEffect, useRef, useState, type ReactNode } from "react";
import { NavLink } from "react-router";
import styles from "./Workspace.module.css";

export interface WorkspaceIdentity {
  userId: string;
  userLabel: string;
  userName?: string;
  userPicture?: string | null;
  onSignOut: () => void;
  onSwitchAccount?: () => void;
  isGoogleAccount?: boolean;
  isSystemAdmin?: boolean;
  adminLoading?: boolean;
}

function AccountAvatar({ src, label, large = false }: { src?: string | null | undefined; label: string; large?: boolean }) {
  const [imageFailed, setImageFailed] = useState(false);
  const className = large ? `${styles["avatar"]} ${styles["profileAvatar"]}` : styles["avatar"];
  if (!src || imageFailed) return <span className={className} aria-hidden="true">{label.trim().slice(0, 1).toLocaleUpperCase() || "?"}</span>;
  return <img className={large ? styles["profileAvatar"] : styles["avatarImage"]} src={src} alt="" referrerPolicy="no-referrer" onError={() => setImageFailed(true)} />;
}

export function DriveShell({ children, search, onSearch, onSearchSubmit, userLabel, userName, userPicture, onSignOut, onSwitchAccount, isGoogleAccount, isSystemAdmin, searchLabel = "Pesquisar fichas e templates" }: WorkspaceIdentity & {
  children: ReactNode; search: string; onSearch: (value: string) => void; onSearchSubmit?: () => void; searchLabel?: string;
}) {
  const menu = useRef<HTMLDialogElement>(null);
  const profileMenu = useRef<HTMLDetailsElement>(null);
  const profileLabel = userName?.trim() || userLabel;
  useEffect(() => {
    const closeOutside = (event: PointerEvent) => { if (!profileMenu.current?.contains(event.target as Node)) profileMenu.current?.removeAttribute("open"); };
    const closeOnEscape = (event: KeyboardEvent) => { if (event.key === "Escape") profileMenu.current?.removeAttribute("open"); };
    document.addEventListener("pointerdown", closeOutside);
    document.addEventListener("keydown", closeOnEscape);
    return () => { document.removeEventListener("pointerdown", closeOutside); document.removeEventListener("keydown", closeOnEscape); };
  }, []);
  const navigation = <>
    <NavLink className={styles["primary"] ?? ""} to="/sheets/new">＋ Nova ficha</NavLink>
    <nav onClick={() => menu.current?.close()}>
      <NavLink to="/" end>Início</NavLink>
      <NavLink to="/sheets" end>Minhas fichas</NavLink>
      <NavLink to="/sheets/shared" end>Compartilhadas comigo</NavLink>
      <NavLink to="/templates">Templates</NavLink>
      <NavLink to="/templates/manage">Templates que gerencio</NavLink>
      <button disabled>Minha biblioteca</button>
      <button disabled>Recentes</button>
      <button disabled>Favoritas</button>
      <button disabled>Lixeira</button><hr /><button disabled>Configurações</button>
      {isSystemAdmin && <><hr /><NavLink to="/admin/users/invitations">Usuários e acesso</NavLink><NavLink to="/admin/official-abilities">Habilidades oficiais</NavLink></>}
    </nav>
  </>;
  return <div className={styles["workspace"]}>
    <a href="#workspace-content" className={styles["skipLink"]}>Ir para o conteúdo</a>
    <header className={styles["topbar"]}>
      <button className={styles["menuButton"]} aria-label="Abrir navegação" onClick={() => menu.current?.showModal()}>☰</button>
      <NavLink to="/" className={styles["brand"] ?? ""}><img src="/platform-mark.svg" alt="" /> Fichas</NavLink>
      <input type="search" aria-label={searchLabel} placeholder={`${searchLabel}…`} value={search} onChange={e => onSearch(e.target.value)} onKeyDown={e => { if (e.key === "Enter") onSearchSubmit?.(); }} className={styles["search"]} />
      <details ref={profileMenu} className={styles["profileMenu"]}>
        <summary className={styles["profileTrigger"]} aria-label={`Conta: ${profileLabel}`} title="Abrir menu da conta">
          <AccountAvatar src={userPicture} label={profileLabel} />
        </summary>
        <section className={styles["profilePopover"]} aria-label="Conta">
          <div className={styles["profileIdentity"]}>
            <AccountAvatar src={userPicture} label={profileLabel} large />
            <strong title={profileLabel}>{profileLabel}</strong>
            <span title={userLabel}>{userLabel}</span>
          </div>
          <div className={styles["profileActions"]}>
            {isGoogleAccount && <a href="https://myaccount.google.com/" target="_blank" rel="noreferrer">Gerenciar Conta Google</a>}
            {onSwitchAccount && <button type="button" onClick={() => { profileMenu.current?.removeAttribute("open"); onSwitchAccount(); }}>Trocar de conta</button>}
            <button type="button" onClick={() => { profileMenu.current?.removeAttribute("open"); onSignOut(); }}>Sair</button>
          </div>
        </section>
      </details>
    </header>
    <aside className={styles["sidebar"]} aria-label="Navegação principal">{navigation}</aside>
    <dialog ref={menu} aria-label="Navegação principal" className={`${styles["sidebar"]} ${styles["navigationDialog"]}`}>
      <button className={styles["quietButton"]} onClick={() => menu.current?.close()}>Fechar navegação</button>{navigation}
    </dialog>
    <main id="workspace-content" className={styles["content"]}>{children}</main>
  </div>;
}
