import { useState, type ReactNode } from "react";
import { Link } from "react-router";
import type { IndividualidadesEditableSheet, IndividualidadesSheetChange, IndividualidadesContentType } from "@individualidades/contracts/systems/individualidades";
import type { DescriptionVariables } from "@individualidades/domain/systems/individualidades";
import { individualidadesSkills, skillTotal, resourceMaximums, progressionFromExperience, individualityCombat, applyCalculationFormula, calculateTechnique, findTechniqueArchetype, modificationDiscount, techniqueReadout, techniqueSpaces, individualidadesPiMaximum, individualidadesTrainingHealthBonus, individualidadesTrainingAttributeBonuses, individualidadesImproveAttributeTrainingId, summarizeTechniquePiCommitments } from "@individualidades/domain/systems/individualidades";
import { InlineField, Pencil, Section, Value } from "./SheetControls";
import { RecordDialog, type Collection } from "./RecordDialog";
import { DamageTypeSelectorDialog } from "./DamageTypeSelectorDialog";
import { TechniqueDialog } from "./TechniqueDialog";
import { CatalogDialog } from "./CatalogDialog";
import { DescriptionText, DescriptionValues } from "./DescriptionText";
import { PersonalityCards } from "./PersonalityCards";
import { FocusAbilityCards } from "./FocusAbilityCards";
import { TrainingDescription } from "./TrainingDescription";
import { TechniqueCard, TechniqueIntensityTable, techniquePaymentReadout } from "./TechniqueCard";
import { CombatChoiceDialog } from "./CombatChoiceDialog";
import { combatLabels as labels } from "./combatChoices";
import { useEditableSheet, type SaveStatus } from "./useEditableSheet";
import { resolvedBasicAbilities } from "./resolvedBasicAbilities";
import { AbilityDetails } from "./AbilityDetails";
import styles from "./EditableSheet.module.css";

import { applyTechniqueFormulaOverrides, applyTechniqueSpaceFormulaOverrides, sheetTechniqueContext } from "./formulaOverrides";

export const individualidadesSheetPages = [{ id: "general", label: "Ficha Geral" }, { id: "base", label: "Individualidade" }, { id: "options", label: "Talentos e Habilidades" }, { id: "techniques", label: "Técnicas" }, { id: "progression", label: "Evolução / Equipamento" }] as const;
const attributes = [["strength", "FORÇA"], ["speed", "VELOCIDADE"], ["intelligence", "INTELIGÊNCIA"], ["charisma", "CARISMA"], ["constitution", "CONSTITUIÇÃO"], ["technique", "TÉCNICA"], ["power", "PODER"]] as const;
const bonuses = [["bonus_passive_defense", "DEFESA PASSIVA"], ["bonus_movement", "DESLOCAMENTO"], ["bonus_dodge", "ESQUIVA"], ["bonus_block", "BLOQUEIO"], ["bonus_health", "PV MÁXIMOS"], ["bonus_stamina", "PE MÁXIMOS"]] as const;
const signed = (n: number) => `${n >= 0 ? "+" : ""}${n}`;
type Values = IndividualidadesEditableSheet["values"];

export function IndividualidadesSheet({ sheetId, pageId, userId, canEdit, onSaveStatus }: { sheetId: string; pageId: string; userId: string; canEdit: boolean; onSaveStatus: (status: SaveStatus) => void }) {
  const sheet = useEditableSheet(sheetId, userId, onSaveStatus);
  const [editor, setEditor] = useState<{ collection: Collection; record?: Record<string, unknown> } | null>(null);
  const [damageTypeSelector, setDamageTypeSelector] = useState(false);
  const [catalogInstance, setCatalogInstance] = useState<string | null>(null);
  const [catalog, setCatalog] = useState<IndividualidadesContentType | null>(null);
  const [combatChoice, setCombatChoice] = useState<"specialization" | "focus" | null>(null);
  if (sheet.isPending) return <p role="status">Carregando dados da ficha…</p>;
  if (!sheet.data) return <section role="alert"><h2>Dados da ficha indisponíveis</h2><button onClick={() => void sheet.refetch()}>Tentar novamente</button></section>;
  const state = sheet.data;
  const v = state.values;
  const piMaximum = individualidadesPiMaximum(v.individuality_maximum, state.training_entries, state.content);
  const trainingAttributes = individualidadesTrainingAttributeBonuses(state.training_entries, state.content);
  const baseAttributes = Object.fromEntries(attributes.map(([id]) => [id, v[id] + trainingAttributes[id]])) as Record<(typeof attributes)[number][0], number>;
  const formulas = state.calculation_formulas ?? [];
  const formulaMap = new Map(formulas.map(item => [item.key, item.formula]));
  const baseProgression = progressionFromExperience(v.experience);
  const formulaValue = (key: string, automatic: number | null, variables:DescriptionVariables = { FOR:effectiveAttributes.strength, VEL:effectiveAttributes.speed, INT:effectiveAttributes.intelligence, CAR:effectiveAttributes.charisma, CON:effectiveAttributes.constitution, TEC:effectiveAttributes.technique, POD:effectiveAttributes.power, PROF:0, NVL:1, XP:v.experience }) => {
    const result = applyCalculationFormula(formulaMap.get(key), automatic, variables);
    return result.invalid ? automatic : result.value;
  };
  const attributeVariables = { FOR:baseAttributes.strength, VEL:baseAttributes.speed, INT:baseAttributes.intelligence, CAR:baseAttributes.charisma, CON:baseAttributes.constitution, TEC:baseAttributes.technique, POD:baseAttributes.power, PROF:baseProgression.proficiency, NVL:baseProgression.level, XP:v.experience };
  const effectiveAttributes = Object.fromEntries(attributes.map(([id]) => [id, formulaValue(`attributes.${id}`, baseAttributes[id], attributeVariables) ?? baseAttributes[id]])) as Record<(typeof attributes)[number][0], number>;
  const level = formulaValue("progression.level", baseProgression.level, { FOR:effectiveAttributes.strength, VEL:effectiveAttributes.speed, INT:effectiveAttributes.intelligence, CAR:effectiveAttributes.charisma, CON:effectiveAttributes.constitution, TEC:effectiveAttributes.technique, POD:effectiveAttributes.power, PROF:baseProgression.proficiency, NVL:baseProgression.level, XP:v.experience }) ?? baseProgression.level;
  const proficiency = formulaValue("progression.proficiency", baseProgression.proficiency, { FOR:effectiveAttributes.strength, VEL:effectiveAttributes.speed, INT:effectiveAttributes.intelligence, CAR:effectiveAttributes.charisma, CON:effectiveAttributes.constitution, TEC:effectiveAttributes.technique, POD:effectiveAttributes.power, PROF:baseProgression.proficiency, NVL:level, XP:v.experience }) ?? baseProgression.proficiency;
  const progression = { ...baseProgression, level, proficiency };
  const descriptionValues = { FOR: effectiveAttributes.strength, VEL: effectiveAttributes.speed, INT: effectiveAttributes.intelligence, CAR: effectiveAttributes.charisma, CON: effectiveAttributes.constitution, TEC: effectiveAttributes.technique, POD: effectiveAttributes.power, PROF: progression.proficiency, NVL: progression.level, XP:v.experience };
  const rawCombat = individualityCombat(v, effectiveAttributes, Boolean(v.attack_skill && state.skills.find(s=>s.id===v.attack_skill)?.trained), progression.proficiency);
  const attackBase = formulaValue("combat.attack_base", rawCombat.attackBase, descriptionValues);
  const dcBase = formulaValue("combat.dc_base", rawCombat.dcBase, descriptionValues);
  const combat = { ...rawCombat,
    attackBase,
    dcBase,
    attack: formulaValue("combat.attack", attackBase===null?null:attackBase+v.attack_bonus, descriptionValues),
    dc: formulaValue("combat.dc", dcBase===null?null:dcBase+v.dc_bonus, descriptionValues),
    dodge: formulaValue("combat.dodge", total("dodge")+v.bonus_dodge, descriptionValues),
    block: formulaValue("combat.block", total("fight")+v.bonus_block, descriptionValues),
  };
  const automaticTrainingHealth = individualidadesTrainingHealthBonus(state.training_entries, state.content, effectiveAttributes.constitution, progression.level);
  const rawMaximums = resourceMaximums(effectiveAttributes.strength, effectiveAttributes.constitution, effectiveAttributes.power, progression.level, v.bonus_health + automaticTrainingHealth, v.bonus_stamina);
  const maximums = {
    health: formulaValue("resources.health_max", rawMaximums.health, descriptionValues),
    stamina: formulaValue("resources.stamina_max", rawMaximums.stamina, descriptionValues),
  };
  const techniquePiCommitments = summarizeTechniquePiCommitments(state.techniques.map(record => {
    const cfg = record.configuration;
    const raw = cfg ? calculateTechnique(record, sheetTechniqueContext(state, descriptionValues, combat)) : null;
    const calculated = raw ? applyTechniqueFormulaOverrides(state, record.id, raw, descriptionValues) : null;
    return { archetype:record.archetype, payment_kind:cfg?.payment_kind ?? null, passive_mode:cfg?.passive_mode ?? null, reserve_active:cfg?.reserve_active ?? false, basic_cost:calculated?.modes.find(mode => mode.id === "basic")?.cost ?? null };
  }));
  const totalPassive = formulaValue("resources.individuality_passive", techniquePiCommitments.passive, descriptionValues);
  const automaticReserved = techniquePiCommitments.reserved === null || totalPassive === null ? null : techniquePiCommitments.reserved + totalPassive;
  const reservedRaw = automaticReserved === null ? null : v.individuality_reserved + automaticReserved;
  const totalReserved = formulaValue("resources.individuality_reserved", reservedRaw, descriptionValues);
  const individualityMaxInPlay = piMaximum === null || totalReserved === null ? null : piMaximum - totalReserved;
  const individualityInPlay = formulaValue("resources.individuality_in_play", individualityMaxInPlay, descriptionValues);
  const page = individualidadesSheetPages.find(p => p.id === pageId) ?? individualidadesSheetPages[0];
  const disabled = !canEdit || sheet.busy;
  const setValue = async (field: keyof Values, value: string | number | null) => sheet.save({ values: { [field]: value } } as IndividualidadesSheetChange);
  const field = (key: keyof Values, label: string, numeric = false, multiline = false) => <InlineField label={label} value={v[key]} numeric={numeric} required={key === "character_name" || (numeric && !["health_current","stamina_current","individuality_current","individuality_maximum","money","popularity","success_points","available_creations"].includes(key))} integer={numeric && !["bonus_movement", "money"].includes(key)} multiline={multiline} disabled={disabled} onClean={sheet.markClean} onSave={value => setValue(key, value)} onDirty={sheet.markDirty} />;
  const empty = (text: string) => <p className={styles["empty"]}>{text}</p>;
  const catalogKinds: Partial<Record<Collection, IndividualidadesContentType>> = { conditions: "condition", equipment: "equipment", training_entries: "training", talents: "talent", chosen_abilities: "ability" };
  const button = (collection: Collection, text: string, dark = false) => canEdit ? <button className={dark ? styles["darkButton"] : styles["outlineButton"]} disabled={disabled} onClick={() => { const kind = catalogKinds[collection]; if (kind) { setCatalogInstance(null); setCatalog(kind); } else setEditor({ collection }); }}>{text}</button> : null;
  const edit = (collection: Collection, record: Record<string, unknown>, name: string) => canEdit ? <span className={styles["recordActions"]}><button aria-label={`Editar ${name}`} disabled={disabled} onClick={() => setEditor({ collection, record })}><Pencil /></button><button aria-label={`Remover ${name}`} disabled={disabled} onClick={() => void sheet.save({ collection, removeId: String(record["id"]) } as IndividualidadesSheetChange)}>×</button></span> : null;
  const readonly = (label: string, value: ReactNode) => <Value label={label} calculated><strong>{value}</strong></Value>;
  function cards(collection: "qualities" | "defects" | "talents" | "chosen_abilities", text: string) {
    return state[collection].length ? <div className={styles["recordGrid"]}>{state[collection].map(r => <section className={styles["record"]} key={r.id}><header><h4>{r.name}</h4>{edit(collection, r, r.name)}</header>{"grade" in r && <span className={styles["tag"]}>{r.grade || "—"}</span>}<p><DescriptionText>{r.description || "—"}</DescriptionText></p>{(collection === "chosen_abilities" || collection === "talents") && <AbilityDetails definition={state.content.find(item => item.instance_id === r.id)?.definition} />}{"source" in r && <small>{r.source}</small>}{"remaining_uses" in r && <p>Usos restantes: {r.remaining_uses ?? "—"}</p>}</section>)}</div> : empty(text);
  }
  function skill(id: typeof individualidadesSkills[number][0]) { return state.skills.find(s => s.id === id) ?? { id, trained: false, others: 0 }; }
  function total(id: typeof individualidadesSkills[number][0]) { const definition = individualidadesSkills.find(s => s[0] === id)!; const row = skill(id); const automatic=skillTotal(effectiveAttributes[definition[2]], row.trained, progression.proficiency, row.others); return formulaValue(`skills.${id}.total`,automatic,{...descriptionValues,AUTO:automatic})??automatic; }
  const choice = (key: "specialization" | "focus", label: string) => <Value label={label}><button type="button" className={styles["combatChoiceButton"]} aria-label={key === "specialization" ? "Escolher especialização de combate" : "Escolher enfoque principal"} disabled={disabled || (key === "focus" && !v.specialization)} onClick={() => setCombatChoice(key)}><span>{v[key] ? labels[v[key]] : key === "focus" && !v.specialization ? "Escolha a especialização" : "Selecionar…"}</span>{!disabled && <Pencil />}<span aria-hidden="true">▾</span></button></Value>;
  return <DescriptionValues value={descriptionValues}>
    {sheet.isError && <p role="status">Não foi possível conferir as atualizações. Os dados já carregados continuam disponíveis.</p>}
    {sheet.error && <div role="alert" className={styles["saveError"]}>{sheet.error === "conflict" ? <>A ficha mudou em outra sessão. Sua alteração não foi sobrescrita. <button onClick={() => void sheet.reload()}>Carregar versão atual</button></> : <>Não foi possível salvar. Sua alteração aguarda confirmação. <button onClick={() => void sheet.retry()}>Tentar novamente</button></>}</div>}
    <article data-page={pageId} className={styles["sheet"]} aria-label={`Individualidades — ${page.label}`}>
      <div className={styles["masthead"]}><strong>INDIVIDUALIDADES</strong><span>FICHA DE PERSONAGEM / {String(individualidadesSheetPages.indexOf(page) + 1).padStart(2, "0")}</span></div>
      <header className={styles["identity"]}><div className={styles["identityCopy"]}><span className={styles["eyebrow"]}>PERSONAGEM{v.specialization ? ` · ${labels[v.specialization]}` : ""}{v.focus ? ` / ${labels[v.focus]}` : ""}</span><h2>{pageId === "general" ? field("character_name", "Nome do personagem") : pageId === "base" ? "INDIVIDUALIDADE" : pageId === "options" ? "TALENTOS E HABILIDADES" : pageId === "techniques" ? "TÉCNICAS" : "EVOLUÇÃO E EQUIPAMENTO"}</h2><div className={styles["campaign"]}>{pageId === "general" ? <><span>Campanha:</span>{field("campaign", "Campanha")}</> : v.character_name}</div></div><div className={styles["level"]}><span>NÍVEL · XP</span><strong aria-label={`Nível ${progression.level}`}>{String(progression.level).padStart(2, "0")}</strong><small>=</small></div></header>
      <nav className={styles["sheetNavigation"]} aria-label="Navegação da ficha">{individualidadesSheetPages.map((p, i) => <Link aria-current={page.id === p.id ? "page" : undefined} key={p.id} to={`?page=${p.id}`}>{String(i + 1).padStart(2, "0")} {i === 1 ? "MONTAGEM DA BASE" : i === 4 ? "EVOLUÇÃO / EQUIP." : p.label.toLocaleUpperCase()}</Link>)}</nav>
      <div className={styles["paper"]}>
        {pageId === "general" && <>
          <span className={styles["resourcesLabel"]}>RECURSOS EM JOGO</span><div className={styles["three"]}>{([ ["PONTOS DE VIDA", "health_current", "health_temporary", maximums.health, "PV TEMP."], ["ESTAMINA", "stamina_current", "stamina_temporary", maximums.stamina, "PE TEMP."], ["INDIVIDUALIDADE", "individuality_current", "individuality_temporary", individualityInPlay, "PI TEMP."] ] as const).map(([label, current, temporary, max, tempLabel]) => <div key={current}><section className={styles["resource"]}><h3>{label}</h3><div className={styles["resourceValues"]}><Value label={canEdit ? "ATUAL ✎" : "ATUAL"}>{field(current, `${label} atuais`, true)}</Value>{readonly(current === "individuality_current" ? "MÁX. EM JOGO" : "MÁXIMO", max ?? "—")}<Value label={canEdit ? `${tempLabel} ✎` : tempLabel}>{field(temporary, tempLabel, true)}</Value></div><div className={styles["resourceBar"]}><span style={{ width: max !== null && max > 0 && v[current] !== null ? `${Math.max(0, Math.min(100, v[current] / max * 100))}%` : "0%" }} /></div></section><p className={styles["resourceNote"]}>{current === "individuality_current" ? `${piMaximum ?? "—"} PI máximo − ${totalReserved ?? "Pendente"} PI reservado` : "Inclui bônus escolhíveis."}</p></div>)}</div>
          <Section number="01" title="ATRIBUTOS" className={styles["attributesSection"] ?? ""}><div className={styles["attributes"]}>{attributes.map(([id, label]) => <Value key={id} label={label}><div className={styles["attributeValues"]}><div className={styles["attributeDistribution"]}>{field(id, `${label} distribuição`, true)}</div><div className={styles["attributeTotal"]} aria-label={`${label} total ${effectiveAttributes[id]}`}><span aria-hidden="true">=</span><strong>{effectiveAttributes[id]}</strong></div></div></Value>)}</div></Section>
          <div className={styles["generalColumns"]}><Section number="02" title="PERÍCIAS" action={<span className={styles["proficiency"]}>PROFICIÊNCIA {signed(progression.proficiency)} =</span>}>
            <table className={styles["skills"]} aria-label="Perícias"><colgroup><col style={{ width: "37.5%" }} /><col style={{ width: "16.25%" }} /><col style={{ width: "14.4%" }} /><col style={{ width: "15.9%" }} /><col style={{ width: "15.95%" }} /></colgroup><thead><tr><th>PERÍCIA</th><th>ATRIBUTO</th><th>TREINO</th><th>OUTROS ✎</th><th>TOTAL =</th></tr></thead><tbody>{individualidadesSkills.map(([id, label, , abbreviation]) => { const row = skill(id); return <tr key={id}><th scope="row">{label}</th><td>{abbreviation}</td><td><input type="checkbox" aria-label={`Treino em ${label}`} checked={row.trained} disabled={disabled} onChange={e => void sheet.save({ skill: { ...row, trained: e.target.checked } })} /></td><td><InlineField label={`Outros em ${label}`} value={row.others} numeric integer disabled={disabled} onDirty={sheet.markDirty} onSave={value => sheet.save({ skill: { ...row, others: Number(value ?? 0) } })} /></td><td><output aria-label={`Total de ${label}`}>{signed(total(id))}</output></td></tr>; })}</tbody></table>
            <p className={styles["hint"]}>Total = atributo + proficiência (se treinada) + Outros.</p><p className={styles["hint"]}>Registre aqui os bônus manuais de outras fontes.</p>
          </Section><div>
            <Section number="03" title="COMBATE RÁPIDO" action={<Link className={styles["outlineButton"] ?? ""} to="?page=options">VER HABILIDADES →</Link>}><div className={styles["two"]}>{readonly("DEFESA PASSIVA", formulaValue("combat.passive_defense", 6 + effectiveAttributes.speed + (skill("dodge").trained ? progression.proficiency : 0) + v.bonus_passive_defense, descriptionValues) ?? "—")}{readonly("DESLOCAMENTO", `${formulaValue("combat.movement", Math.floor(9 + 1.5 * Math.max(effectiveAttributes.speed, 0) + v.bonus_movement), descriptionValues) ?? "—"} m`)}{readonly("ESQUIVA", signed(formulaValue("combat.dodge", total("dodge") + v.bonus_dodge, descriptionValues) ?? 0))}{readonly("BLOQUEIO", signed(formulaValue("combat.block", total("fight") + v.bonus_block, descriptionValues) ?? 0))}</div><p className={styles["hint"]}>Inclui Bônus escolhíveis e Outros aplicáveis.</p></Section>
            <Section number="04" title="CONDIÇÕES" className={styles["conditionsSection"] ?? ""} action={button("conditions", "+ CONDIÇÃO", true)}>{state.conditions.length ? state.conditions.map(r => <div key={r.id} className={styles["condition"]}><div><strong>{r.name}</strong><p>{r.effect}</p><small>Origem: {r.source || "—"} · Duração: {r.duration || "—"}</small></div>{edit("conditions", r, r.name)}</div>) : empty("Nenhuma condição ativa.")}</Section>
            <Section number="05" title="RD E RESISTÊNCIAS" className={styles["defensesSection"] ?? ""}><table className={styles["dataTable"]} aria-label="RD e resistências"><thead><tr><th>TIPO / CONTEXTO</th><th>RD</th><th>RESISTÊNCIA</th><th>IMUNIDADE</th></tr></thead><tbody>{state.damage_defenses.map(r => <tr key={r.id}><td><button disabled={disabled} className={styles["textButton"]} onClick={() => setEditor({ collection: "damage_defenses", record: r })}>{r.context} {!disabled && <Pencil />}</button></td><td>{r.rd}</td><td><input type="checkbox" role="switch" aria-label={`Resistência: ${r.context}`} checked={r.resistant} disabled={disabled} onChange={e => void sheet.save({ collection: "damage_defenses", record: { ...r, resistant: e.target.checked } })} /></td><td><input type="checkbox" role="switch" aria-label={`Imunidade: ${r.context}`} checked={r.immune} disabled={disabled} onChange={e => void sheet.save({ collection: "damage_defenses", record: { ...r, immune: e.target.checked } })} /></td></tr>)}{state.damage_defenses.length === 0 && [0, 1, 2].map(i => <tr key={i} aria-hidden="true"><td>Tipo de dano…</td><td>—</td><td>—</td><td>—</td></tr>)}</tbody></table><div className={styles["alignRight"]}>{canEdit&&<button className={styles["outlineButton"]} disabled={disabled} onClick={()=>setDamageTypeSelector(true)}>+ TIPO DE DANO</button>}</div></Section>
          </div></div>
          <Section number="06" title="BÔNUS ESCOLHÍVEIS" className={styles["bonusSection"] ?? ""}><p>Talentos e habilidades escolhidas são registros independentes.</p><div className={styles["six"]}>{bonuses.map(([id, label]) => <Value key={id} label={label}>{field(id, `Bônus de ${label.toLocaleLowerCase()}`, true)}</Value>)}</div><p>Defesa passiva: bônus permanentes. Outros não se repetem em Esquiva/Bloqueio.</p></Section>
        </>}
        {pageId === "base" && <>
          <div className={styles["three"]}>{readonly("ESPECIALIZAÇÃO (REFERÊNCIA)", v.specialization ? labels[v.specialization] : "—")}{readonly("ENFOQUE (REFERÊNCIA)", v.focus ? labels[v.focus] : "—")}<Value label="PI MÁXIMO BASE">{field("individuality_maximum", "PI máximo base", true)}</Value></div>
          <div className={styles["wideColumns"]}><Section number="01" title="BASE DA INDIVIDUALIDADE"><div className={styles["narrative"]}><Value label="CONCEITO">{field("concept", "Conceito da Individualidade", false, true)}</Value><Value label="LIMITES FUNDAMENTAIS">{field("limits", "Limites fundamentais", false, true)}</Value></div></Section><Section number="02" title="FONTE E RECUPERAÇÃO"><Value label="FONTE">{field("source", "Fonte")}</Value><Value label="RECUPERAÇÃO">{field("recovery", "Recuperação")}</Value><Value label="CONVERSÃO CORPORAL">{field("conversion", "Conversão corporal")}</Value></Section></div>
          <Section number="03" title="ATAQUE E CD DA INDIVIDUALIDADE"><div className={styles["attackGrid"]}>
            {([ ["attack_attribute", "ATRIBUTO DO ATAQUE"], ["dc_attribute", "ATRIBUTO DA CD"] ] as const).map(([id, label]) => <div className={styles["attackRow"]} key={id}>
              <Value label={label}><select aria-label={label} disabled={disabled} value={v[id] ?? ""} onChange={e => void setValue(id, e.target.value || null)}><option value="">Selecionar…</option>{attributes.map(([key, name]) => <option key={key} value={key}>{name}</option>)}</select></Value>
              {readonly(id === "attack_attribute" ? "ATAQUE BASE" : "CD BASE", id === "attack_attribute" ? combat.attackBase === null ? "—" : '1d20 ' + signed(combat.attackBase) : combat.dcBase ?? "—")}
              <Value label={id === "attack_attribute" ? "BÔNUS DE ATAQUE" : "BÔNUS DE CD"}>{field(id === "attack_attribute" ? "attack_bonus" : "dc_bonus", id === "attack_attribute" ? "Bônus de ataque" : "Bônus de CD", true)}</Value>
              {readonly(id === "attack_attribute" ? "ATAQUE FINAL" : "CD FINAL", id === "attack_attribute" ? combat.attack === null ? "—" : '1d20 ' + signed(combat.attack) : combat.dc ?? "—")}
            </div>)}
          </div><label className={styles["attackContext"]}>Perícia do ataque <select aria-label="Perícia do ataque" disabled={disabled} value={v.attack_skill ?? ""} onChange={e => void setValue("attack_skill", e.target.value || null)}><option value="">Sem proficiência</option>{individualidadesSkills.map(([id,name])=><option value={id} key={id}>{name}</option>)}</select></label></Section>
          <div className={styles["two"]}><Section number="04" title="QUALIDADES" action={button("qualities", "+ QUALIDADE")}>{cards("qualities", "Nenhuma qualidade registrada.")}</Section><Section number="05" title="DEFEITOS" action={button("defects", "+ DEFEITO")}>{cards("defects", "Nenhum defeito registrado.")}</Section></div>
        </>}
        {pageId === "options" && <>
          <div className={styles["three"]}>{choice("specialization", "ESPECIALIZAÇÃO DE COMBATE")}{choice("focus", "ENFOQUE PRINCIPAL")}{readonly("BÁSICAS RECEBIDAS", v.specialization ? `${[1, 3, 5, 7, 9, 12].filter(l => progression.level >= l).length} de 6` : "—")}</div>
          <p className={styles["optionsNote"]}>{!v.specialization ? "Escolha sua especialização e, em seguida, o enfoque principal." : !v.focus ? `Escolha o enfoque principal de ${labels[v.specialization]}.` : "Enfoque escolhido no nível 1; novos estágios nos níveis 6 e 12."}</p>
          <Section number="01" title="VARIANTE E PERSONALIDADE"><PersonalityCards variant={v.variant} personality={v.personality} content={state.content} canEdit={canEdit} disabled={disabled} onChoose={kind => { setCatalogInstance(null); setCatalog(kind); }} /><Value label="RELAÇÃO DA PERSONALIDADE COM A INDIVIDUALIDADE">{field("personality_relationship", "Relação da personalidade com a Individualidade")}</Value></Section>
          <Section number="02" title="HABILIDADES BÁSICAS">{v.specialization ? <div className={`${styles["recordGrid"]} ${styles["basicGrid"]}`}>{resolvedBasicAbilities(v.specialization, state.basic_abilities).map(ability => <div className={styles["record"]} data-received={progression.level >= ability.level} key={ability.level}><header><span className={styles["eyebrow"]}>NÍVEL {ability.level}</span><small>{progression.level >= ability.level ? "RECEBIDA AUTOMATICAMENTE" : `FUTURA · NÍVEL ${ability.level}`}</small></header><h4>{ability.name}</h4><p><DescriptionText>{ability.description}</DescriptionText></p><AbilityDetails definition={ability} /></div>)}</div> : empty("Selecione uma especialização de combate.")}<p className={styles["basicNote"]}>Recebimento automático; escolha a alternativa quando houver.</p></Section>
          <Section number="03" title="HABILIDADES DO ENFOQUE"><FocusAbilityCards focus={v.focus} level={progression.level} /></Section>
          <Section number="04" title="HABILIDADES ESCOLHÍVEIS" action={button("chosen_abilities", "+ HABILIDADE")}>{cards("chosen_abilities", "Nenhuma habilidade selecionada.")}</Section>
          <Section number="05" title="TALENTOS" action={button("talents", "+ TALENTO")}>{cards("talents", "Nenhum talento selecionado.")}</Section>
        </>}
        {pageId === "techniques" && <>
          <div className={styles["three"]}>{readonly("PI MÁXIMO EM JOGO", individualityInPlay ?? "Pendente")}<section className={styles["piCommitmentCard"]}><span>PI RESERVADO</span><strong>{totalReserved ?? "Pendente"}</strong><small className={styles["piBreakdown"]}>Ativas: +{techniquePiCommitments.reserved ?? "pendente"} · Passivas: +{techniquePiCommitments.passive ?? "pendente"}</small>{field("individuality_reserved", "Ajuste manual", true)}</section>{readonly("PI MÁXIMO", piMaximum ?? "—")}</div>
          <Section number="01" title="TÉCNICAS" action={button("techniques", "+ NOVA TÉCNICA")}>{state.techniques.length ? <div className={styles["recordGrid"]}>{state.techniques.map((r,index) => {
            const raw=r.configuration?calculateTechnique(r,sheetTechniqueContext(state,descriptionValues,combat)):null;
            const calculated=raw?applyTechniqueFormulaOverrides(state,r.id,raw,descriptionValues):null;
            const output=calculated?{...calculated,pending:calculated.problems[0]?.message}:techniqueReadout(r,descriptionValues,combat);
            const rawSpaces=techniqueSpaces(r.grade,r.construction,state.qualities);
            const spaces=applyTechniqueSpaceFormulaOverrides(state,r.id,rawSpaces,descriptionValues,r.construction?.extras.reduce((n,item)=>n+item.spaces,0)??0,r.construction?.modifications.reduce((n,item)=>n+modificationDiscount(item,state.qualities),0)??0);
            const parameters=[
              {label:"AÇÃO",value:<DescriptionText>{output.action||"—"}</DescriptionText>},
              {label:"ALCANCE",value:<DescriptionText>{output.range||"—"}</DescriptionText>},
              {label:"PAGAMENTO",value:techniquePaymentReadout(calculated?.modes[0]?.cost ?? (r.configuration ? null : r.cost),r.configuration?.payment_kind,r.configuration?.maintenance_interval,r.payment)},
              {label:"DURAÇÃO",value:<DescriptionText>{output.duration||"—"}</DescriptionText>},
              {label:"RESISTÊNCIA",value:<DescriptionText>{calculated?.resolution==="resistance"?(calculated.dc===null?"Perícia · CD pendente":`Perícia · CD ${calculated.dc}`):r.resistance||"A registrar"}</DescriptionText>},
              {label:"RECARGA",value:<DescriptionText>{r.recharge||"A registrar"}</DescriptionText>},
            ];
            return <TechniqueCard key={r.id} number={`TÉCNICA ${String(index+1).padStart(2,"0")}`} name={r.name} grade={r.grade||"—"} subtitle={r.archetype||"Arquétipo não informado"} parameters={parameters} actions={canEdit?edit("techniques",r,r.name):undefined} footer={<>
              {r.construction&&<div className={styles["constructionLine"]}>Espaços: {spaces.used} usados · {spaces.free??"—"} livres de {spaces.total??"—"}.</div>}
              {output.pending&&<p className={styles["techniqueDescription"]}>{output.pending}</p>}
              {r.configuration?.payment_kind === "reserve" && findTechniqueArchetype(r.archetype)?.id !== "passiva" && <label className={styles["reserveToggle"]}><input type="checkbox" role="switch" checked={r.configuration.reserve_active ?? false} disabled={disabled} onChange={event => void sheet.save({ collection:"techniques", record:{ ...r, configuration:{ ...r.configuration!, reserve_active:event.target.checked } } })} /><span>Reserva ativa</span><small>{calculated?.modes[0]?.cost ?? "Pendente"} PI</small></label>}
              {findTechniqueArchetype(r.archetype)?.id === "passiva" && r.configuration?.passive_mode === "reserve" && <small className={styles["passiveReserve"]}>Reserva passiva: {calculated?.modes[0]?.cost ?? "Pendente"} PI</small>}
              {canEdit&&<button type="button" className={styles["detailsButton"]} onClick={()=>setEditor({collection:"techniques",record:r})} disabled={disabled}>VER DETALHES →</button>}
            </>}>
              {r.description&&<p className={styles["techniqueDescription"]}><DescriptionText>{r.description}</DescriptionText></p>}
              {calculated&&<TechniqueIntensityTable modes={calculated.modes} extremeConsequence={r.configuration?.extreme_consequence} paymentKind={r.configuration?.payment_kind} maintenanceInterval={r.configuration?.maintenance_interval} paymentText={r.payment} />}
              {output.area&&<p className={styles["techniqueDescription"]}><strong>Área:</strong> <DescriptionText>{output.area}</DescriptionText></p>}
            </TechniqueCard>;
          })}</div> : empty("Nenhuma técnica registrada.")}</Section>
        </>}
        {pageId === "progression" && <>
          <div className={styles["three"]}><section className={styles["resource"]}><h3>PONTOS DE TREINAMENTO</h3><div className={styles["two"]}>{readonly("DISPONÍVEL", formulaValue("progression.available_training_points",v.training_points_received-state.training_entries.reduce((n,r)=>n+r.points,0),descriptionValues)??"—")}<Value label="RECEBIDOS">{field("training_points_received", "Pontos de treinamento recebidos", true)}</Value></div></section><Value label="EXPERIÊNCIA ACUMULADA">{field("experience", "Experiência acumulada", true)}</Value><Value label="DINHEIRO">{field("money", "Dinheiro", true)}</Value></div>
          <div className={styles["wideColumns"]}><Section number="01" title="TREINAMENTOS" action={button("training_entries", "+ TREINAMENTO")}><table className={`${styles["dataTable"]} ${styles["trainingTable"]}`} aria-label="Treinamentos"><colgroup><col style={{width:"50.505%"}}/><col style={{width:"31.313%"}}/><col style={{width:"18.182%"}}/></colgroup><thead><tr><th>REGISTRO</th><th>CATEGORIA</th><th>PT GASTOS</th></tr></thead><tbody>{state.training_entries.map(r => { const needsAttribute = state.content.some(item => item.instance_id === r.id && item.catalog_item_id === individualidadesImproveAttributeTrainingId) && !r.attribute_increase; return <tr key={r.id}><td><button className={styles["textButton"]} disabled={disabled} onClick={() => setEditor({ collection: "training_entries", record: r })}>{r.name} {!disabled && <Pencil />}</button><TrainingDescription instanceId={r.id} content={state.content} />{needsAttribute && <small>Escolha o atributo para aplicar o aumento.</small>}</td><td>{r.category}</td><td>{r.points}{edit("training_entries", r, r.name)}</td></tr>; })}{Array.from({length:Math.max(0,4-state.training_entries.length)},(_,i)=><tr aria-hidden="true" key={`empty-${i}`}><td>—</td><td>—</td><td>—</td></tr>)}</tbody></table>{state.training_entries.length === 0 && <p className={styles["hint"]}>Nenhum treinamento registrado.</p>}</Section><Section number="02" title="ESCOLHAS DO PERSONAGEM"><div className={styles["record"]}><span className={styles["eyebrow"]}>TALENTOS E ESPECIALIZAÇÃO</span><h4>Gerencie suas escolhas</h4><Link className={styles["darkButton"] ?? ""} to="?page=options">ABRIR ESCOLHAS</Link></div></Section></div>
          <Section number="03" title="EQUIPAMENTO" action={button("equipment", "+ EQUIPAMENTO")}><table className={`${styles["dataTable"]} ${styles["inventoryTable"]}`} aria-label="Equipamento"><colgroup>{[400,176,176,224,224].map((w,i)=><col key={i} style={{width:`${w/12}%`}}/>)}</colgroup><thead><tr><th>ITEM</th><th>QTD.</th><th>PESO</th><th>ESTADO</th><th>OBSERVAÇÃO</th></tr></thead><tbody>{state.equipment.map(r => <tr key={r.id}><td><button className={styles["textButton"]} disabled={disabled} onClick={() => { setCatalogInstance(r.id); setCatalog("equipment"); }}>{r.name} ▾</button></td>{([ ["quantity", "Quantidade"], ["weight", "Peso"], ["status", "Estado"], ["notes", "Observação"] ] as const).map(([key, label]) => <td key={key}><InlineField label={`${label} de ${r.name}`} value={r[key]} numeric={key === "quantity" || key === "weight"} integer={key === "quantity"} disabled={disabled} onDirty={sheet.markDirty} onSave={value => sheet.save({ collection: "equipment", record: { ...r, [key]: value === null && (key === "status" || key === "notes") ? "" : value } } as IndividualidadesSheetChange)} /></td>)}</tr>)}{Array.from({length:Math.max(0,4-state.equipment.length)},(_,i)=><tr aria-hidden="true" key={`empty-${i}`}>{[0,1,2,3,4].map(c=><td key={c}>—</td>)}</tr>)}</tbody></table>{state.equipment.length === 0 && <p className={styles["hint"]}>Nenhum equipamento registrado.</p>}</Section>
          <div className={styles["wideColumns"]}><Section number="04" title="ANOTAÇÕES DE CAMPANHA"><Value label="LEMBRETES">{field("notes", "Anotações de campanha", false, true)}</Value></Section><Section number="05" title="SOCIAL"><Value label="POPULARIDADE">{field("popularity", "Popularidade", true)}</Value><Value label="PONTOS DE SUCESSO">{field("success_points", "Pontos de sucesso", true)}</Value></Section></div>
        </>}
        <footer>INDIVIDUALIDADES / {page.label}</footer>
      </div>
    </article>
    {editor?.collection === "techniques" ? <TechniqueDialog record={state.techniques.find(r => r.id === editor.record?.["id"])} state={state} sheetId={sheetId} userId={userId} combat={combat} busy={sheet.busy} onClose={() => setEditor(null)} onSave={sheet.save} onRetry={sheet.retry} onDirty={sheet.markDirty} onClean={sheet.markClean} /> : editor && <RecordDialog {...editor} content={state.content} official={state.content.some(content => content.instance_id === editor.record?.["id"] && content.origin === "OFFICIAL")} busy={sheet.busy} onClose={() => setEditor(null)} onSave={sheet.save} {...(editor.collection === "damage_defenses" && editor.record ? { onDelete: () => sheet.save({ collection: "damage_defenses", removeId: String(editor.record!["id"]) } as IndividualidadesSheetChange) } : {})} />}
    {damageTypeSelector && <DamageTypeSelectorDialog defenses={state.damage_defenses} busy={sheet.busy} onClose={() => setDamageTypeSelector(false)} onSelect={async record => { const saved=await sheet.save({ collection:"damage_defenses", record }); if(saved){setDamageTypeSelector(false);setEditor({collection:"damage_defenses",record});} return saved; }} />}
    {catalog && <CatalogDialog instanceId={catalogInstance} kind={catalog} sheetId={sheetId} userId={userId} state={state} busy={sheet.busy} onClose={() => setCatalog(null)} onSave={sheet.save} />}
    {combatChoice && <CombatChoiceDialog basics={state.basic_abilities} initialStep={combatChoice} specialization={v.specialization} busy={sheet.busy} onClose={() => setCombatChoice(null)} onSave={sheet.save} onRetry={sheet.retry} />}
  </DescriptionValues>;
}
