import {useRef,useState,type FormEvent} from "react";
import {individualidadesCatalogItemSchema,individualidadesContentDefinitionSchema,type IndividualidadesCatalogItem,type IndividualidadesContentDefinition,type IndividualidadesContentType} from "@individualidades/contracts/systems/individualidades";
import {getSupabaseClient} from "../../../authentication";
import styles from "./CatalogDialog.module.css";
export const catalogLabels: Record<IndividualidadesContentType, string> = { variant: "variante", personality: "personalidade", talent: "talento", ability: "habilidade", equipment: "equipamento", condition: "condição", training: "treinamento", modification: "modificação" };
export const plurals: Record<IndividualidadesContentType, string> = { variant: "VARIANTES", personality: "PERSONALIDADES", talent: "TALENTOS", ability: "HABILIDADES", equipment: "EQUIPAMENTOS", condition: "CONDIÇÕES", training: "TREINAMENTOS", modification: "MODIFICAÇÕES" };
export const detailLabels: Record<string, string> = { activation: "Ativação / gatilho", frequency: "Usos / frequência e recuperação", range: "Alcance / alvos", duration: "Duração", resource: "Custo / recurso", resistance: "Resistência / teste e CD", ending: "Término / remoção", severity: "Severidade", trait: "Traço", passives: "Passivas e penalidades", ability: "Habilidade vinculada", price: "Preço de referência", state: "Estado / uso / conservação", repetition: "Repetição / progressão" };
const detailsByKind: Record<IndividualidadesContentType, string[]> = {
  variant: [], personality: ["trait", "passives", "ability", "activation", "frequency", "range", "duration", "resource", "resistance"],
  talent: ["activation", "resource", "frequency", "range", "duration"], ability: ["activation", "resource", "frequency", "range", "duration", "resistance"],
  equipment: ["price", "state"], condition: ["severity", "resistance", "duration", "ending"], training: ["repetition"], modification: [],
};
const emptyDefinition = (): IndividualidadesContentDefinition => ({ name: "", repeatable: false, default_quantity: 1, description: "", category: "", requirements: "", reference: "", minimum_level: 1, specialization: null, focus: null, weight: null, cost: null, details: {} });

export function CustomContentForm({kind,sheetId,busy,onCancel,onCreated,onPending,initialCombat}: {kind:IndividualidadesContentType;sheetId:string;busy:boolean;onCancel:()=>void;onCreated:(item:IndividualidadesCatalogItem)=>void;onPending?:(pending:boolean)=>void;initialCombat?:Pick<IndividualidadesContentDefinition,"specialization"|"focus">}) {
 const [draft,setDraft]=useState(()=>({...emptyDefinition(),...(kind==="ability"?initialCombat:{})}));
 const [invalid,setInvalid]=useState<Record<string,string>>({});const [error,setError]=useState("");const [saving,setSaving]=useState(false);
 const pendingCreate=useRef<{id:string;definition:IndividualidadesContentDefinition}|null>(null);const disabled=busy||saving;
  async function create(event: FormEvent) {
    event.preventDefault();
    const parsed = individualidadesContentDefinitionSchema.safeParse({ ...draft, name: draft.name.trim(), category: draft.category || plurals[kind] });
    if (!parsed.success) { setInvalid(Object.fromEntries(parsed.error.issues.map(issue => [String(issue.path[0]), "Confira este campo."]))); return; }
    if (kind === "modification" && !["Menor", "Maior", "Excepcional"].includes(parsed.data.category)) { setInvalid({ category: "Escolha a classe." }); return; }
    pendingCreate.current ??= { id: crypto.randomUUID(), definition: parsed.data };
    setSaving(true); onPending?.(true); setError(""); setInvalid({});
    try {
      const response = await getSupabaseClient()!.rpc("create_individualidades_content", { sheet_id: sheetId, command_id: pendingCreate.current.id, content_type: kind, definition: pendingCreate.current.definition });
      if (response.error) throw new Error();
      const created = individualidadesCatalogItemSchema.parse(response.data);
      pendingCreate.current = null; onCreated(created);
      // Search and filters remain unchanged. A newly created option can be outside the current search.

    } catch { setError("Não foi possível confirmar a criação. Tente novamente para conferir o mesmo registro."); }
    finally { setSaving(false); onPending?.(false); }
  }
  function field(key: "name" | "description" | "category" | "requirements" | "reference", label: string, multiline = false, required = false) {
    return <label className={key === "description" || key === "requirements" || key === "reference" ? styles["full"] : ""}>{label}{required ? " *" : ""}{multiline ? <textarea value={draft[key]} required={required} maxLength={key === "description" ? 20000 : 4000} aria-invalid={Boolean(invalid[key])} onChange={e => setDraft(previous => ({ ...previous, [key]: e.target.value }))} /> : <input value={draft[key]} required={required} maxLength={key === "name" || key === "category" ? 160 : 1000} aria-invalid={Boolean(invalid[key])} onChange={e => setDraft(previous => ({ ...previous, [key]: e.target.value }))} />}{invalid[key] && <small role="alert">{invalid[key]}</small>}</label>;
  }

return <form onSubmit={event => void create(event)}>
      <p className={styles["intro"]}>Conteúdo privado. Crie e volte ao catálogo para revisar e selecionar.</p>
      <fieldset className={styles["form"]} disabled={disabled || Boolean(pendingCreate.current)}>
        {field("name", "Nome", false, true)}{kind === "modification" ? <label>Classe *<select required value={draft.category} onChange={e => setDraft(previous => ({...previous,category:e.target.value,cost:({Menor:1,Maior:2,Excepcional:3} as Record<string,number>)[e.target.value] ?? null}))}><option value="">Escolher classe</option><option>Menor</option><option>Maior</option><option>Excepcional</option></select><output>Custo: {draft.cost === null ? "escolha a classe" : draft.cost + (draft.cost === 1 ? " Espaço" : " Espaços")}</output></label> : field("category", "Categoria / tipo")}
        {kind === "equipment" && <label>Peso (deixe vazio se desconhecido)<input type="number" min="0" max="1000000" step="any" value={draft.weight ?? ""} onChange={e => setDraft(previous => ({ ...previous, weight: e.target.value === "" ? null : Number(e.target.value) }))} /></label>}
        {kind === "equipment" && <label>Quantidade inicial<input type="number" min="0" max="2147483647" step="1" value={draft.default_quantity} onChange={e => setDraft(previous => ({ ...previous, default_quantity: Number(e.target.value) }))} /></label>}
        {kind === "training" && <label>Custo em PT (vazio se variável)<input type="number" min="0" step="1" value={draft.cost ?? ""} onChange={e => setDraft(previous => ({ ...previous, cost: e.target.value === "" ? null : Number(e.target.value) }))} /></label>}
        {kind === "ability" && <><label>Nível mínimo<input type="number" min="1" max="12" value={draft.minimum_level} onChange={e => setDraft(previous => ({ ...previous, minimum_level: Number(e.target.value) }))} /></label><label>Especialização<select value={draft.specialization ?? ""} onChange={e => setDraft(previous => ({ ...previous, specialization: (e.target.value || null) as IndividualidadesContentDefinition["specialization"] }))}><option value="">Sem restrição</option><option value="ofensiva">Ofensiva</option><option value="tatica">Tática</option><option value="suporte">Suporte</option></select></label></>}
        {field("description", kind === "equipment" ? "Função e propriedades" : kind === "variant" ? "Benefícios" : kind === "modification" ? "Efeito" : "Descrição / efeito", true, true)}
        {detailsByKind[kind].map(key => <label className={styles["full"]} key={key}>{detailLabels[key]}<textarea maxLength={4000} value={draft.details[key] ?? ""} onChange={e => setDraft(previous => ({ ...previous, details: { ...previous.details, [key]: e.target.value } }))} /></label>)}
        {kind !== "modification" && <><label className={styles["check"]}><input type="checkbox" checked={draft.repeatable} onChange={e => setDraft(previous => ({ ...previous, repeatable: e.target.checked }))} />Permite novas aquisições, respeitando os requisitos registrados</label>{field("requirements", "Pré-requisitos", true)}{field("reference", "Referência / registro")}
</>}
      </fieldset>
      {error && <p role="alert" className={styles["error"]}>{error}</p>}
      <footer className={styles["footer"]}><button type="button" disabled={disabled} onClick={onCancel}>← VOLTAR AO CATÁLOGO</button><button className={styles["primary"]} disabled={disabled}>{saving ? "CRIANDO…" : "CRIAR E VOLTAR"}</button></footer>
    </form>;
}
