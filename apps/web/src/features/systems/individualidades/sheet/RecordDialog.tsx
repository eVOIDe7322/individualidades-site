import { useContext, useState, type FormEvent } from "react";
import { TemplateContentContext } from "./template-context";
import { individualidadesSheetChangeSchema, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import styles from "./CatalogDialog.module.css";
import { TrainingDescription } from "./TrainingDescription";
import { ModalDialog } from "../../../../shared/ui/ModalDialog";
import { individualidadesImproveAttributeTrainingId } from "@individualidades/domain/systems/individualidades";

export type Collection = Exclude<keyof IndividualidadesEditableSheet, "revision" | "values" | "skills" | "content" | "basic_abilities" | "calculation_formulas">;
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
export function RecordDialog({ collection, record, official = false, content = [], busy, onClose, onSave, onDelete, onDirty }: { collection: Collection; record?: Record<string, unknown>; official?: boolean; content?: IndividualidadesEditableSheet["content"]; busy: boolean; onClose: () => void; onSave: (change: IndividualidadesSheetChange) => Promise<boolean>; onDelete?: () => Promise<boolean>; onDirty?: () => void }) {
  const config = recordForms[collection];
  const templateContext = useContext(TemplateContentContext);
  const automaticAttributeTraining = collection === "training_entries" && Boolean(record && content.some(item => item.instance_id === record["id"] && item.catalog_item_id === individualidadesImproveAttributeTrainingId));
  const [draft, setDraft] = useState<Record<string, unknown>>(() => record ?? Object.fromEntries([["id", crypto.randomUUID()], ...config.fields.map(f => [f.key, f.type === "checkbox" ? false : f.type === "number" ? f.nullable ? null : f.key === "quantity" ? 1 : 0 : ""])]));
  const [invalid, setInvalid] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);
  async function submit(event: FormEvent) {
    event.preventDefault();
    const result = individualidadesSheetChangeSchema.safeParse({ collection, record: draft });
    if (!result.success) { setInvalid(true); return; }
    setInvalid(false); if (await onSave(result.data)) onClose();
  }
  const defense = collection === "damage_defenses";
  const compact = collection === "qualities" || collection === "defects" || defense;
  return <ModalDialog size={compact ? "compact" : "standard"} mode={compact ? "compact" : "create"} className={styles["dialog"]} labelledBy="record-title" dismissible={!busy} onRequestClose={onClose}>
    <form onInputCapture={onDirty} onSubmit={event => void submit(event)}><header className={styles["header"]}><span>INDIVIDUALIDADES / {templateContext ? "CONTEÚDO INICIAL" : record ? "REGISTRO DA FICHA" : "CRIAÇÃO"}</span><h2 id="record-title">{record ? "Editar" : "Criar"} {config.title}</h2><button type="button" aria-label="Fechar formulário" disabled={busy} onClick={onClose}>×</button></header>
      {official && <p className={styles["intro"]}>Definição oficial atualizada pelo catálogo. Ajuste aqui os dados desta instância.</p>}
      {collection === "training_entries" && record && <div className={styles["intro"]}><TrainingDescription instanceId={String(record["id"])} content={content} /></div>}
      {automaticAttributeTraining && <label>Atributo que recebe +1<select required value={String(draft["attribute_increase"] ?? "")} onChange={e => setDraft(d => ({ ...d, attribute_increase: e.target.value || null }))}><option value="">Selecionar atributo…</option>{[["strength","Força"],["speed","Velocidade"],["intelligence","Inteligência"],["charisma","Carisma"],["constitution","Constituição"],["technique","Técnica"],["power","Poder"]].map(([value,label]) => <option key={value} value={value}>{label}</option>)}</select><small>O bônus é aplicado automaticamente aos totais e cálculos da ficha.</small></label>}
      {defense ? <fieldset className={styles["defenseEditor"]} disabled={busy}>
        <div className={styles["defenseIntro"]}><span>DEFESA DA FICHA</span><h3>Proteção por tipo de dano</h3><p>Registre como esta ficha reage a um tipo de dano ou situação específica.</p></div>
        <label className={styles["defenseContext"]}>Tipo de dano ou contexto<input autoFocus required value={String(draft["context"] ?? "")} maxLength={160} placeholder="Ex.: Fogo, queda, veneno" onChange={e => setDraft(d => ({ ...d, context: e.target.value }))}/></label>
        <label className={styles["defenseRd"]}>Redução de dano (RD)<span className={styles["defenseInput"]}><input type="number" min={0} step={1} value={String(draft["rd"] ?? 0)} onChange={e => setDraft(d => ({ ...d, rd: e.target.value === "" ? 0 : Number(e.target.value) }))}/><small>pontos</small></span></label>
        <div className={styles["defenseOptions"]}>
          <label className={styles["defenseOption"]}><input type="checkbox" checked={draft["resistant"] === true} onChange={e => setDraft(d => ({ ...d, resistant: e.target.checked }))}/><span><strong>Resistência</strong><small>Marque se a ficha possui resistência a este dano ou contexto.</small></span><b aria-hidden="true">✓</b></label>
          <label className={styles["defenseOption"]}><input type="checkbox" checked={draft["immune"] === true} onChange={e => setDraft(d => ({ ...d, immune: e.target.checked }))}/><span><strong>Imunidade</strong><small>Marque se a ficha é imune a este dano ou contexto.</small></span><b aria-hidden="true">✓</b></label>
        </div>
      </fieldset> : <fieldset className={styles["form"]} disabled={busy}>{config.fields.filter(f => !templateContext || f.key !== "remaining_uses").map(f => {
        const required = !f.nullable && (["name", "context"].includes(f.key) || ["qualities", "defects"].includes(collection) && ["grade", "description", ...(collection === "defects" ? ["trigger"] : [])].includes(f.key));
        return <label className={f.type === "textarea" ? styles["full"] : ""} key={f.key}>{f.label}{required && f.key !== "name" && f.key !== "context" ? " *" : ""}{f.key === "grade" && ["qualities", "defects", "techniques"].includes(collection) ? <select required value={String(draft[f.key] ?? "")} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.value }))}><option value="">Selecionar…</option>{[1,2,3,4,5].map(n => { const value = `${collection === "qualities" ? "Q" : collection === "defects" ? "D" : "G"}${n}`; return <option key={value}>{value}</option>; })}</select> : f.type === "textarea" ? <textarea required={required} readOnly={official && ["description","effect"].includes(f.key)} value={String(draft[f.key] ?? "")} maxLength={20000} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.value }))} /> : f.type === "checkbox" ? <input type="checkbox" checked={draft[f.key] === true} onChange={e => setDraft(d => ({ ...d, [f.key]: e.target.checked }))} /> : <input readOnly={official && ["name","source"].includes(f.key) && collection !== "conditions"} type={f.type ?? "text"} value={String(draft[f.key] ?? "")} required={required} maxLength={f.key === "name" || f.key === "context" ? 160 : 1000} step={f.key === "weight" ? "any" : "1"} min={f.type === "number" ? 0 : undefined} onChange={e => setDraft(d => ({ ...d, [f.key]: f.type === "number" ? e.target.value === "" ? null : Number(e.target.value) : e.target.value }))} />}</label>;
      })}</fieldset>}
      {invalid && <p role="alert">Confira os campos e os valores informados.</p>}
      {confirmDelete && <div className={styles["deleteConfirm"]} role="alert"><strong>Remover este registro de defesa?</strong><span>Essa alteração será registrada no histórico da ficha.</span><button type="button" disabled={busy} onClick={() => setConfirmDelete(false)}>Cancelar</button><button type="button" disabled={busy} onClick={async () => { if (await onDelete?.()) onClose(); }}>{busy ? "Removendo…" : "Confirmar remoção"}</button></div>}
      <footer className={styles["footer"]}>{onDelete && record && !confirmDelete ? <button type="button" className={styles["deleteButton"]} disabled={busy} onClick={() => setConfirmDelete(true)}>Remover registro</button> : <span /> }<div><button type="button" disabled={busy} onClick={onClose}>Cancelar</button><button className={styles["primary"]} disabled={busy}>{busy ? "Salvando…" : "Salvar registro"}</button></div></footer>
    </form>
  </ModalDialog>;
}
