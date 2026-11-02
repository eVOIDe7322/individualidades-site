import { useContext, useEffect, useRef, useState, type FormEvent } from "react";
import { useQuery } from "@tanstack/react-query";
import { createTechniqueConfiguration, individualidadesSheetChangeSchema, type IndividualidadesCatalogItem, type IndividualidadesEditableSheet, type IndividualidadesSheetChange, type TechniqueConstruction, type TechniqueModification } from "@individualidades/contracts/systems/individualidades";
import { calculateTechnique, techniqueArchetypes, modificationDiscount, qualityDiscountLimit, techniqueReadout, techniqueSpaces } from "@individualidades/domain/systems/individualidades";
import { DescriptionText, DescriptionValues } from "./DescriptionText";
import { contentCatalogQuery } from "./contentCatalog";
import { TemplateContentContext } from "./template-context";
import { modificationIntents, searchModificationText, simpleModificationName } from "./modificationIntents";
import { Pencil } from "./SheetControls";
import { ModificationHint, ModificationHintScope } from "./ModificationHint";
import { TechniqueEditorFields } from "./TechniqueEditorFields";
import { TechniqueSummary } from "./TechniqueSummary";
import { FormulaOverridesDialog } from "./FormulaOverridesDialog";
import { applyTechniqueFormulaOverrides, applyTechniqueSpaceFormulaOverrides, sheetFormulaVariables, sheetTechniqueContext } from "./formulaOverrides";
import { chooseTechniqueArchetype, initializeTechnique } from "./techniqueEditorState";
import shared from "./CatalogDialog.module.css";
import styles from "./TechniqueDialog.module.css";
import { ModalDialog } from "../../../../shared/ui/ModalDialog";

type Technique = IndividualidadesEditableSheet["techniques"][number];
const spaceLabel = (n: number) => `${n} ${n === 1 ? "Espaço" : "Espaços"}`;
type Mode = "editor" | "selector" | "configure" | "details" | "archetypes";
const emptyConfig = (): TechniqueModification["config"] => ({ forms: [], precision: null, effect: "", action: "", trigger: "", timing: "", duration: "", target: "" });
const emptyTechnique = (): Technique => ({ id: crypto.randomUUID(), name: "", description: "", grade: "", action: "", range: "", area: "", archetype: "", effect_attribute: "", targets: "", requirements: "", duration: "", closure: "", payment: "", cost: 0, recharge: "", trigger: "", timing: "", resistance: "", construction_review: "", construction: null, configuration: createTechniqueConfiguration() });
export function TechniqueDialog({ record, state, sheetId, userId, combat, busy, onClose: closeDialog, onSave, onRetry, onDirty, onClean }: {
  record?: Technique | undefined; state: IndividualidadesEditableSheet; sheetId: string; userId: string;
  combat: { attack: number | null; dc: number | null }; busy: boolean; onClose: () => void;
  onDirty?: () => void; onClean?: () => void;
  onSave: (change: IndividualidadesSheetChange) => Promise<boolean>; onRetry: () => Promise<boolean>;
}) {
  const heading = useRef<HTMLHeadingElement>(null);
  const addTrigger = useRef<HTMLButtonElement>(null);
  const [draft, setDraftValue] = useState<Technique>(() => record ? initializeTechnique(record) : emptyTechnique());
  const draftRef=useRef(draft);
  const [adapted,setAdapted]=useState(!record || Boolean(record.configuration));
  const [showProblems,setShowProblems]=useState(false);
  const modelDrafts=useRef(new Map<string,Technique>());
  function setDraft(update: (d: Technique) => Technique) { onDirty?.(); const previous=draftRef.current; const next=update(previous); if(JSON.stringify(next.configuration)!==JSON.stringify(previous.configuration))setAdapted(true); draftRef.current=next; setDraftValue(next); }
  function chooseModel(name:string){setAdapted(true);setDraft(d=>{modelDrafts.current.set(d.archetype??"",structuredClone(d));const previous=modelDrafts.current.get(name);return previous?{...previous,id:d.id,name:d.name,grade:d.grade,description:d.description,effect_attribute:d.effect_attribute,construction:d.construction}:chooseTechniqueArchetype(d,name);});setMode("editor");}
  function onClose() { onClean?.(); closeDialog(); }
  const [expandedIntent, setExpandedIntent] = useState<string | null>(null);
  const [mode, setModeValue] = useState<Mode>("editor"), [query, setQuery] = useState("");
  const [origin, setOrigin] = useState("ALL"), [group, setGroup] = useState<string | null>(null), [view, setView] = useState<"intentions" | "all">("intentions");
  const [active, setActive] = useState<string | null>(null), [detail, setDetail] = useState<IndividualidadesCatalogItem | null>(null);
  const [formulaDialog,setFormulaDialog]=useState(false);
  const [error, setError] = useState(""), [saveFailed, setSaveFailed] = useState(false), [retrying, setRetrying] = useState(false);
  const templateContext = useContext(TemplateContentContext);
  const catalog = useQuery({ ...contentCatalogQuery(sheetId, userId), ...(templateContext ? { enabled: false, initialData: templateContext.catalogItems } : {}) });
  const paneRef = useRef<HTMLElement>(null), fieldsRef = useRef<HTMLFieldSetElement>(null);
  const selectorScroll = useRef(0), editorScroll = useRef(0);

  function setMode(next: Mode) {
    if (mode === "selector") selectorScroll.current = paneRef.current?.scrollTop ?? 0;
    if (mode === "editor") editorScroll.current = fieldsRef.current?.parentElement?.scrollTop ?? 0;
    setModeValue(next);
  }
  const values = useContext(DescriptionValues)!;
  const locked = busy;
  const construction: TechniqueConstruction = draft.construction ?? { version: 1, extras: [], modifications: [] };
  const selected = construction.modifications.find(m => m.id === active);
  const instinctive = draft.grade === "G0";
  const rawBudget = techniqueSpaces(draft.grade, construction, state.qualities);
  const formulaVariables = sheetFormulaVariables(state, values.PROF, values.NVL);
  const budget = applyTechniqueSpaceFormulaOverrides(state, draft.id, rawBudget, formulaVariables, construction.extras.reduce((n,item)=>n+item.spaces,0),construction.modifications.reduce((n,item)=>n+modificationDiscount(item,state.qualities),0));
  const computedRaw=calculateTechnique({...draft,construction},sheetTechniqueContext(state,formulaVariables,combat));
  const computed=applyTechniqueFormulaOverrides(state,draft.id,computedRaw,formulaVariables);
  const legacyReadout=techniqueReadout({...draft,construction},values,combat);
  const calculation=adapted?computed:{...computed,range:legacyReadout.range,area:legacyReadout.area,action:legacyReadout.action,duration:legacyReadout.duration,additional:[],modes:computed.modes.map(m=>({...m,benefit:null,quantity:null,cost:m.id==="basic"?draft.cost:null,calculation:"Registro manual preservado."}))};
  const readout=adapted?{...legacyReadout,range:calculation.range??"",area:calculation.area,attack:calculation.attack,dc:calculation.dc,pending:calculation.problems.find(p=>p.field==="range_mode")?.message??null}:legacyReadout;
  const all = (catalog.data ?? []).filter(i => i.content_type === "modification");
  const items = all.filter(i => (origin === "ALL" || i.origin === origin) && searchModificationText([i.definition.name, simpleModificationName(i.definition.name), i.definition.description].join(" ")).includes(searchModificationText(query)));
  const showItems = Boolean(view === "all" || query.trim() || origin === "CUSTOM" || group);
  const ungrouped = items.filter(item => item.origin === "OFFICIAL" && !modificationIntents.some(intent => (intent.names as readonly string[]).includes(item.definition.name)));
  const visibleItems = group && !query.trim() ? items.filter(i => (modificationIntents.find(g => g.name === group)?.names as readonly string[] | undefined)?.includes(i.definition.name)) : items;
  useEffect(() => { heading.current?.focus({preventScroll:true}); if (mode === "selector" && paneRef.current) paneRef.current.scrollTop = selectorScroll.current; if (mode === "editor" && fieldsRef.current?.parentElement) fieldsRef.current.parentElement.scrollTop = editorScroll.current; }, [mode]);
  function toEditor() { setMode("editor"); requestAnimationFrame(() => addTrigger.current?.focus()); }
  function back() { if (locked) return; if (mode === "editor") onClose(); else if (mode === "selector" || mode === "archetypes") toEditor(); else setMode("selector"); }
  function setConstruction(update: (c: TechniqueConstruction) => TechniqueConstruction) { setDraft(d => ({ ...d, construction: update(d.construction ?? { version: 1, extras: [], modifications: [] }), configuration:d.configuration?{...d.configuration,review_fields:d.configuration.review_fields.filter(f=>f!=="modifications")}:null })); }
  function updateModification(id: string, patch: Partial<TechniqueModification>) { setConstruction(c => ({ ...c, modifications: c.modifications.map(m => m.id === id ? { ...m, ...patch } : m) })); }
  function configure(key: keyof TechniqueModification["config"], value: string | string[]) { if (selected) updateModification(selected.id, { config: { ...selected.config, [key]: value } }); }
  function choose(item: IndividualidadesCatalogItem) {
    const prior = construction.modifications.find(m => item.origin === "OFFICIAL" && m.catalog_id === item.id);
    if (prior) { setActive(prior.id); setMode("configure"); return; }
    const m: TechniqueModification = { id: crypto.randomUUID(), catalog_id: item.origin === "OFFICIAL" ? item.id : null, origin: item.origin, version: item.version, name: item.definition.name, description: item.definition.description, category: item.definition.category as TechniqueModification["category"], cost: item.definition.cost!, quality_id: null, discount: 0, quality_reason: "", config: { ...emptyConfig(), duration: item.origin === "OFFICIAL" && item.definition.name === "Duração curta" ? "1 minuto" : item.origin === "OFFICIAL" && item.definition.name === "Duração significativa" ? "3 rodadas" : "" } };
    setConstruction(c => ({ ...c, modifications: [...c.modifications, m] })); setActive(m.id); setMode("configure"); setError("");
  }
  function remove(id: string) { setConstruction(c => ({ ...c, modifications: c.modifications.filter(m => m.id !== id) })); if (active === id) { setActive(null); if (mode === "configure") setMode("selector"); } }
  async function retrySave() {
    if (retrying) return;
    setRetrying(true);
    setSaveFailed(false);
    setError("");
    try {
      if (await onRetry()) onClose();
      else {
        setSaveFailed(true);
        setError("NÃ£o foi possÃ­vel confirmar a gravaÃ§Ã£o. Seu rascunho foi preservado.");
      }
    } finally {
      setRetrying(false);
    }
  }
  async function submit(event: FormEvent) {
    event.preventDefault();
    setShowProblems(true);
    if(adapted && calculation.problems.length){setError("Revise as pendências indicadas junto aos campos.");setMode("editor");return;}
    if (instinctive && (construction.modifications.length || construction.extras.length)) { setError("A Manifestação Instintiva não recebe construção de Modificações. Remova as escolhas e a capacidade extra ou selecione um Grau G1–G5."); return; }
    const incomplete = construction.modifications.find(m => m.origin === "OFFICIAL" && (m.name === "Área" && m.config.forms.length !== 2 || m.name === "Precisão" && !m.config.precision));
    if (incomplete) { setActive(incomplete.id); setMode("configure"); setError(incomplete.name === "Área" ? "Escolha duas formas para a área." : "Escolha Ataque ou CD para Precisão."); return; }
    if (budget.total === null && (construction.modifications.length || construction.extras.length)) { setError("Selecione um Grau G1–G5 para calcular os Espaços da construção."); return; }
    const parsed = individualidadesSheetChangeSchema.safeParse({ collection: "techniques", record: { ...draft, configuration:adapted?draft.configuration:record?.configuration??null, cost:adapted&&computedRaw.modes[0]?.cost!==null?computedRaw.modes[0]?.cost??draft.cost:draft.cost, construction: instinctive ? null : draft.construction, name: draft.name.trim() } });
    if (!parsed.success || (budget.free !== null && budget.free < 0)) { setError(budget.free !== null && budget.free < 0 ? "As Modificações excedem a capacidade. Revise as escolhas ou a origem da capacidade extra." : "Confira os campos da Técnica e os descontos registrados."); return; }
    setError(""); if (await onSave(parsed.data)) onClose(); else { setSaveFailed(true); setError("Não foi possível confirmar a gravação. Seu rascunho foi preservado."); }
  }
  function field(key: keyof Technique, label: string, type: "text" | "number" | "textarea" = "text", required = false) {
    return <label key={key} className={styles["field"]}>{label}{required ? " *" : ""}<span className={styles["pencil"]}><Pencil /></span>{type === "textarea" ? <textarea value={String(draft[key] ?? "")} maxLength={20000} onChange={e => setDraft(d => ({ ...d, [key]: e.target.value }))} required={required} /> : <input type={type} min={type === "number" ? 0 : undefined} step="1" maxLength={key === "name" ? 160 : 1000} value={String(draft[key] ?? "")} onChange={e => setDraft(d => ({ ...d, [key]: type === "number" ? Number(e.target.value) : e.target.value }))} required={required} />}</label>;
  }
  function configField(key: "effect" | "action" | "trigger" | "timing" | "duration" | "target", label: string, multiline = false) {
    if (!selected) return null;
    return <label>{label}{multiline ? <textarea value={selected.config[key]} maxLength={4000} onChange={e => configure(key, e.target.value)} /> : <input value={selected.config[key]} maxLength={1000} onChange={e => configure(key, e.target.value)} />}</label>;
  }
  function selectedList(){return <>{construction.modifications.length ? <ul className={styles["selected"]}>{construction.modifications.map(m => <li key={m.id}><ModificationHint name={simpleModificationName(m.name)} cost={spaceLabel(m.cost - modificationDiscount(m, state.qualities))} description={m.description} reference={m.origin === "OFFICIAL" ? all.find(i => i.id === m.catalog_id)?.definition.reference : "Personalizado"}>{hintId => <button type="button" aria-describedby={hintId} className={styles["selectedName"]} onClick={() => { setActive(m.id); setMode("configure"); }} disabled={locked}>{simpleModificationName(m.name)}</button>}</ModificationHint><small>{spaceLabel(m.cost - modificationDiscount(m, state.qualities))}</small>{m.config.forms.length > 0 && <p>{m.config.forms.join(" + ")}</p>}<button type="button" className={styles["link"]} aria-label={`Remover ${simpleModificationName(m.name)}`} onClick={() => remove(m.id)} disabled={locked}>Remover</button></li>)}</ul> : <><h4>Nenhuma modificação</h4><p>{instinctive ? "Usos diretos e naturais da Individualidade." : "Personalize o efeito da Técnica."}</p></>}</>;}
  function summary(){return <TechniqueSummary draft={draft} state={state} calculation={calculation} spaceBudget={budget}>{mode!=="editor"&&selectedList()}</TechniqueSummary>;}
  function option(item: IndividualidadesCatalogItem) { const label = view === "all" ? item.definition.name : simpleModificationName(item.definition.name); return <div className={styles["option"]} key={item.id}><ModificationHint name={label} cost={spaceLabel(item.definition.cost!)} description={item.definition.description} reference={item.definition.reference || "Personalizado"}>{hintId => <button type="button" aria-describedby={hintId} className={styles["choose"]} onClick={() => choose(item)} disabled={locked}><strong>{label}</strong><span>{spaceLabel(item.definition.cost!)}</span><small>{item.definition.description.split(/[.;]/)[0]?.slice(0, 110)}.</small><b aria-hidden="true">{construction.modifications.some(m => m.catalog_id === item.id) ? "✓" : "›"}</b></button>}</ModificationHint><button type="button" className={styles["detailsButton"]} aria-label={`Ver detalhes de ${label}`} onClick={() => { setDetail(item); setMode("details"); }}>Ver detalhes</button></div>; }
  return <ModificationHintScope><ModalDialog size="editor" labelledBy="technique-title" className={`${shared["dialog"]} ${styles["dialog"]}`} dismissible={!locked} onRequestClose={back}>
    <header className={`${shared["header"]} ${styles["header"]}`}><span>INDIVIDUALIDADES / {draft.name || "NOVA TÉCNICA"}</span><h2 ref={heading} tabIndex={-1} id="technique-title">{mode === "archetypes" ? "Selecionar Arquétipo" : mode === "editor" ? record ? "Editar Técnica" : "Criar Técnica" : mode === "selector" ? "Adicionar Modificação" : mode === "details" ? "Detalhes da Modificação" : "Ajustar Modificação"}</h2><button type="button" aria-label={mode === "editor" ? "Fechar" : "Voltar"} onClick={back} disabled={locked}>×</button></header>
    {formulaDialog&&<FormulaOverridesDialog state={state} busy={locked} onClose={()=>setFormulaDialog(false)} onSave={onSave}/>}
    {mode==="editor" ? <form className={styles["editorForm"]} onSubmit={event=>void submit(event)}><div className={styles["editorBody"]}><fieldset ref={fieldsRef} className={styles["fields"]} disabled={locked}><TechniqueEditorFields draft={draft} state={state} calculation={calculation} setDraft={setDraft} setConstruction={setConstruction} onArchetypes={()=>setMode("archetypes")} onAdd={()=>setMode("selector")} onFormulaOverrides={()=>setFormulaDialog(true)} addRef={addTrigger} selectedList={selectedList()} showProblems={showProblems} /></fieldset>{summary()}</div><footer className={shared["footer"]}><button type="button" disabled={locked} onClick={onClose}>Cancelar</button><button type="submit" className={shared["primary"]} disabled={locked || (instinctive && (construction.modifications.length > 0 || construction.extras.length > 0))}>{busy?"Salvando…":"Salvar Técnica"}</button></footer></form>
      : mode==="archetypes" ? <div className={styles["selectorBody"]}><section className={styles["pane"]}><h3>Escolha o funcionamento da Técnica</h3><div className={styles["archetypeOptions"]}>{techniqueArchetypes.map(archetype=><section key={archetype.id}><button type="button" className={styles["choose"]} onClick={()=>chooseModel(archetype.name)}><strong>{archetype.name}</strong><small>{archetype.summary}</small><b aria-hidden="true">›</b></button><details><summary>Ver regra</summary><p>{archetype.rule}</p></details></section>)}</div></section>{summary()}</div>
      : mode==="details" && detail ? <div className={styles["selectorBody"]}><section className={styles["pane"]}><h3>{detail.definition.name}</h3><p><DescriptionText>{detail.definition.description}</DescriptionText></p><small>{detail.definition.reference || "Sem referência adicional."}</small><button type="button" className={shared["primary"]} onClick={() => choose(detail)}>Escolher Modificação</button></section>{summary()}</div>
      : mode==="configure" && selected ? <div className={styles["selectorBody"]}><div className={styles["summary"]}>{summary()}</div><section ref={paneRef} className={styles["pane"]}><form><fieldset className={styles["configuration"]}>
        {selected.origin === "OFFICIAL" && selected.name === "Área" ? <>{adapted?<p className={styles["hint"]}>Dimensões calculadas pelo atributo escolhido, sem ampliar o alcance até o centro.</p>:<p className={styles["hint"]}>Dimensões manuais preservadas.</p>}<h4>FORMAS DE APLICAÇÃO</h4><p>Escolha duas formas compatíveis.</p><div className={styles["row"]}>{["Raio", "Linha", "Cone"].map(shape => <button type="button" className={styles["button"]} aria-pressed={selected.config.forms.includes(shape as "Raio" | "Linha" | "Cone")} key={shape} onClick={() => configure("forms", selected.config.forms.includes(shape as "Raio" | "Linha" | "Cone") ? selected.config.forms.filter(f => f !== shape) : [...selected.config.forms.slice(-(selected.config.forms.length === 2 ? 1 : 2)), shape])}>{selected.config.forms.includes(shape as "Raio" | "Linha" | "Cone") ? "✓ " : ""}{shape}</button>)}</div>{adapted?<p>Área final: <strong>{calculation.area||"Pendente"}</strong></p>:field("area", "Dimensões da área (registro manual)")}</> : selected.origin === "OFFICIAL" && selected.name === "Grande área" ? <>{adapted&&calculation.usesArea?<p>Área final: <strong>{calculation.area||"Pendente"}</strong> · alcance até centro: {calculation.range||"Pendente"}</p>:<><p className={styles["hint"]}>Registre a dimensão final com sua origem.</p>{configField("effect", "Área final (forma e dimensão)")}</>}</> : selected.origin === "OFFICIAL" && selected.name === "Precisão" ? <><h4>APLICAR À TÉCNICA</h4><div className={styles["row"]}>{([ ["attack", "Ataque +2"], ["dc", "CD +1"] ] as const).map(([value,label]) => <button type="button" key={value} className={styles["button"]} aria-pressed={selected.config.precision === value} onClick={() => configure("precision", value)}>{label}</button>)}</div><p>Ataque: {readout.attack === null ? "Definir na Individualidade" : `1d20 ${readout.attack >= 0 ? "+" : ""}${readout.attack}`} · CD: {readout.dc ?? "Definir na Individualidade"}</p></> : selected.origin === "OFFICIAL" && selected.name === "Alcance ampliado" ? <><p>Alcance final: <strong><DescriptionText>{readout.range || "—"}</DescriptionText></strong></p>{!adapted||draft.configuration?.range_mode==="manual"?field("range", "Alcance original até alvo / centro"):<p>A referência vem da forma de alcance e do atributo selecionados.</p>}{readout.pending && <p role="status">{readout.pending}</p>}</> : <>
          {selected.origin === "OFFICIAL" && ["Duração curta", "Duração significativa"].includes(selected.name) && configField("duration", "Duração aplicada")}
          {selected.origin === "OFFICIAL" && ["Reação", "Automática", "Reação Repetível"].includes(selected.name) && <>{configField("trigger", "Gatilho")}{configField("timing", "Momento e frequência")}</>}
          {selected.origin === "OFFICIAL" && selected.name === "Ação Independente" && configField("action", "Ação da manifestação")}
          {selected.origin === "OFFICIAL" && ["Alvo adicional limitado", "Proteção de aliado", "Controle amplo"].includes(selected.name) && configField("target", "Alvos afetados")}
          {adapted&&selected.origin==="OFFICIAL"&&["Potência aumentada","Rajada","Perfuração","Mobilidade adicional","Empurrão pequeno","Movimento breve","Proteção de aliado","Alvo adicional limitado"].includes(selected.name)?<><p>Resultado: {calculation.modes[0]?.benefit||"Pendente"}</p>{calculation.additional.map(a=><p key={a.name}>{a.name}: {a.value}</p>)}</>:!["Ação Bônus", "Reação", "Automática"].includes(selected.name) && <><p className={styles["hint"]}>O cálculo do efeito de {selected.name} não está automatizado. Registre o resultado e os parâmetros aplicáveis.</p>{configField("effect", "Efeito / configuração registrada", true)}</>}
        </>}
        <details><summary>Qualidade e desconto</summary><label>Qualidade relacionada<select value={selected.quality_id ?? ""} onChange={e => updateModification(selected.id, { quality_id: e.target.value || null, discount: 0 })}><option value="">Sem desconto</option>{state.qualities.map(q => <option key={q.id} value={q.id}>{q.name} · {q.grade}</option>)}</select></label>{selected.quality_id && <><label>Relação com a Qualidade<input value={selected.quality_reason} maxLength={1000} onChange={e => updateModification(selected.id, { quality_reason: e.target.value })} /></label><label>Redução em Espaços<select value={selected.discount} onChange={e => updateModification(selected.id, { discount: Number(e.target.value) })}>{Array.from({ length: 1 + (["Automática", "Ação Independente"].includes(selected.name) && selected.origin === "OFFICIAL" ? 0 : Math.min(selected.cost, qualityDiscountLimit(state.qualities.find(q => q.id === selected.quality_id)?.grade ?? ""))) }, (_,n) => <option key={n}>{n}</option>)}</select></label></>}</details></fieldset></form></section></div> : <div className={styles["selectorBody"]}><div className={styles["summary"]}>{summary()}</div><section ref={paneRef} className={styles["pane"]}><div className={styles["searchRow"]}><label className={styles["search"]}><span className={styles["srOnly"]}>Buscar Modificação</span><input type="search" value={query} onChange={e => setQuery(e.target.value)} placeholder="Buscar uma modificação…" /></label><label><span className={styles["srOnly"]}>Origem</span><select value={origin} onChange={e => setOrigin(e.target.value)}><option value="ALL">Livro e personalizados</option><option value="OFFICIAL">Do livro</option><option value="CUSTOM">Personalizados</option></select></label></div><div className={styles["catalogViews"]} role="group" aria-label="Visualização das Modificações"><button type="button" aria-pressed={view === "intentions"} onClick={() => { setView("intentions"); setGroup(null); }}>Por intenção</button><button type="button" aria-pressed={view === "all"} onClick={() => { setView("all"); setGroup(null); }}>Lista completa</button><span>{all.filter(item => item.origin === "OFFICIAL").length} do livro · {all.filter(item => item.origin === "CUSTOM").length} personalizadas</span></div><h3>{group || (view === "all" ? "Todas as Modificações" : "O que você quer mudar?")}</h3>{group && <button type="button" className={styles["link"]} onClick={() => setGroup(null)}>← Todas as intenções</button>}
        {catalog.isPending && <p role="status">Carregando Modificações…</p>}{catalog.isError && <p role="alert">Catálogo indisponível. <button type="button" onClick={() => void catalog.refetch()}>Tentar novamente</button></p>}
        {showItems ? visibleItems.length ? visibleItems.map(option) : <p>Nenhuma Modificação encontrada.</p> : <>{modificationIntents.map(intent => { const choices = items.filter(i => i.origin === "OFFICIAL" && (intent.names as readonly string[]).includes(i.definition.name)); if (!choices.length) return null; const costs = choices.map(i => i.definition.cost!); const min = Math.min(...costs), max = Math.max(...costs); return <div className={styles["option"]} key={intent.name}><ModificationHint name={intent.name} cost={min === max ? spaceLabel(min) : `${min}–${max} Espaços`} description={choices.length === 1 ? choices[0]!.definition.description : `${intent.summary}\n\n${choices.map(i => `${i.definition.name} · ${spaceLabel(i.definition.cost!)}`).join("\n")}`} reference={choices.length === 1 ? choices[0]!.definition.reference : "Escolha uma opção para consultar a regra específica."}>{hintId => <button type="button" aria-describedby={hintId} className={styles["choose"]} onClick={() => choices.length === 1 ? choose(choices[0]!) : setGroup(intent.name)} disabled={locked}><strong>{intent.name}</strong><span>{min === max ? spaceLabel(min) : `${min}–${max} Espaços`}</span><small>{intent.summary}</small><b aria-hidden="true">›</b></button>}</ModificationHint><button type="button" className={styles["detailsButton"]} aria-label={`Ver detalhes de ${intent.name}`} aria-expanded={expandedIntent === intent.name} onClick={() => { if (choices.length === 1) { setDetail(choices[0]!); setMode("details"); } else setExpandedIntent(current => current === intent.name ? null : intent.name); }}>Ver detalhes</button>{choices.length > 1 && expandedIntent === intent.name && <div className={styles["rule"]}>{choices.map(item => <section key={item.id}><h4>{item.definition.name} · {spaceLabel(item.definition.cost!)}</h4><DescriptionText>{item.definition.description}</DescriptionText><small>{item.definition.reference}</small></section>)}</div>}</div>; })}{ungrouped.length > 0 && <section><h4>Outras Modificações do livro</h4>{ungrouped.map(option)}</section>}{items.some(i => i.origin === "CUSTOM") && <details><summary>Minhas Modificações personalizadas</summary>{items.filter(i => i.origin === "CUSTOM").map(option)}</details>}</>}
      </section></div>}{error && <p role="alert" className={styles["error"]}>{error}{saveFailed && <button type="button" disabled={retrying} onClick={() => void retrySave()}>Tentar novamente</button>}</p>}{mode !== "editor" && <footer className={shared["footer"]}><button type="button" className={shared["primary"]} disabled={locked} onClick={toEditor}>Voltar à Técnica</button></footer>}
  </ModalDialog></ModificationHintScope>;
}
