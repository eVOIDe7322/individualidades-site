import { useEffect, useRef, useState, type FormEvent } from "react";
import { individualidadesSheetChangeSchema, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import styles from "./CatalogDialog.module.css";
import { TrainingDescription } from "./TrainingDescription";

export type Collection = Exclude<keyof IndividualidadesEditableSheet, "revision" | "values" | "skills" | "content" | "basic_abilities">;
type Field = { key: string; label: string; type?: "number" | "checkbox" | "textarea"; nullable?: boolean };
const name: Field = { key: "name", label: "Nome" };
const description: Field = { key: "description", label: "Descrição", type: "textarea" };
const grade: Field = { key: "grade", label: "Grau" };
const reference: Field = { key: "source", label: "Referência" };
const uses: Field = { key: "remaining_uses", label: "Usos restantes", type: "number", nullable: true };
export const recordForms: Record<Collection, { title: string; fields: Field[] }> = {
  conditions: { title: "condição", fields: [name, { key: "effect", label: "Efeito", type: "textarea" }, { key: "source", label: "Origem" }, { key: "duration", label: "Duração" }] },
  damage_defenses: { title: "tipo de dano", fields: [{ key: "context", label: "Tipo / contexto" }, { key: "rd", label: "RD", type: "number" }, { key: "resistant", label: "Resistência", type: "checkbox" }, { key: "immune", label: "Imunidade", type: "checkbox" }] },
  qualities: { title: "qualidade", fields: [name, grade, { ...description, label: "Vantagem natural" }, { key: "applications", label: "Aplicações favorecidas", type: "textarea" }] },
  defects: { title: "defeito", fields: [name, grade, { key: "trigger", label: "Gatilho", type: "textarea" }, { ...description, label: "Consequência" }] },
  training_entries: { title: "treinamento", fields: [name, { key: "category", label: "Categoria" }, { key: "points", label: "PT gastos", type: "number" }] },
  equipment: { title: "equipamento", fields: [name, { key: "quantity", label: "Quantidade", type: "number" }, { key: "weight", label: "Peso", type: "number", nullable: true }, { key: "status", label: "Estado" }, { key: "notes", label: "Observação", type: "textarea" }] },
  techniques: { title: "técnica", fields: [name, grade, { key: "archetype", label: "Arquétipo" }, { key: "action", label: "Ativação" }, { key: "range", label: "Alcance até alvo / centro" }, { key: "area", label: "Área / formato e dimensão" }, { key: "targets", label: "Alvo" }, { key: "effect_attribute", label: "Atributo do efeito" }, { key: "requirements", label: "Outros requisitos", type: "textarea" }, { key: "duration", label: "Duração" }, { key: "closure", label: "Encerramento" }, { key: "payment", label: "Pagamento / recurso e momento" }, { key: "cost", label: "Consumo em PI", type: "number" }, { key: "recharge", label: "Recarga" }, { key: "trigger", label: "Gatilho" }, { key: "timing", label: "Momento / frequência" }, { key: "resistance", label: "Resistência do alvo" }, description, { key: "construction_review", label: "Registro da revisão de construção / Espaços", type: "textarea" }] },
  talents: { title: "talento", fields: [name, description, reference, uses] },
  chosen_abilities: { title: "habilidade", fields: [name, description, reference, uses] },
};
export function RecordDialog({ collection, record, official = false, content = [], busy, onClose, onSave }: { collection: Collection; record?: Record<string, unknown>; official?: boolean; content?: IndividualidadesEditableSheet["content"]; busy: boolean; onClose: () => void; onSave: (change: IndividualidadesSheetChange) => Promise<boolean> }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const returnFocus = useRef(document.activeElement as HTMLElement | null);
  const config = recordForms[collection];
  const [draft, setDraft] = useState<Record<string, unknown>>(() => record ?? Object.fromEntries([["id", crypto.randomUUID()], ...config.fields.map(f => [f.key, f.type === "checkbox" ? false : f.type === "number" ? f.nullable ? null : f.key === "quantity" ? 1 : 0 : ""])]));
  const [invalid, setInvalid] = useState(false);
  const [step, setStep] = useState(0);
  const wizard = collection === "techniques";
  const steps = ["IDENTIFICAÇÃO", "PARÂMETROS DE USO", "DESCRIÇÃO", "REVISÃO"];
  const groups = [["name", "grade", "archetype", "action", "range", "area", "targets", "effect_attribute", "requirements"], ["duration", "closure", "payment", "cost", "recharge", "trigger", "timing", "resistance"], ["description"], ["construction_review"]];
  useEffect(() => { const element = dialog.current; element?.showModal(); return () => { element?.close(); queueMicrotask(() => returnFocus.current?.focus()); }; }, []);
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (wizard && step < 3) { setStep(previous => previous + 1); return; }
    const result = individualidadesSheetChangeSchema.safeParse({ collection, record: draft });
    if (!result.success) { setInvalid(true); return; }
    setInvalid(false); if (await onSave(result.data)) onClose();
  }
  return <dialog ref={dialog} data-mode={collection === "qualities" || collection === "defects" ? "compact" : "create"} className={styles["dialog"]} aria-labelledby="record-title" onCancel={event => { event.preventDefault(); if (!busy) onClose(); }}>
    <form onSubmit={event => void submit(event)}><header className={styles["header"]}><span>INDIVIDUALIDADES / {record ? "REGISTRO DA FICHA" : "CRIAÇÃO"}{wizard ? ` / ${step + 1} DE 4` : ""}</span><h2 id="record-title">{record ? "Editar" : "Criar"} {config.title}{wizard ? ` · ${steps[step]}` : ""}</h2><button type="button" aria-label="Fechar formulário" disabled={busy} onClick={onClose}>×</button></header>
      {official && <p className={styles["intro"]}>Definição oficial atualizada pelo catálogo. Ajuste aqui os dados desta instância.</p>}
      {collection === "training_entries" && record && <div className={styles["intro"]}><TrainingDescription instanceId={String(record["id"])} content={content} /></div>}
      {wizard && step === 3 && <div className={styles["intro"]}><h3>{String(draft["name"])}</h3><p>{String(draft["grade"])} · {String(draft["archetype"])} · {String(draft["action"])}</p><p>{String(draft["description"])}</p><p>Confira a construção e os Espaços com a mesa, conforme a seção 4.7. Este registro não aplica efeitos nem gasta PT ou PI.</p></div>}
      <fieldset className={styles["form"]} disabled={busy}>{config.fields.filter(f => !wizard || groups[step]?.includes(f.key)).map(f => {
        const required = !f.nullable && (["name", "context"].includes(f.key) || ["qualities", "defects"].includes(collection) && ["grade", "description", ...(collection === "defects" ? ["trigger"] : [])].includes(f.key) || wizard && ["grade", "archetype", "action", "range", "targets", "description"].includes(f.key));
        return <label className={f.type === "textarea" ? styles["full"] : ""} key={f.key}>{f.label}{required && f.key !== "name" && f.key !== "context" ? " *" : ""}{f.key === "grade" && ["qualities", "defects", "techniques"].includes(collection) ? <select required value={String(draft[f.key] ?? "")} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.value }))}><option value="">Selecionar…</option>{[1,2,3,4,5].map(n => { const value = `${collection === "qualities" ? "Q" : collection === "defects" ? "D" : "G"}${n}`; return <option key={value}>{value}</option>; })}</select> : f.type === "textarea" ? <textarea required={required} readOnly={official && ["description","effect"].includes(f.key)} value={String(draft[f.key] ?? "")} maxLength={20000} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.value }))} /> : f.type === "checkbox" ? <input type="checkbox" checked={draft[f.key] === true} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.checked }))} /> : <input readOnly={official && ["name","source"].includes(f.key) && collection !== "conditions"} type={f.type ?? "text"} value={String(draft[f.key] ?? "")} required={required} maxLength={f.key === "name" || f.key === "context" ? 160 : 1000} step={f.key === "weight" ? "any" : "1"} min={f.type === "number" ? 0 : undefined} onChange={e => setDraft(d => ({ ...d, [f.key]: f.type === "number" ? e.target.value === "" ? null : Number(e.target.value) : e.target.value }))} />}</label>;
      })}</fieldset>
      {invalid && <p role="alert">Confira os campos e os valores informados.</p>}
      <footer className={styles["footer"]}><button type="button" disabled={busy} onClick={wizard && step > 0 ? () => setStep(previous => previous - 1) : onClose}>{wizard && step > 0 ? "← VOLTAR" : "Cancelar"}</button><button className={styles["primary"]} disabled={busy}>{busy ? "Salvando…" : wizard && step < 3 ? "CONTINUAR →" : "Salvar registro"}</button></footer>
    </form>
  </dialog>;
}
