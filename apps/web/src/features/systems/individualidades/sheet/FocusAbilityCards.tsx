import { DescriptionText } from "./DescriptionText";
import { combatLabels, type CombatFocus } from "./combatChoices";
import { focusAbilities } from "./focusAbilities";
import styles from "./EditableSheet.module.css";

export function FocusAbilityCards({ focus, level }: { focus: CombatFocus | null; level: number }) {
  return <div className={`${styles["three"]} ${styles["basicGrid"]}`} aria-label="Habilidades do enfoque">
    {(focus ? focusAbilities[focus] : [
      { title: "Inicial", level: 1, description: "" },
      { title: "Avançado", level: 6, description: "" },
      { title: "Máximo", level: 12, description: "" },
    ]).map(ability => <section className={styles["record"]} aria-label={`Enfoque ${ability.title}`} data-received={!!focus && level >= ability.level} key={ability.level}>
      <header><span className={styles["eyebrow"]}>NÍVEL {ability.level}</span><small>{!focus ? "ENFOQUE PENDENTE" : level >= ability.level ? "RECEBIDA AUTOMATICAMENTE" : `FUTURA · NÍVEL ${ability.level}`}</small></header>
      <h4>{ability.title}</h4>
      {focus && <span className={styles["eyebrow"]}>{combatLabels[focus]}</span>}
      <p><DescriptionText>{focus ? ability.description : "Selecione seu enfoque principal."}</DescriptionText></p>
    </section>)}
  </div>;
}
