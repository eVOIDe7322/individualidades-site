import { DescriptionText } from "./DescriptionText";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { useQuery } from "@tanstack/react-query";
import { individualidadesCatalogItemSchema, individualidadesContentDefinitionSchema, type IndividualidadesCatalogItem, type IndividualidadesContentDefinition, type IndividualidadesContentType, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import { getSupabaseClient } from "../../../authentication";
import styles from "./CatalogDialog.module.css";

export const catalogLabels: Record<IndividualidadesContentType, string> = { variant: "variante", personality: "personalidade", talent: "talento", ability: "habilidade", equipment: "equipamento", condition: "condição", training: "treinamento" };
const plurals: Record<IndividualidadesContentType, string> = { variant: "VARIANTES", personality: "PERSONALIDADES", talent: "TALENTOS", ability: "HABILIDADES", equipment: "EQUIPAMENTOS", condition: "CONDIÇÕES", training: "TREINAMENTOS" };
const detailLabels: Record<string, string> = { activation: "Ativação / gatilho", frequency: "Usos / frequência e recuperação", range: "Alcance / alvos", duration: "Duração", resource: "Custo / recurso", resistance: "Resistência / teste e CD", ending: "Término / remoção", severity: "Severidade", trait: "Traço", passives: "Passivas e penalidades", ability: "Habilidade vinculada", price: "Preço de referência", state: "Estado / uso / conservação", repetition: "Repetição / progressão" };
const detailsByKind: Record<IndividualidadesContentType, string[]> = {
  variant: [], personality: ["trait", "passives", "ability", "activation", "frequency", "range", "duration", "resource", "resistance"],
  talent: ["activation", "resource", "frequency", "range", "duration"], ability: ["activation", "resource", "frequency", "range", "duration", "resistance"],
  equipment: ["price", "state"], condition: ["severity", "resistance", "duration", "ending"], training: ["repetition"],
};
const emptyDefinition = (): IndividualidadesContentDefinition => ({ name: "", repeatable: false, default_quantity: 1, description: "", category: "", requirements: "", reference: "", minimum_level: 1, specialization: null, focus: null, weight: null, cost: null, details: {} });
const searchText = (text: string) => text.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLocaleLowerCase("pt-BR");

export function CatalogDialog({ kind, sheetId, userId, state, instanceId, busy, onClose, onSave }: { kind: IndividualidadesContentType; sheetId: string; userId: string; state: IndividualidadesEditableSheet; instanceId: string | null; busy: boolean; onClose: () => void; onSave: (change: IndividualidadesSheetChange) => Promise<boolean> }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const returnFocus = useRef(document.activeElement as HTMLElement | null);
  const search = useRef<HTMLInputElement>(null);
  const createTrigger = useRef<HTMLButtonElement>(null);
  const [query, setQuery] = useState("");
  const [origin, setOrigin] = useState("ALL");
  const [category, setCategory] = useState("");
  const [selected, setSelected] = useState<string | null>(null);
  const [creating, setCreating] = useState(false);
  const [draft, setDraft] = useState(emptyDefinition);
  const [customItems, setCustomItems] = useState<IndividualidadesCatalogItem[]>([]);
  const [error, setError] = useState("");
  const [invalid, setInvalid] = useState<Record<string, string>>({});
  const [saving, setSaving] = useState(false);
  const pendingCreate = useRef<{ id: string; definition: IndividualidadesContentDefinition } | null>(null);
  const [points, setPoints] = useState(0);
  const [source, setSource] = useState("");
  const [duration, setDuration] = useState("");
  const collection = useQuery({ queryKey: ["individualidades-catalog", userId, sheetId], queryFn: async () => {
    const response = await getSupabaseClient()!.rpc("read_individualidades_catalog", { sheet_id: sheetId });
    if (response.error || !Array.isArray(response.data)) throw new Error("Catálogo indisponível.");
    return response.data.map(item => individualidadesCatalogItemSchema.parse(item));
  }, retry: false, refetchInterval: 30000 });
  useEffect(() => { const element = dialog.current; element?.showModal(); return () => { element?.close(); queueMicrotask(() => returnFocus.current?.focus()); }; }, []);
  const items = [...(collection.data ?? []).filter(item => !customItems.some(custom => custom.id === item.id)), ...customItems].filter(item => item.content_type === kind);
  const options = items.filter(item => (origin === "ALL" || item.origin === origin) && (!category || item.definition.category === category) && searchText(item.definition.name + " " + item.definition.description).includes(searchText(query)));
  const item = items.find(option => option.id === selected);
  const definition = item?.definition;
  const disabled = busy || saving;
  function select(option: IndividualidadesCatalogItem) { setSelected(option.id); setPoints(option.definition.cost ?? 0); setError(""); }
  function back() { setCreating(false); setError(""); setInvalid({}); pendingCreate.current = null; requestAnimationFrame(() => createTrigger.current?.focus()); }
  async function create(event: FormEvent) {
    event.preventDefault();
    const parsed = individualidadesContentDefinitionSchema.safeParse({ ...draft, name: draft.name.trim(), category: draft.category || plurals[kind] });
    if (!parsed.success) { setInvalid(Object.fromEntries(parsed.error.issues.map(issue => [String(issue.path[0]), "Confira este campo."]))); return; }
    pendingCreate.current ??= { id: crypto.randomUUID(), definition: parsed.data };
    setSaving(true); setError(""); setInvalid({});
    try {
      const response = await getSupabaseClient()!.rpc("create_individualidades_content", { sheet_id: sheetId, command_id: pendingCreate.current.id, content_type: kind, definition: pendingCreate.current.definition });
      if (response.error) throw new Error();
      const created = individualidadesCatalogItemSchema.parse(response.data);
      setCustomItems(previous => [...previous.filter(option => option.id !== created.id), created]); select(created);
      setOrigin("ALL"); setCreating(false); pendingCreate.current = null;
      // Search and filters remain unchanged. A newly created option can be outside the current search.
      requestAnimationFrame(() => search.current?.focus());
    } catch { setError("Não foi possível confirmar a criação. Tente novamente para conferir o mesmo registro."); }
    finally { setSaving(false); }
  }
  async function confirm() {
    if (!item) return;
    if (await onSave({ catalog: { item_id: item.id, instance_id: instanceId ?? crypto.randomUUID(), points, source, duration } })) onClose();
    else setError("Não foi possível confirmar a seleção. Confira o estado de salvamento da ficha.");
  }
  function field(key: "name" | "description" | "category" | "requirements" | "reference", label: string, multiline = false, required = false) {
    return <label className={key === "description" || key === "requirements" || key === "reference" ? styles["full"] : ""}>{label}{required ? " *" : ""}{multiline ? <textarea value={draft[key]} required={required} maxLength={key === "description" ? 20000 : 4000} aria-invalid={Boolean(invalid[key])} onChange={e => setDraft(previous => ({ ...previous, [key]: e.target.value }))} /> : <input value={draft[key]} required={required} maxLength={key === "name" || key === "category" ? 160 : 1000} aria-invalid={Boolean(invalid[key])} onChange={e => setDraft(previous => ({ ...previous, [key]: e.target.value }))} />}{invalid[key] && <small role="alert">{invalid[key]}</small>}</label>;
  }
  return <dialog ref={dialog} data-mode={creating ? "create" : "select"} className={styles["dialog"]} aria-labelledby="catalog-title" onCancel={event => { event.preventDefault(); if (!disabled) { if (creating) back(); else onClose(); } }}>
    <header className={styles["header"]}><span>{creating ? "CRIAÇÃO PERSONALIZADA" : "CATÁLOGO"} / {plurals[kind]}</span><h2 id="catalog-title">{creating ? "CRIAR" : "SELECIONAR"} {catalogLabels[kind].toLocaleUpperCase("pt-BR")}</h2><button type="button" aria-label={creating ? "Voltar ao catálogo" : "Fechar catálogo"} disabled={disabled} onClick={creating ? back : onClose}>×</button></header>
    {creating ? <form onSubmit={event => void create(event)}>
      <p className={styles["intro"]}>Conteúdo privado. Crie e volte ao catálogo para revisar e selecionar.</p>
      <fieldset className={styles["form"]} disabled={disabled || Boolean(pendingCreate.current)}>
        {field("name", "Nome", false, true)}{field("category", "Categoria / tipo")}
        {kind === "equipment" && <label>Peso (deixe vazio se desconhecido)<input type="number" min="0" max="1000000" step="any" value={draft.weight ?? ""} onChange={e => setDraft(previous => ({ ...previous, weight: e.target.value === "" ? null : Number(e.target.value) }))} /></label>}
        {kind === "equipment" && <label>Quantidade inicial<input type="number" min="0" max="2147483647" step="1" value={draft.default_quantity} onChange={e => setDraft(previous => ({ ...previous, default_quantity: Number(e.target.value) }))} /></label>}
        {kind === "training" && <label>Custo em PT (vazio se variável)<input type="number" min="0" step="1" value={draft.cost ?? ""} onChange={e => setDraft(previous => ({ ...previous, cost: e.target.value === "" ? null : Number(e.target.value) }))} /></label>}
        {kind === "ability" && <><label>Nível mínimo<input type="number" min="1" max="12" value={draft.minimum_level} onChange={e => setDraft(previous => ({ ...previous, minimum_level: Number(e.target.value) }))} /></label><label>Especialização<select value={draft.specialization ?? ""} onChange={e => setDraft(previous => ({ ...previous, specialization: (e.target.value || null) as IndividualidadesContentDefinition["specialization"] }))}><option value="">Sem restrição</option><option value="ofensiva">Ofensiva</option><option value="tatica">Tática</option><option value="suporte">Suporte</option></select></label></>}
        {field("description", kind === "equipment" ? "Função e propriedades" : kind === "variant" ? "Benefícios" : "Descrição / efeito", true, true)}
        {detailsByKind[kind].map(key => <label className={styles["full"]} key={key}>{detailLabels[key]}<textarea maxLength={4000} value={draft.details[key] ?? ""} onChange={e => setDraft(previous => ({ ...previous, details: { ...previous.details, [key]: e.target.value } }))} /></label>)}
        <label className={styles["check"]}><input type="checkbox" checked={draft.repeatable} onChange={e => setDraft(previous => ({ ...previous, repeatable: e.target.checked }))} />Permite novas aquisições, respeitando os requisitos registrados</label>{field("requirements", "Pré-requisitos", true)}{field("reference", "Referência / registro")}
      </fieldset>
      {error && <p role="alert" className={styles["error"]}>{error}</p>}
      <footer className={styles["footer"]}><button type="button" disabled={disabled} onClick={back}>← VOLTAR AO CATÁLOGO</button><button className={styles["primary"]} disabled={disabled}>{saving ? "CRIANDO…" : "CRIAR E VOLTAR"}</button></footer>
    </form> : <>
      <div className={styles["searchArea"]}><label>BUSCAR POR NOME OU DESCRIÇÃO<input autoFocus ref={search} type="search" placeholder="Digite para buscar…" value={query} onChange={e => setQuery(e.target.value)} /></label><label>ORIGEM<select value={origin} onChange={e => setOrigin(e.target.value)}><option value="ALL">Livro e personalizados</option><option value="OFFICIAL">Do livro</option><option value="CUSTOM">Personalizados</option></select></label>
        <div className={styles["filters"]}>{[["ALL", "TODOS"], ["OFFICIAL", "DO LIVRO"], ["CUSTOM", "PERSONALIZADOS"]].map(([value, label]) => <button type="button" key={value} aria-pressed={origin === value} onClick={() => setOrigin(value!)}>{label}</button>)}</div><label aria-label="Categoria"><select aria-label="Categoria" value={category} onChange={e => setCategory(e.target.value)}><option value="">Todas · {options.length} opções</option>{[...new Set(items.map(option => option.definition.category))].sort().map(value => <option key={value}>{value}</option>)}</select></label>
      </div>
      <div className={styles["body"]}>
        <div className={styles["options"]} aria-label="Opções do catálogo">
          {collection.isPending && <p role="status">Carregando catálogo…</p>}
          {collection.isError && <p role="alert">Não foi possível carregar o catálogo. <button onClick={() => void collection.refetch()}>Tentar novamente</button></p>}
          {!collection.isPending && !collection.isError && !options.length && <div className={styles["empty"]}><h3>Nenhuma opção encontrada</h3><p>Altere a busca ou crie um personalizado.</p><button onClick={() => { setQuery(""); setOrigin("ALL"); setCategory(""); }}>Limpar filtros</button></div>}
          {options.map(option => <button type="button" key={option.id} className={styles["option"]} aria-pressed={option.id === selected} onClick={() => select(option)}><strong>{option.definition.name}</strong><small>{option.definition.category} · {option.origin === "OFFICIAL" ? "Livro" : "Personalizado"}</small><span aria-hidden="true">{option.id === selected ? "✓" : "›"}</span></button>)}
        </div>
        <section className={styles["preview"]} aria-label="Prévia da opção" aria-live="polite"><span className={styles["eyebrow"]}>PRÉVIA DA OPÇÃO</span>{definition ? <>
          <h3>{definition.name}</h3><p className={styles["description"]}><DescriptionText>{definition.description}</DescriptionText></p>
          {Object.entries(definition.details).filter(([, value]) => value).map(([key, value]) => <div key={key}><h4>{detailLabels[key]}</h4><p><DescriptionText>{value}</DescriptionText></p></div>)}
          <div className={styles["requirements"]}><h4>REQUISITOS E REGISTRO</h4>{definition.requirements && <p><DescriptionText>{definition.requirements}</DescriptionText></p>}{definition.specialization && <p>Especialização: {definition.specialization}{definition.focus ? ` · Enfoque: ${definition.focus}` : ""} · Nível {definition.minimum_level}</p>}
            {kind === "equipment" && <p>Peso: {definition.weight ?? "não informado"}. Quantidade, estado e notas podem ser ajustados no inventário. Sem débito automático de dinheiro.</p>}
            {kind === "training" && <label>PT a registrar nesta compra<input type="number" min="0" max="2147483647" step="1" value={points} onChange={e => setPoints(Number(e.target.value))} /><small>Saldo negativo permitido. Registre os benefícios manualmente.</small></label>}
            {kind === "condition" && <><label>Origem<input value={source} maxLength={1000} onChange={e => setSource(e.target.value)} /></label><label>Duração<input value={duration} maxLength={1000} onChange={e => setDuration(e.target.value)} /></label></>}
            
          </div><small>{definition.reference || "Personalizado · biblioteca privada"}{item?.origin === "OFFICIAL" ? " · atualização automática" : " · cópia independente na ficha"}</small>
          {!options.some(option => option.id === selected) && <p>A opção selecionada está fora dos filtros atuais.</p>}
        </> : <><h3>Selecione uma opção</h3><p>Veja a descrição e os requisitos antes de confirmar.</p></>}</section>
      </div>
      {error && <p role="alert" className={styles["error"]}>{error}</p>}
      <footer className={styles["footer"]}><button ref={createTrigger} type="button" disabled={disabled} onClick={() => { setCreating(true); setDraft({ ...emptyDefinition(), specialization: kind === "ability" ? state.values.specialization : null, focus: kind === "ability" ? state.values.focus : null }); setInvalid({}); setError(""); }}>+ CRIAR PERSONALIZADO</button><div><button type="button" disabled={disabled} onClick={onClose}>CANCELAR</button><button type="button" className={styles["primary"]} disabled={disabled || !item || !Number.isInteger(points) || points < 0} onClick={() => void confirm()}>{busy ? "SALVANDO…" : kind === "condition" ? "ADICIONAR" : kind === "training" ? "CONFIRMAR TREINAMENTO" : "SELECIONAR"}</button></div></footer>
    </>}
  </dialog>;
}
