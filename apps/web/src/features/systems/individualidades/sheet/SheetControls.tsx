import { useContext, useEffect, useRef, useState, type ReactNode } from "react";
import { DescriptionText, DescriptionValues } from "./DescriptionText";
import styles from "./EditableSheet.module.css";

export function Pencil() { return <svg aria-hidden="true" viewBox="0 0 24 24" width="15" height="15"><path d="m4 15 11-11 5 5L9 20l-6 1 1-6Zm10-10 5 5M4 15l5 5" fill="none" stroke="currentColor" strokeWidth="1.6" /></svg>; }

export function InlineField({ label, value, numeric = false, integer = false, min, required = false, multiline = false, disabled, onSave, onDirty, onClean, parseDraft, className = "" }: {
  label: string; value: string | number | null; numeric?: boolean; integer?: boolean; min?: number; required?: boolean; multiline?: boolean; disabled: boolean;
  onSave: (value: string | number | null) => Promise<boolean>; onDirty: () => void; onClean?: () => void;
  parseDraft?: (draft: string) => number | string | undefined; className?: string;
}) {
  const [draft, setDraft] = useState(value === null ? "" : String(value));
  const [invalid, setInvalid] = useState(false);
  const [editing, setEditing] = useState(false);
  const calculationValues = useContext(DescriptionValues);
  const active = useRef(false);
  useEffect(() => { if (!active.current) setDraft(value === null ? "" : String(value)); }, [value]);
  async function commit() {
    active.current = false;
    const text = draft.trim();
    const next = parseDraft ? parseDraft(text) : numeric ? text === "" ? null : Number(text) : text || null;
    if (next === undefined) { setInvalid(true); return; }
    if (required && next === null) { setInvalid(true); return; }
    if (numeric && next !== null && (typeof next !== "number" || !Number.isFinite(next) || Math.abs(next) > Number.MAX_SAFE_INTEGER || (integer && !Number.isInteger(next)) || (min !== undefined && next < min))) { setInvalid(true); return; }
    setInvalid(false);
    if (next !== value) { if (await onSave(next)) setEditing(false); }
    else { onClean?.(); setEditing(false); }
  }
  const attributes = {
    "aria-label": label, "aria-invalid": invalid, value: draft, disabled, placeholder: "—",
    onChange: (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => { setDraft(e.target.value); onDirty(); },
    onFocus: () => { active.current = true; }, onBlur: () => { void commit(); },
    onKeyDown: (e: React.KeyboardEvent<HTMLInputElement | HTMLTextAreaElement>) => {
      if (e.key === "Enter" && !multiline) e.currentTarget.blur();
      if (e.key === "Escape") { setDraft(value === null ? "" : String(value)); active.current = false; setInvalid(false); setEditing(false); onClean?.(); }
    },
  };
  if (multiline && calculationValues && !editing && typeof value === "string" && value.includes("{")) return <span className={styles["descriptionPreview"]}>
    <DescriptionText>{value}</DescriptionText>{!disabled && <button type="button" aria-label={`Editar ${label}`} onClick={() => setEditing(true)}><Pencil /></button>}
  </span>;
  return <span className={`${styles["inline"]} ${className}`}>
    {multiline ? <textarea {...attributes} rows={3} autoFocus={editing} /> : <input {...attributes} type={numeric ? "number" : "text"} step={integer ? "1" : "any"} {...(min === undefined ? {} : { min })} autoComplete="off" />}
    {!disabled && <Pencil />}{invalid && <span className={styles["fieldError"]}>Valor inválido</span>}
  </span>;
}

export function Section({ number, title, children, action, className = "" }: { number: string; title: string; children: ReactNode; action?: ReactNode; className?: string }) {
  return <section className={`${styles["section"]} ${className}`}><header><h3><b>{number}</b>{title}</h3>{action}</header>{children}</section>;
}
export function Value({ label, children, calculated = false }: { label: string; children: ReactNode; calculated?: boolean }) {
  return <div className={styles["value"]}><span>{label}</span><div>{children}{calculated && <small aria-label="Calculado">=</small>}</div></div>;
}
