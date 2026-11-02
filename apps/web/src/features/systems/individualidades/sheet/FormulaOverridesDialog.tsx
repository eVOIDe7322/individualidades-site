import { useMemo, useState } from "react";
import { progressionFromExperience } from "@individualidades/domain/systems/individualidades";
import { applyCalculationFormula } from "@individualidades/domain/systems/individualidades";
import { individualidadesCalculationFormulasSchema, type IndividualidadesEditableSheet, type IndividualidadesSheetChange } from "@individualidades/contracts/systems/individualidades";
import shared from "./CatalogDialog.module.css";
import styles from "./TechniqueDialog.module.css";
import { formulaTargets } from "./formulaTargets";
import { formulaValue, sheetBaseFormulaVariables, sheetFormulaVariables } from "./formulaOverrides";
import { ModalDialog } from "../../../../shared/ui/ModalDialog";

export function FormulaOverridesDialog({state,busy,onClose,onSave}:{state:IndividualidadesEditableSheet;busy:boolean;onClose:()=>void;onSave:(change:IndividualidadesSheetChange)=>Promise<boolean>}) {
  const [draft,setDraft]=useState(state.calculation_formulas??[]),[saving,setSaving]=useState(false),[error,setError]=useState("");
  const effectiveState=useMemo(()=>({...state,calculation_formulas:draft}),[state,draft]);
  const targets=useMemo(()=>formulaTargets(effectiveState),[effectiveState]);
  const byKey=new Map(draft.map(item=>[item.key,item.formula]));
  const base=progressionFromExperience(state.values.experience);
  const baseVariables=sheetBaseFormulaVariables(effectiveState,base.proficiency,base.level);
  const attributeVariables=sheetFormulaVariables(effectiveState,base.proficiency,base.level);
  const level=formulaValue(effectiveState,"progression.level",base.level,attributeVariables)??base.level;
  const proficiency=formulaValue(effectiveState,"progression.proficiency",base.proficiency,{...attributeVariables,NVL:level})??base.proficiency;
  const variables=sheetFormulaVariables(effectiveState,proficiency,level);
  function update(key:string,value:string){setDraft(previous=>{const next=previous.filter(item=>item.key!==key);if(value.trim())next.push({key,formula:value});return next.sort((a,b)=>a.key.localeCompare(b.key));});setError("");}
  async function submit(event:React.FormEvent){event.preventDefault();const parsed=individualidadesCalculationFormulasSchema.safeParse(draft);if(!parsed.success){setError("Revise as fórmulas e use somente uma expressão entre chaves.");return;}for(const item of parsed.data){const target=targets.find(option=>option.key===item.key);const formulaVariables=target?.group==="Atributos"?baseVariables:variables;if(!target||(target.automatic!==null&&applyCalculationFormula(item.formula,target.automatic,formulaVariables).invalid)){setError(target?`Fórmula inválida ou valor pendente em “${target.label}”. Confira os nomes e a operação.`:"Uma fórmula aponta para um valor que não está mais disponível.");return;}}setSaving(true);try{if(await onSave({calculation_formulas:parsed.data}))onClose();else setError("Não foi possível salvar as fórmulas. Tente novamente.");}catch{setError("Não foi possível salvar as fórmulas. Tente novamente.");}finally{setSaving(false);}}
  const groups=["Atributos","Progressão","Recursos","Perícias","Combate"];
  const techniqueTargets=targets.filter(target=>target.group==="Técnicas");
  function targetRow(target:typeof targets[number],label=target.label){
    const formula=byKey.get(target.key)??"",formulaVariables=target.group==="Atributos"?baseVariables:variables,evaluated=formula?applyCalculationFormula(formula,target.automatic,formulaVariables):{value:target.automatic,invalid:false},candidate=evaluated.value,invalid=Boolean(formula&&evaluated.invalid);
    return <label className={styles["formulaTarget"]} key={target.key}><span><strong>{label}</strong><small>Padrão: {target.automatic===null?"Pendente":target.automatic}{invalid?" · fórmula inválida":formula?` · resultado ${candidate??"Pendente"}`:" · automático"}</small></span><input aria-label={`Fórmula: ${label}`} value={formula} maxLength={260} placeholder="Automático · ex.: {AUTO + 2}" disabled={busy||saving} onChange={event=>update(target.key,event.target.value)}/>{formula&&<button type="button" aria-label={`Restaurar padrão: ${label}`} disabled={busy||saving} onClick={()=>update(target.key,"")}>Restaurar</button>}</label>;
  }
  return <ModalDialog size="large" className={shared["dialog"]} mode="create" labelledBy="formula-title" dismissible={!busy&&!saving} onRequestClose={onClose}>
    <form onSubmit={event=>void submit(event)}><header className={shared["header"]}><span>AJUSTES COM A MESA / FÓRMULAS DA FICHA</span><h2 id="formula-title">Editar cálculos</h2><button type="button" aria-label="Fechar fórmulas" disabled={busy||saving} onClick={onClose}>×</button></header>
      <p className={styles["intro"]}>Deixe em branco para usar o cálculo padrão. Expressões usam chaves, por exemplo <code>{"{AUTO + 2}"}</code>. AUTO é o resultado padrão; também pode usar FOR, VEL, INT, CAR, CON, TEC, POD, PROF, NVL e XP. A ficha inteira usa estas fórmulas.</p>
      <div className={styles["formulaTargets"]}>
        {groups.map(group=>{const entries=targets.filter(target=>target.group===group);if(!entries.length)return null;return <details key={group} open><summary>{group}<span>{entries.length} valores</span></summary><div>{entries.map(target=>targetRow(target))}</div></details>;})}
        {techniqueTargets.length>0&&<details open><summary>Técnicas<span>{state.techniques.length} fichas</span></summary><div>{state.techniques.map(technique=>{const prefix=`technique:${technique.id}:`,entries=techniqueTargets.filter(target=>target.key.startsWith(prefix));if(!entries.length)return null;return <details key={technique.id}><summary>{technique.name||"Técnica sem nome"}<span>{entries.length} valores</span></summary><div>{entries.map(target=>targetRow(target,target.label.replace(`${technique.name} · `,"")))}</div></details>;})}</div></details>}
      </div>
      {error&&<p role="alert" className={styles["error"]}>{error}</p>}
      <footer className={shared["footer"]}><button type="button" disabled={busy||saving} onClick={onClose}>Cancelar</button><button className={shared["primary"]} disabled={busy||saving}>{saving?"Salvando…":"Salvar fórmulas"}</button></footer>
    </form>
  </ModalDialog>;
}
