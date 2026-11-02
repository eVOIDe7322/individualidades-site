import { createContext, useContext, useEffect, useId, useState, type CSSProperties, type ReactNode } from "react";
import styles from "./ModificationHint.module.css";

const ActiveHint = createContext<{ id: string | null; activate: (id: string) => void } | null>(null);
export function ModificationHintScope({ children }: { children: ReactNode }) {
  const [id, activate] = useState<string | null>(null);
  return <ActiveHint value={{ id, activate }}>{children}</ActiveHint>;
}

export function ModificationHint({ name, cost, description, reference, children }: {
  name: string; cost: string; description: string; reference?: string | undefined;
  children: (descriptionId: string | undefined) => ReactNode;
}) {
  const id = useId();
  const scope = useContext(ActiveHint);
  const [position, setPosition] = useState<CSSProperties | null>(null);
  const visible = position && (!scope || scope.id === id);
  function reveal(element: HTMLElement) {
    const anchor = element.firstElementChild?.getBoundingClientRect();
    if (!anchor) return;
    scope?.activate(id);
    const width = Math.min(360, window.innerWidth - 24);
    const below = window.innerHeight - anchor.bottom;
    const above = anchor.top;
    const useBottom = below < 180 && above > below;
    setPosition({ width, left: Math.max(12, Math.min(anchor.left, window.innerWidth - width - 12)),
      ...(useBottom ? { bottom: window.innerHeight - anchor.top } : { top: anchor.bottom }),
      maxHeight: Math.max(80, Math.min(320, (useBottom ? above : below) - 12)) });
  }
  useEffect(() => {
    if (!position || scope && scope.id !== id) return;
    const close = () => setPosition(null);
    const scroll = (event: Event) => {
      if (!(event.target instanceof Element) || !event.target.closest(`[id="${id}"]`)) close();
    };
    window.addEventListener("resize", close);
    window.addEventListener("scroll", scroll, true);
    return () => { window.removeEventListener("resize", close); window.removeEventListener("scroll", scroll, true); };
  }, [position, id, scope]);
  return <span className={styles["target"]} onMouseEnter={e => reveal(e.currentTarget)} onMouseLeave={() => setPosition(null)}
    onFocus={e => reveal(e.currentTarget)} onBlur={e => { if (!e.currentTarget.contains(e.relatedTarget as Node | null)) setPosition(null); }}
    onKeyDown={e => { if (e.key === "Escape" && visible) { e.preventDefault(); e.stopPropagation(); setPosition(null); } }}>
    {children(visible ? id : undefined)}
    {visible && <span role="tooltip" id={id} className={styles["card"]} style={position}>
      <strong>{name}</strong><span className={styles["cost"]}>{cost}</span>
      <span className={styles["description"]}>{description}</span>
      {reference && <small>{reference}</small>}
    </span>}
  </span>;
}
