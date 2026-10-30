import { useEffect, useRef, useState } from "react";
import type { IndividualidadesSheetChange, IndividualidadesOfficialAbility } from "@individualidades/contracts/systems/individualidades";
import { resolvedBasicAbilities } from "./resolvedBasicAbilities";
import { combatSpecializations, combatFocusChoices, combatLabels, type CombatSpecialization, type CombatFocus } from "./combatChoices";
import styles from "./CatalogDialog.module.css";
import choices from "./CombatChoiceDialog.module.css";

export function CombatChoiceDialog({ initialStep, specialization, basics = [], busy, onClose, onSave, onRetry }: {
  initialStep: "specialization" | "focus";
  specialization: CombatSpecialization | null;
  basics?: IndividualidadesOfficialAbility[];
  busy: boolean;
  onClose: () => void;
  onSave: (change: IndividualidadesSheetChange) => Promise<boolean>;
  onRetry: () => Promise<boolean>;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const returnFocus = useRef(document.activeElement as HTMLElement | null);
  const [selected, setSelected] = useState(specialization);
  const [step, setStep] = useState(initialStep === "focus" && specialization ? "focus" : "specialization");
  const [submitting, setSubmitting] = useState(false);
  const [failed, setFailed] = useState(false);
  const heading = useRef<HTMLHeadingElement>(null);
  const disabled = busy || submitting || failed;
  useEffect(() => { const element = dialog.current; element?.showModal(); return () => { element?.close(); queueMicrotask(() => returnFocus.current?.focus()); }; }, []);
  useEffect(() => { heading.current?.focus(); }, [step]);
  async function choose(focus: CombatFocus) {
    if (!selected || disabled || !combatFocusChoices[selected].some(option => option.id === focus)) return;
    setSubmitting(true);
    try { if (await onSave({ values: { specialization: selected, focus } })) onClose(); else setFailed(true); }
    catch { setFailed(true); }
    finally { setSubmitting(false); }
  }
  async function retry() {
    setSubmitting(true);
    try { if (await onRetry()) onClose(); }
    finally { setSubmitting(false); }
  }
  return <dialog ref={dialog} className={styles["dialog"]} data-mode="compact" aria-labelledby="combat-choice-title" onCancel={event => { event.preventDefault(); if (!submitting) onClose(); }}>
    <header className={styles["header"]}><span>{step === "focus" && selected ? `${combatLabels[selected].toLocaleUpperCase("pt-BR")} / PROGRESSÃO` : "FICHA / PROGRESSÃO DE COMBATE"}</span><h2 ref={heading} tabIndex={-1} id="combat-choice-title">{step === "specialization" ? "ESCOLHER ESPECIALIZAÇÃO" : "ESCOLHER ENFOQUE PRINCIPAL"}</h2><button type="button" aria-label="Fechar seleção de combate" disabled={submitting} onClick={onClose}>×</button></header>
    <div className={choices["options"]}>
      {step === "specialization" ? combatSpecializations.map(id => <section key={id} className={choices["option"]}>
        <div><span>BÁSICAS VINCULADAS À ESPECIALIZAÇÃO</span><h3>{combatLabels[id]}</h3><p>Nível 1: {resolvedBasicAbilities(id, basics)[0]?.name}. Seis básicas nos níveis 1, 3, 5, 7, 9 e 12.</p></div>
        <button type="button" disabled={disabled} onClick={() => { setSelected(id); setStep("focus"); }}>USAR {combatLabels[id].toLocaleUpperCase("pt-BR")}</button>
      </section>) : selected && combatFocusChoices[selected].map(option => <section key={option.id} className={choices["option"]}>
        <div><span>ESTÁGIOS INICIAL · N1 / AVANÇADO · N6 / MÁXIMO · N12</span><h3>{combatLabels[option.id]}</h3><p>{option.description}</p></div>
        <button type="button" disabled={disabled} onClick={() => void choose(option.id)}>ESCOLHER {combatLabels[option.id].toLocaleUpperCase("pt-BR")}</button>
      </section>)}
    </div>
    {failed && <p className={styles["error"]} role="alert">Não foi possível confirmar a escolha. <button type="button" disabled={submitting} onClick={() => void retry()}>Tentar novamente</button></p>}
    <footer className={choices["footer"]}>
      {step === "focus" && <button type="button" disabled={disabled} onClick={() => setStep("specialization")}>← VOLTAR</button>}
      <p>{step === "specialization" ? "Depois, escolha o enfoque principal. As duas escolhas serão salvas ao concluir." : "Escolha um enfoque no nível 1. Seus estágios chegam nos níveis 6 e 12 e se acumulam, salvo substituição expressa."} Trocar escolhas mantém habilidades e talentos registrados; revise a compatibilidade com a mesa.</p>
    </footer>
  </dialog>;
}
