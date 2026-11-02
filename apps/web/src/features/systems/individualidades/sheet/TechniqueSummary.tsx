import { useEffect, useState, type ReactNode } from "react";
import { calculateTechnique, modificationDiscount, techniqueSpaces } from "@individualidades/domain/systems/individualidades";
import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import type { TechniqueDraft } from "./techniqueEditorState";
import { DescriptionText } from "./DescriptionText";
import { TechniqueCard, TechniqueIntensityTable, techniquePaymentReadout } from "./TechniqueCard";
import styles from "./TechniqueDialog.module.css";

export function TechniqueSummary({ draft, state, calculation, spaceBudget, children }: {
  draft: TechniqueDraft; state: IndividualidadesEditableSheet; calculation: ReturnType<typeof calculateTechnique>; spaceBudget?: { total: number | null; used: number; free: number | null; additional?: number | null; discount?: number }; children?: ReactNode;
}) {
  const [open,setOpen]=useState(()=>window.innerWidth>=900);
  useEffect(()=>{const resize=()=>setOpen(window.innerWidth>=900);window.addEventListener("resize",resize);return()=>window.removeEventListener("resize",resize);},[]);
  const budget=spaceBudget ?? techniqueSpaces(draft.grade,draft.construction,state.qualities);
  const extra=spaceBudget?.additional ?? draft.construction?.extras.reduce((n,e)=>n+e.spaces,0) ?? 0;
  const discount=spaceBudget?.discount ?? draft.construction?.modifications.reduce((n,m)=>n+modificationDiscount(m,state.qualities),0) ?? 0;
  const c=calculation;
  const resolution=c.resolution;
  const parameters=[
    {label:"AÇÃO",value:c.action},
    {label:"ALCANCE",value:c.range},
    {label:"PAGAMENTO",value:techniquePaymentReadout(c.modes[0]?.cost,draft.configuration?.payment_kind,draft.configuration?.maintenance_interval,draft.payment)},
    {label:"DURAÇÃO",value:c.duration},
    {label:"RESISTÊNCIA",value:resolution==="resistance"?(c.dc===null?"Perícia · CD pendente":`Perícia · CD ${c.dc}`):draft.resistance||"A registrar"},
    {label:"RECARGA",value:draft.recharge||"A registrar"},
  ];
  return <aside className={`${styles["summary"]} ${styles["md02Summary"]}`} aria-label="Resumo da Técnica" id="technique-summary">
    <details open={open} onToggle={e=>setOpen(e.currentTarget.open)} className={styles["summaryDisclosure"]}><summary>Resumo · {draft.name||"Nova Técnica"}</summary>
      <TechniqueCard number="TÉCNICA · PRÉVIA" name={draft.name||"Nova Técnica"} grade={draft.grade||"—"} subtitle={c.archetype?.name||"Arquétipo pendente"} parameters={parameters}>
        {draft.description&&<p className={styles["hint"]}><DescriptionText>{draft.description}</DescriptionText></p>}
        <TechniqueIntensityTable modes={c.modes} extremeConsequence={draft.configuration?.extreme_consequence} paymentKind={draft.configuration?.payment_kind} maintenanceInterval={draft.configuration?.maintenance_interval} paymentText={draft.payment} />
        {c.attributeKey&&<p className={styles["hint"]}>{c.attributeKey} {c.attribute} · PROF +{c.proficiency} · {c.mastery===null?"Maestria pendente":c.mastery===0?"Maestria 0":`Maestria +${c.mastery}`}{c.die!==null?` · DP d${c.die}`:""}</p>}
        {c.additional.map(a=><p key={a.name}><strong>{a.name}:</strong> {a.value}</p>)}
      </TechniqueCard>
      <details className={styles["calculationDetails"]}><summary>Ver cálculo</summary>{c.modes.map(m=><p key={m.id}><strong>{m.name}:</strong> {m.calculation}</p>)}<p>Arredondamento para baixo no resultado final. Dano normal da arma e bônus externos não são multiplicados{c.archetype?.id === "passiva" ? " pelo resultado fixo" : " pela Intensidade"}.</p></details>
      <h3>ESPAÇOS · CONSTRUÇÃO</h3><dl className={`${styles["budget"]} ${styles["fullBudget"]}`} aria-live="polite">{[["BASE",/^G[1-5]$/.test(draft.grade)?Number(draft.grade[1]):draft.grade==="G0"?0:null],["ADICIONAIS",draft.grade?extra:null],["TOTAL",budget.total],["USADOS",budget.total===null?null:budget.used],["DESCONTOS",draft.grade?discount:null],["LIVRES",budget.free]].map(([label,value])=><div key={label}><dt>{label}</dt><dd data-negative={typeof value==="number"&&value<0}>{value??"Pendente"}</dd></div>)}</dl>
      {draft.grade==="G0"&&<p>Manifestação Instintiva · 0 PT · sem Espaços-base.</p>}
      {budget.free!==null&&budget.free<0&&<p role="alert">Faltam {-budget.free} Espaços. Revise as escolhas ou sua capacidade registrada.</p>}
      {children}
    </details>
  </aside>;
}
