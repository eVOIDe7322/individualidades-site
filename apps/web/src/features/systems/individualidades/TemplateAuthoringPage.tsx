import { useMemo, useRef, useState } from "react";
import { Link, useNavigate, useParams, useSearchParams } from "react-router";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { individualidadesTemplateDefinitionSchema, individualidadesSheetChangeSchema, type IndividualidadesTemplateDefinition, type IndividualidadesCatalogItem, type IndividualidadesOfficialAbility } from "@individualidades/contracts/systems/individualidades";
import { individualidadesSkills, progressionFromExperience, individualityCombat, individualidadesTrainingAttributeBonuses } from "@individualidades/domain/systems/individualidades";
import { listManagedTemplates, listTemplateVersions, publishTemplateDraft } from "../../templates";
import { DriveShell, type WorkspaceIdentity } from "../../../shared/ui/DriveShell";
import { ModalDialog } from "../../../shared/ui/ModalDialog";
import { useUnsavedChangesGuard } from "../../../shared/ui/useUnsavedChangesGuard";
import { readDraft, readTemplateCatalog, readTemplateHistory, readTemplateRevision, restoreTemplateRevision, saveDraft, TemplateOperationError } from "./template-authoring-api";
import { changeTemplate, templatePreview } from "./template-authoring-model";
import { IndividualidadesSheet, individualidadesSheetPages } from "./sheet";
import { RecordDialog, recordForms, type Collection } from "./sheet";
import { TechniqueDialog } from "./sheet";
import { CatalogDialog } from "./sheet";
import { CombatChoiceDialog } from "./sheet";
import { DamageTypeSelectorDialog } from "./sheet";
import { DescriptionValues } from "./sheet";
import { TemplateContentContext } from "./sheet";
import styles from "./TemplateAuthoringPage.module.css";

const attributes = [["strength", "Força", "FOR"], ["speed", "Velocidade", "VEL"], ["intelligence", "Inteligência", "INT"], ["charisma", "Carisma", "CAR"], ["constitution", "Constituição", "CON"], ["technique", "Técnica", "TEC"], ["power", "Poder", "POD"]] as const;
const texts = [["campaign", "Campanha"], ["concept", "Conceito da Individualidade"], ["limits", "Limites"], ["source", "Fonte"], ["recovery", "Recuperação"], ["conversion", "Conversão"], ["personality_relationship", "Relação com a personalidade"]] as const;
const bonuses = [["individuality_maximum", "PI máximo base"], ["attack_bonus", "Bônus de ataque"], ["dc_bonus", "Bônus de CD"], ["bonus_passive_defense", "Bônus de defesa passiva"], ["bonus_movement", "Bônus de deslocamento"], ["bonus_dodge", "Bônus de esquiva"], ["bonus_block", "Bônus de bloqueio"], ["bonus_health", "Bônus de PV"], ["bonus_stamina", "Bônus de PE"]] as const;
const collectionGroups = [
  { collection: "qualities", key: "qualities", label: "Qualidades" }, { collection: "defects", key: "defects", label: "Defeitos" },
  { collection: "talents", key: "talents", label: "Talentos", kind: "talent" }, { collection: "chosen_abilities", key: "chosenAbilities", label: "Habilidades escolhidas", kind: "ability" },
  { collection: "training_entries", key: "trainingEntries", label: "Treinamentos", kind: "training" }, { collection: "equipment", key: "equipment", label: "Equipamentos", kind: "equipment" },
  { collection: "techniques", key: "techniques", label: "Técnicas" }, { collection: "damage_defenses", key: "damageDefenses", label: "Defesas por tipo de dano" },
] as const;

export function TemplateAuthoringPage(identity: WorkspaceIdentity) {
  const { templateId = "", versionId = "" } = useParams();
  const templates = useQuery({ queryKey: ["managed-templates", identity.userId], queryFn: listManagedTemplates, retry: false });
  const versions = useQuery({ queryKey: ["template-versions", identity.userId, templateId], queryFn: () => listTemplateVersions(templateId), retry: false });
  const draft = useQuery({ queryKey: ["template-draft", identity.userId, templateId, versionId], queryFn: () => readDraft(templateId, versionId), retry: false, refetchOnWindowFocus: false, staleTime: Infinity });
  const catalog = useQuery({ queryKey: ["template-catalog", identity.userId, templateId], queryFn: () => readTemplateCatalog(templateId), retry: false });
  const template = templates.data?.find(item => item.templateId === templateId);
  const version = versions.data?.find(item => item.versionId === versionId);
  return <DriveShell {...identity} search="" onSearch={() => undefined}>
    {templates.isPending || versions.isPending || draft.isPending || catalog.isPending ? <p role="status">Carregando conteúdo do Template…</p> :
      !template || !version || !draft.data || !catalog.data ? <section role="alert"><h1>Template indisponível</h1><p>Confira se sua conta continua sendo a autora desta versão.</p><Link to="/templates/manage">Voltar aos Templates</Link></section> :
        <TemplateWorkspace key={versionId} {...identity} templateId={templateId} versionId={versionId} name={template.templateName} status={version.status} initial={draft.data.definition} initialHead={draft.data.revisionId} catalog={catalog.data.catalog} basics={catalog.data.basicAbilities} />}
  </DriveShell>;
}

function TemplateWorkspace({ templateId, versionId, name, status, initial, initialHead, catalog, basics, ...identity }: WorkspaceIdentity & {
  templateId: string; versionId: string; name: string; status: "DRAFT" | "PUBLISHED" | "RETIRED"; initial: IndividualidadesTemplateDefinition; initialHead: string | null; catalog: IndividualidadesCatalogItem[]; basics: IndividualidadesOfficialAbility[];
}) {
  const cache = useQueryClient(); const navigate = useNavigate(); const [params] = useSearchParams();
  const [definition, setDefinition] = useState(() => structuredClone(initial)); const [saved, setSaved] = useState(() => JSON.stringify(initial));
  const [head, setHead] = useState(initialHead); const [busy, setBusy] = useState(false); const [error, setError] = useState(""); const [conflict, setConflict] = useState(false); const [notice, setNotice] = useState("");
  const [preview, setPreview] = useState(params.get("mode") === "preview" || status !== "DRAFT"); const [page, setPage] = useState("general");
  const [history, setHistory] = useState(params.get("history") === "1"); const [historical, setHistorical] = useState<{ id: string; definition: IndividualidadesTemplateDefinition } | null>(null);
  const [record, setRecord] = useState<{ collection: Collection; data?: Record<string, unknown> } | null>(null);
  const [kind, setKind] = useState<"variant" | "personality" | "talent" | "ability" | "equipment" | "training" | null>(null);
  const [combatChoice, setCombatChoice] = useState(false); const [damageChoice, setDamageChoice] = useState(false); const [confirmPublish, setConfirmPublish] = useState(false);
  const pending = useRef<{ id: string; head: string | null; definition: IndividualidadesTemplateDefinition } | null>(null);
  const restoreCommand = useRef<{ source: string; id: string } | null>(null);
  const nestedDirtyRef = useRef(false); const [nestedDirty, setNestedDirty] = useState(false);
  const markNestedDirty = () => { nestedDirtyRef.current = true; setNestedDirty(true); };
  const closeRecord = () => { if (nestedDirtyRef.current && !window.confirm("Descartar as alterações não salvas deste registro?")) return; nestedDirtyRef.current = false; setNestedDirty(false); setRecord(null); };
  const dirty = JSON.stringify(definition) !== saved;
  useUnsavedChangesGuard(dirty || nestedDirty);
  const parsed = individualidadesTemplateDefinitionSchema.safeParse(historical?.definition ?? definition);
  const state = useMemo(() => { try { return { data: templatePreview(historical?.definition ?? definition, catalog, basics), error: "" }; } catch (error) { return { data: null, error: error instanceof Error ? error.message : "Confira os campos da versão." }; } }, [definition, historical, catalog, basics]);
  const progression = progressionFromExperience(Number.isFinite(definition.values.experience) ? definition.values.experience : 0);
  const trainingBonuses = state.data ? individualidadesTrainingAttributeBonuses(state.data.training_entries, state.data.content) : null;
  const effective = Object.fromEntries(attributes.map(([key]) => [key, definition.values[key] + (trainingBonuses?.[key] ?? 0)])) as Record<typeof attributes[number][0], number>;
  const variables = { FOR: effective.strength, VEL: effective.speed, INT: effective.intelligence, CAR: effective.charisma, CON: effective.constitution, TEC: effective.technique, POD: effective.power, PROF: progression.proficiency, NVL: progression.level, XP: definition.values.experience };
  const combat = state.data ? individualityCombat(state.data.values, effective, Boolean(state.data.skills.find(item => item.id === state.data?.values.attack_skill)?.trained), progression.proficiency) : { attack: null, dc: null };
  const revisions = useQuery({ queryKey: ["template-editorial-history", identity.userId, versionId], queryFn: () => readTemplateHistory(templateId, versionId), enabled: history, retry: false, refetchOnWindowFocus: false });
  const blocked = busy || Boolean(pending.current && error);
  const readOnly = status !== "DRAFT";
  async function refreshMetadata() { await Promise.all([cache.invalidateQueries({ queryKey: ["template-versions", identity.userId, templateId] }), cache.invalidateQueries({ queryKey: ["template-editorial-history", identity.userId, versionId] }), cache.invalidateQueries({ queryKey: ["templates", identity.userId] }), cache.invalidateQueries({ queryKey: ["managed-templates", identity.userId] })]); }
  async function save() {
    if (busy || readOnly) return; const result = individualidadesTemplateDefinitionSchema.safeParse(definition);
    if (!result.success) { setError("Confira os campos indicados antes de salvar."); return; }
    if (!pending.current) pending.current = { id: crypto.randomUUID(), head, definition: result.data };
    setBusy(true); setError(""); setNotice("");
    try { const command = pending.current; const response = await saveDraft(templateId, versionId, command.head, command.id, command.definition); cache.setQueryData(["template-draft", identity.userId, templateId, versionId], { versionId, revisionId: response.revisionId, definition: command.definition }); setHead(response.revisionId); setSaved(JSON.stringify(command.definition)); setDefinition(command.definition); pending.current = null; setConflict(false); setNotice("Rascunho salvo."); await refreshMetadata(); }
    catch (error) { setConflict(error instanceof TemplateOperationError && error.code === "40001"); setError(error instanceof Error ? error.message : "Não foi possível salvar. Seu conteúdo foi preservado."); }
    finally { setBusy(false); }
  }
  async function reload() {
    if (dirty && !window.confirm("Recarregar a versão do servidor e descartar sua edição local?")) return;
    setBusy(true); try { const latest = await readDraft(templateId, versionId); cache.setQueryData(["template-draft", identity.userId, templateId, versionId], latest); setDefinition(latest.definition); setSaved(JSON.stringify(latest.definition)); setHead(latest.revisionId); pending.current = null; setConflict(false); setError(""); setHistorical(null); await refreshMetadata(); } catch { setError("Não foi possível recarregar. Sua edição continua preservada."); } finally { setBusy(false); }
  }
  async function change(raw: unknown) { try { setDefinition(changeTemplate(definition, individualidadesSheetChangeSchema.parse(raw), catalog)); nestedDirtyRef.current = false; setNestedDirty(false); setNotice(""); return true; } catch { setError("Confira os campos do registro. O conteúdo anterior foi preservado."); return false; } }
  async function viewRevision(id: string) { setBusy(true); try { const revision = await readTemplateRevision(templateId, versionId, id); setHistorical({ id, definition: revision.definition }); setPreview(true); } catch { setError("Não foi possível carregar esta revisão."); } finally { setBusy(false); } }
  async function restore(id: string) {
    if (dirty) { setError("Salve seu rascunho antes de restaurar outra revisão."); return; }
    if (!window.confirm(readOnly ? "Criar um novo rascunho a partir desta revisão?" : "Restaurar esta revisão como uma nova revisão corrente?")) return;
    if (!restoreCommand.current || restoreCommand.current.source !== id) restoreCommand.current = { source: id, id: crypto.randomUUID() };
    setBusy(true); setError("");
    try { const result = await restoreTemplateRevision(templateId, versionId, head, id, restoreCommand.current.id, readOnly); restoreCommand.current = null;
      if (readOnly) { await refreshMetadata(); navigate(`/templates/${templateId}/versions/${result.versionId}/edit`); }
      else { const latest = await readDraft(templateId, versionId); cache.setQueryData(["template-draft", identity.userId, templateId, versionId], latest); setDefinition(latest.definition); setSaved(JSON.stringify(latest.definition)); setHead(latest.revisionId); setHistorical(null); setNotice("Revisão restaurada. O histórico posterior foi preservado."); await refreshMetadata(); }
    } catch (error) { setError(error instanceof Error ? error.message : "Não foi possível restaurar."); } finally { setBusy(false); }
  }
  async function publish() {
    if (dirty || !head || busy || readOnly) return; setBusy(true); setError("");
    try { const result = await publishTemplateDraft(templateId, versionId, head); await refreshMetadata(); navigate("/templates/manage", { state: { templateNotice: `Versão ${result.versionLabel} publicada.` } }); } catch { setConflict(true); setError("Não foi possível publicar esta revisão. Recarregue e confira se houve alterações em outra sessão."); } finally { setBusy(false); setConfirmPublish(false); }
  }
  function setValue<K extends keyof IndividualidadesTemplateDefinition["values"]>(key: K, value: IndividualidadesTemplateDefinition["values"][K]) { setDefinition(current => ({ ...current, values: { ...current.values, [key]: value } })); setNotice(""); }
  const number = (key: typeof attributes[number][0] | typeof bonuses[number][0] | "experience" | "training_points_received", label: string) => <label key={key}>{label}<input type="number" aria-label={label} step={key === "bonus_movement" ? "any" : "1"} required={key !== "individuality_maximum"} value={Number.isFinite(definition.values[key]) ? definition.values[key]! : ""} onChange={event => setValue(key, event.target.value === "" && key === "individuality_maximum" ? null : event.target.valueAsNumber)} /></label>;
  return <TemplateContentContext.Provider value={{ catalogItems: catalog }}><DescriptionValues.Provider value={variables}>
    <article className={styles["editor"]}>
      <header className={styles["heading"]}><div><Link to="/templates/manage">← Templates</Link><p>INDIVIDUALIDADES / CONTEÚDO INICIAL</p><h1>{name}</h1><span>{readOnly ? "Versão imutável" : dirty ? "Alterações não salvas" : "Rascunho salvo"}{historical ? " · Revisão histórica" : ""}</span></div>
        <div className={styles["actions"]}><button type="button" onClick={() => { setHistory(value => !value); }}>Histórico</button><button type="button" onClick={() => { setHistorical(null); setPreview(value => !value); }} disabled={!state.data || !parsed.success}>{preview && !readOnly ? "Voltar à edição" : "Pré-visualizar"}</button>{!readOnly && <><button type="button" onClick={() => void save()} form="template-content-form" disabled={blocked || !dirty || Boolean(historical)}>Salvar rascunho</button><button type="button" disabled={busy || dirty || !head || Boolean(historical)} onClick={() => setConfirmPublish(true)}>Publicar</button></>}</div>
      </header>
      {error && <div role="alert" className={styles["error"]}>{error}{pending.current && !conflict && <button type="button" disabled={busy} onClick={() => void save()}>Tentar salvar novamente</button>}{conflict && <button type="button" disabled={busy} onClick={() => void reload()}>Recarregar versão do servidor…</button>}</div>}
      {notice && <p role="status">{notice}</p>}
      {!parsed.success && <ul role="alert" className={styles["error"]}>{parsed.error.issues.slice(0,8).map((issue,index) => <li key={index}>{issue.path.join(" / ")}: confira o valor informado.</li>)}</ul>}
      {history && <section className={styles["history"]} aria-label="Histórico editorial"><h2>Histórico editorial</h2>{revisions.isPending ? <p role="status">Carregando revisões…</p> : revisions.isError ? <p role="alert">Não foi possível carregar o histórico. <button onClick={() => void revisions.refetch()}>Tentar novamente</button></p> : revisions.data?.length ? <ol>{revisions.data.map(revision => <li key={revision.revisionId}><span><strong>Revisão {revision.sequence}</strong> · {new Date(revision.createdAt).toLocaleString("pt-BR")}<small>Autor: {revision.authorId === identity.userId ? "Você" : revision.authorId}</small></span><button type="button" disabled={busy} onClick={() => void viewRevision(revision.revisionId)}>Ver revisão {revision.sequence}</button><button type="button" disabled={busy || dirty || status === "RETIRED"} onClick={() => void restore(revision.revisionId)}>{readOnly ? "Criar rascunho desta revisão" : `Restaurar revisão ${revision.sequence}`}</button></li>)}</ol> : <p>Nenhuma revisão editorial disponível.</p>}</section>}
      {historical && <p role="status">Prévia de uma revisão histórica. <button type="button" onClick={() => setHistorical(null)}>Voltar ao conteúdo corrente</button></p>}
      {preview ? <section className={styles["fullPreview"]} aria-label="Prévia somente leitura"><p>Prévia somente leitura · nenhuma ficha é criada.</p><nav aria-label="Páginas da prévia">{individualidadesSheetPages.map(item => <button key={item.id} type="button" aria-pressed={page === item.id} onClick={() => setPage(item.id)}>{item.label}</button>)}</nav>{state.data ? <IndividualidadesSheet sheetId={`template-preview-${versionId}`} userId={identity.userId} pageId={page} canEdit={false} onSaveStatus={() => undefined} previewData={state.data} /> : <p role="alert">{state.error}</p>}</section> :
        <div className={styles["layout"]}><form id="template-content-form" onSubmit={event => { event.preventDefault(); void save(); }}><fieldset disabled={blocked || readOnly} className={styles["fields"]}>
          <section><h2><b>01</b> Identidade e conceito</h2><div className={styles["formGrid"]}>{texts.map(([key,label]) => <label key={key}>{label}{["concept","limits","personality_relationship"].includes(key) ? <textarea value={definition.values[key] ?? ""} maxLength={20000} onChange={event => setValue(key,event.target.value || null)} /> : <input value={definition.values[key] ?? ""} maxLength={1000} onChange={event => setValue(key,event.target.value || null)} />}</label>)}</div>
            <div className={styles["choices"]}>{(["variant","personality"] as const).map(type => <div key={type}><span>{type === "variant" ? "Variante pessoal" : "Personalidade"}</span><strong>{state.data?.values[type] ?? "Selecione…"}</strong><button type="button" onClick={() => setKind(type)}>Selecionar {type === "variant" ? "variante" : "personalidade"}</button>{definition.officialContent.some(ref => ref.contentType === type) && <button type="button" onClick={() => setDefinition(current => ({ ...current, officialContent: current.officialContent.filter(ref => ref.contentType !== type) }))}>Remover</button>}</div>)}</div>
          </section>
          <section><h2><b>02</b> Construção e progressão</h2><div className={styles["formGrid"]}>{number("experience","Experiência acumulada")}{number("training_points_received","PT recebidos")}</div><div className={styles["attributes"]}>{attributes.map(([key,label]) => number(key,label))}</div>
            <div className={styles["choices"]}><div><span>Especialização / enfoque</span><strong>{definition.values.specialization ?? "Pendente"} · {definition.values.focus ?? "Pendente"}</strong><button type="button" onClick={() => setCombatChoice(true)}>Selecionar especialização e enfoque</button></div></div>
            <table className={styles["skills"]}><caption>Perícias iniciais</caption><thead><tr><th>Perícia</th><th>Treinada</th><th>Outros</th></tr></thead><tbody>{individualidadesSkills.map(([id,label]) => { const skill = definition.skills.find(item => item.id === id) ?? { id, trained: false, others: 0 }; return <tr key={id}><th>{label}</th><td><input aria-label={`${label}: treinada`} type="checkbox" checked={skill.trained} onChange={event => void change({ skill: { ...skill, trained: event.target.checked } })} /></td><td><input aria-label={`${label}: outros`} type="number" step={1} value={skill.others} onChange={event => void change({ skill: { ...skill, others: event.target.valueAsNumber } })} /></td></tr>; })}</tbody></table>
          </section>
          <section><h2><b>03</b> Base de combate</h2><div className={styles["formGrid"]}><label>Perícia de ataque<select aria-label="Perícia de ataque" value={definition.values.attack_skill ?? ""} onChange={event => setValue("attack_skill",event.target.value as typeof definition.values.attack_skill || null)}><option value="">Selecione…</option>{individualidadesSkills.map(([id,label]) => <option key={id} value={id}>{label}</option>)}</select></label>{(["attack_attribute","dc_attribute"] as const).map(key => <label key={key}>{key === "attack_attribute" ? "Atributo de ataque" : "Atributo de CD"}<select aria-label={key === "attack_attribute" ? "Atributo de ataque" : "Atributo de CD"} value={definition.values[key] ?? ""} onChange={event => setValue(key,event.target.value as typeof definition.values[typeof key] || null)}><option value="">Selecione…</option>{attributes.map(([id,label]) => <option key={id} value={id}>{label}</option>)}</select></label>)}{bonuses.map(([key,label]) => number(key,label))}</div></section>
          <section><h2><b>04</b> Registros iniciais</h2>{collectionGroups.map(group => <div className={styles["records"]} key={group.key}><header><h3>{group.label}</h3><div>{"kind" in group && <button type="button" onClick={() => setKind(group.kind)}>Catálogo oficial</button>}<button type="button" onClick={() => group.collection === "damage_defenses" ? setDamageChoice(true) : setRecord({ collection: group.collection })}>+ Adicionar {recordForms[group.collection].title}</button></div></header>{definition[group.key].length ? <ul>{definition[group.key].map(row => <li key={row.id}><span>{"name" in row ? row.name : row.context}</span><button type="button" aria-label={`Editar ${"name" in row ? row.name : row.context}`} onClick={() => { const source = state.data?.[group.collection].find(item => item.id === row.id) ?? row; setRecord({ collection: group.collection, data: { ...source } }); }}>Editar</button><button type="button" aria-label={`Remover ${"name" in row ? row.name : row.context}`} onClick={() => void change({ collection: group.collection, removeId: row.id })}>Remover</button></li>)}</ul> : <p>Nenhum registro.</p>}</div>)}</section>
        </fieldset></form><aside className={styles["summary"]} aria-label="Resumo calculado"><span>PRÉVIA DO CONTEÚDO INICIAL</span><h2>{name}</h2><p>Individualidades</p><div className={styles["stats"]}><div><span>NÍVEL</span><strong>{progression.level}</strong></div><div><span>PROFICIÊNCIA</span><strong>+{progression.proficiency}</strong></div></div><dl>{attributes.map(([key,label,short]) => <div key={key}><dt>{short} · {label}</dt><dd>{Number.isFinite(effective[key]) ? effective[key] : "Pendente"}</dd></div>)}</dl><p>{definition.officialContent.length} seleções oficiais · {definition.techniques.length} Técnicas</p><p>{parsed.success && state.data ? "Campos verificados" : "Confira os campos indicados"}</p><button type="button" disabled={!state.data || !parsed.success} onClick={() => setPreview(true)}>Abrir prévia da ficha</button><small>Resultados usam os cálculos existentes da ficha.</small></aside></div>}
    </article>
    {state.data && kind && <CatalogDialog kind={kind} sheetId={`template-${versionId}`} userId={identity.userId} state={state.data} instanceId={null} busy={busy} onClose={() => setKind(null)} onSave={change} />}
    {state.data && record?.collection === "techniques" && <TechniqueDialog {...(record.data ? { record: state.data.techniques.find(item => item.id === record.data?.["id"]) } : {})} state={state.data} sheetId={`template-${versionId}`} userId={identity.userId} combat={combat} busy={busy} onDirty={markNestedDirty} onClose={closeRecord} onSave={change} onRetry={async () => false} />}
    {state.data && record && record.collection !== "techniques" && <RecordDialog collection={record.collection} {...(record.data ? { record: record.data } : {})} official={Boolean(record.data && state.data.content.some(item => item.instance_id === record.data?.["id"]))} content={state.data.content} busy={busy} onDirty={markNestedDirty} onClose={closeRecord} onSave={change} />}
    {state.data && damageChoice && <DamageTypeSelectorDialog defenses={state.data.damage_defenses} busy={busy} onClose={() => setDamageChoice(false)} onSelect={async row => { setDamageChoice(false); setRecord({ collection: "damage_defenses", data: row }); return true; }} />}
    {combatChoice && <CombatChoiceDialog initialStep="specialization" specialization={definition.values.specialization} basics={basics} busy={busy} onClose={() => setCombatChoice(false)} onSave={change} onRetry={async () => false} />}
    {confirmPublish && <ModalDialog size="compact" labelledBy="publish-template-title" dismissible={!busy} onRequestClose={() => setConfirmPublish(false)}><div className={styles["confirmation"]}><h2 id="publish-template-title">Publicar esta revisão?</h2><p>O conteúdo salvo desta revisão ficará imutável. Fichas já criadas preservam sua origem.</p><button type="button" disabled={busy} onClick={() => setConfirmPublish(false)}>Cancelar</button><button type="button" disabled={busy} onClick={() => void publish()}>{busy ? "Publicando…" : "Confirmar publicação"}</button></div></ModalDialog>}
  </DescriptionValues.Provider></TemplateContentContext.Provider>;
}
