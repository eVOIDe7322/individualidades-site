import { DescriptionText } from "./DescriptionText";
import { useContext, useRef, useState } from "react";
import { TemplateContentContext } from "./template-context";
import { useQuery } from "@tanstack/react-query";
import { type IndividualidadesCatalogItem, type IndividualidadesContentType, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import { contentCatalogQuery } from "./contentCatalog";
import styles from "./CatalogDialog.module.css";
import { ModalDialog } from "../../../../shared/ui/ModalDialog";
import { individualidadesImproveAttributeTrainingId } from "@individualidades/domain/systems/individualidades";

import {CustomContentForm,catalogLabels,plurals,detailLabels} from "./CustomContentForm";
export {catalogLabels} from "./CustomContentForm";
const searchText = (text: string) => text.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLocaleLowerCase("pt-BR");
const attributeOptions = [["strength","Força"],["speed","Velocidade"],["intelligence","Inteligência"],["charisma","Carisma"],["constitution","Constituição"],["technique","Técnica"],["power","Poder"]] as const;

export function CatalogDialog({ kind, sheetId, userId, state, instanceId, busy, onClose, onSave }: { kind: IndividualidadesContentType; sheetId: string; userId: string; state: IndividualidadesEditableSheet; instanceId: string | null; busy: boolean; onClose: () => void; onSave: (change: IndividualidadesSheetChange) => Promise<boolean> }) {
  const search = useRef<HTMLInputElement>(null);
  const createTrigger = useRef<HTMLButtonElement>(null);
  const [query, setQuery] = useState("");
  const [origin, setOrigin] = useState("ALL");
  const [category, setCategory] = useState("");
  const [selected, setSelected] = useState<string | null>(null);
  const [creating, setCreating] = useState(false);
  const [customItems, setCustomItems] = useState<IndividualidadesCatalogItem[]>([]);
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);
  const [points, setPoints] = useState(0);
  const [source, setSource] = useState("");
  const [duration, setDuration] = useState("");
  const [attributeIncrease, setAttributeIncrease] = useState("");
  const templateContext = useContext(TemplateContentContext);
  const collection = useQuery({ ...contentCatalogQuery(sheetId,userId), ...(templateContext ? { enabled: false, initialData: templateContext.catalogItems } : {}) });
  const items = [...(collection.data ?? []).filter(item => !customItems.some(custom => custom.id === item.id)), ...customItems].filter(item => item.content_type === kind);
  const options = items.filter(item => (origin === "ALL" || item.origin === origin) && (!category || item.definition.category === category) && searchText(item.definition.name + " " + item.definition.description).includes(searchText(query)));
  const item = items.find(option => option.id === selected);
  const definition = item?.definition;
  const disabled = busy || saving;
  function select(option: IndividualidadesCatalogItem) { setSelected(option.id); setPoints(option.definition.cost ?? 0); setAttributeIncrease(""); setError(""); }
  function back() { setCreating(false); setError(""); requestAnimationFrame(() => createTrigger.current?.focus()); }
  async function confirm() {
    if (!item) return;
    if (await onSave({ catalog: { item_id: item.id, instance_id: instanceId ?? crypto.randomUUID(), points, source, duration, ...(item.id === individualidadesImproveAttributeTrainingId ? { attribute_increase: attributeIncrease as typeof attributeOptions[number][0] } : {}) } })) onClose();
    else setError("Não foi possível confirmar a seleção. Confira o estado de salvamento da ficha.");
  }
  return <ModalDialog size="large" mode={creating ? "create" : "select"} className={styles["dialog"]} labelledBy="catalog-title" dismissible={!disabled} onRequestClose={() => { if (creating) back(); else onClose(); }}>
    <header className={styles["header"]}><span>{creating ? "CRIAÇÃO PERSONALIZADA" : "CATÁLOGO"} / {plurals[kind]}</span><h2 id="catalog-title">{creating ? "CRIAR" : "SELECIONAR"} {catalogLabels[kind].toLocaleUpperCase("pt-BR")}</h2><button type="button" aria-label={creating ? "Voltar ao catálogo" : "Fechar catálogo"} disabled={disabled} onClick={creating ? back : onClose}>×</button></header>
    {creating ? <CustomContentForm kind={kind} sheetId={sheetId} busy={busy} onPending={setSaving} initialCombat={{specialization:state.values.specialization,focus:state.values.focus}} onCancel={back} onCreated={created=>{setCustomItems(previous=>[...previous.filter(option=>option.id!==created.id),created]);select(created);setOrigin("ALL");setCreating(false);requestAnimationFrame(()=>search.current?.focus());}} /> : <>
      <div className={styles["searchArea"]}><label>BUSCAR POR NOME OU DESCRIÇÃO<input autoFocus ref={search} type="search" placeholder="Digite para buscar…" value={query} onChange={e => setQuery(e.target.value)} /></label><label>ORIGEM<select value={origin} onChange={e => setOrigin(e.target.value)}><option value="ALL">{templateContext ? "Do livro" : "Livro e personalizados"}</option><option value="OFFICIAL">Do livro</option>{!templateContext && <option value="CUSTOM">Personalizados</option>}</select></label>
        <div className={styles["filters"]}>{[["ALL", "TODOS"], ["OFFICIAL", "DO LIVRO"], ["CUSTOM", "PERSONALIZADOS"]].filter(([value]) => !templateContext || value !== "CUSTOM").map(([value, label]) => <button type="button" key={value} aria-pressed={origin === value} onClick={() => setOrigin(value!)}>{label}</button>)}</div><label aria-label="Categoria"><select aria-label="Categoria" value={category} onChange={e => setCategory(e.target.value)}><option value="">Todas · {options.length} opções</option>{[...new Set(items.map(option => option.definition.category))].sort().map(value => <option key={value}>{value}</option>)}</select></label>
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
            {kind === "training" && <label>PT gastos nesta compra<input type="number" min="0" max="2147483647" step="1" value={points} onChange={e => setPoints(Number(e.target.value))} /><small>O total de PT é registrado manualmente.</small></label>}
            {kind === "training" && item?.origin === "OFFICIAL" && item.id === individualidadesImproveAttributeTrainingId && <label>Atributo que recebe +1<select value={attributeIncrease} onChange={e => setAttributeIncrease(e.target.value)}><option value="">Selecionar atributo…</option>{attributeOptions.map(([value,label]) => <option key={value} value={value}>{label}</option>)}</select><small>O bônus será aplicado automaticamente aos cálculos da ficha.</small></label>}
            {kind === "condition" && <><label>Origem<input value={source} maxLength={1000} onChange={e => setSource(e.target.value)} /></label><label>Duração<input value={duration} maxLength={1000} onChange={e => setDuration(e.target.value)} /></label></>}
            
          </div><small>{definition.reference || "Personalizado · biblioteca privada"}{item?.origin === "OFFICIAL" ? " · atualização automática" : " · cópia independente na ficha"}</small>
          {!options.some(option => option.id === selected) && <p>A opção selecionada está fora dos filtros atuais.</p>}
        </> : <><h3>Selecione uma opção</h3><p>Veja a descrição e os requisitos antes de confirmar.</p></>}</section>
      </div>
      {error && <p role="alert" className={styles["error"]}>{error}</p>}
      <footer className={styles["footer"]}>{!templateContext && <button ref={createTrigger} type="button" disabled={disabled} onClick={() => { setCreating(true); setError(""); }}>+ CRIAR PERSONALIZADO</button>}<div><button type="button" disabled={disabled} onClick={onClose}>CANCELAR</button><button type="button" className={styles["primary"]} disabled={disabled || !item || !Number.isInteger(points) || points < 0 || (item.id === individualidadesImproveAttributeTrainingId && !attributeIncrease)} onClick={() => void confirm()}>{busy ? "SALVANDO…" : kind === "condition" ? "ADICIONAR" : kind === "training" ? "CONFIRMAR TREINAMENTO" : "SELECIONAR"}</button></div></footer>
    </>}
  </ModalDialog>;
}
