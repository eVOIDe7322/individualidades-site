import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { DescriptionText } from "./DescriptionText";
import styles from "./EditableSheet.module.css";

type Props = {
  variant: string | null;
  personality: string | null;
  content: IndividualidadesEditableSheet["content"];
  canEdit: boolean;
  disabled: boolean;
  onChoose: (kind: "variant" | "personality") => void;
};
// Formatting only: these descriptions never apply modifiers or consume uses.
const paragraphs = (text: string) => text.replace(/\s+- (?=[A-Za-zÀ-ÖØ-öø-ÿ])/g, "\n- ");

export function PersonalityCards({ variant, personality, content, canEdit, disabled, onChoose }: Props) {
  const variantDefinition = content.find(item => item.content_type === "variant")?.definition;
  const personalityDefinition = content.find(item => item.content_type === "personality")?.definition;
  const ability = personalityDefinition?.details["ability"]?.trim() ?? "";
  const separator = ability.indexOf(" - ");
  const abilityName = separator > 0 ? ability.slice(0, separator) : "Habilidade vinculada";
  const abilityDescription = separator > 0 ? ability.slice(separator + 3) : ability;
  return <div className={styles["personalityCards"]}>
    <section className={styles["choiceCard"]} aria-label="Variante pessoal">
      <span className={styles["choiceLabel"]}>VARIANTE PESSOAL</span>
      <h4>{variant || "Selecionar variante"}</h4>
      <h5>BENEFÍCIOS</h5>
      <p><DescriptionText>{variantDefinition ? paragraphs(variantDefinition.description) : "—"}</DescriptionText></p>
      {canEdit && <footer><button className={styles["darkButton"]} disabled={disabled} onClick={() => onChoose("variant")}>{variant ? "ALTERAR VARIANTE" : "SELECIONAR VARIANTE"}</button></footer>}
    </section>
    <section className={styles["choiceCard"]} aria-label="Personalidade">
      <span className={styles["choiceLabel"]}>PERSONALIDADE</span>
      <h4>{personality || "Selecionar personalidade"}</h4>
      {personalityDefinition?.details["trait"] && <p className={styles["personalityTrait"]}><DescriptionText>{personalityDefinition.details["trait"]}</DescriptionText></p>}
      <h5>PASSIVOS E CONDIÇÕES</h5>
      <p><DescriptionText>{personalityDefinition ? paragraphs(personalityDefinition.details["passives"] || personalityDefinition.description) : "—"}</DescriptionText></p>
      {canEdit && <footer><button className={styles["darkButton"]} disabled={disabled} onClick={() => onChoose("personality")}>{personality ? "ALTERAR PERSONALIDADE" : "SELECIONAR PERSONALIDADE"}</button></footer>}
    </section>
    <section className={`${styles["choiceCard"]} ${styles["personalityAbility"]}`} aria-label="Habilidade da personalidade">
      <span className={styles["choiceLabel"]}>HABILIDADE DA PERSONALIDADE</span>
      <h4>{ability ? abilityName : "Nenhuma habilidade selecionada"}</h4>
      {ability && <p><DescriptionText>{abilityDescription}</DescriptionText></p>}
      {(["activation", "frequency", "range", "duration", "resource", "resistance"] as const).map(key => personalityDefinition?.details[key] ? <p key={key}><DescriptionText>{personalityDefinition.details[key]}</DescriptionText></p> : null)}
    </section>
  </div>;
}
