import type { ReactNode } from "react";
import { DescriptionText } from "./DescriptionText";
import type { calculateTechnique } from "@individualidades/domain/systems/individualidades";
import styles from "./TechniqueCard.module.css";

export type TechniqueCardParameter = { label: string; value: ReactNode };

export function techniquePaymentReadout(cost: number | null | undefined, paymentKind: string | null | undefined, maintenanceInterval: string | null | undefined, paymentText: string | null | undefined) {
  if (cost === null || cost === undefined) return "Pendente";
  if (paymentKind === "consumption") return `Consumo · ${cost} PI`;
  if (paymentKind === "reserve") return `Reserva · ${cost} PI`;
  if (paymentKind === "continuous") return maintenanceInterval?.trim()
    ? `Contínuo · ${cost} PI / ${maintenanceInterval.trim()}`
    : `Contínuo · ${cost} PI · intervalo pendente`;
  if (paymentKind === "manual" || paymentText?.trim()) return `${paymentText?.trim() || "Manual"} · ${cost} PI`;
  return `${cost} PI`;
}

export function TechniqueCard({
  number,
  name,
  grade,
  subtitle,
  parameters,
  actions,
  children,
  footer,
}: {
  number: string;
  name: string;
  grade: string;
  subtitle?: ReactNode;
  parameters: TechniqueCardParameter[];
  actions?: ReactNode;
  children?: ReactNode;
  footer?: ReactNode;
}) {
  return <article className={styles["card"]}>
    <header className={styles["header"]}>
      <div className={styles["identity"]}><span>{number}</span><h3>{name}</h3>{subtitle && <p>{subtitle}</p>}</div>
      <div className={styles["headerActions"]}>{actions}<div className={styles["grade"]}><span>GRAU</span><strong>{grade || "—"}</strong></div></div>
    </header>
    <dl className={styles["parameters"]}>{parameters.map(parameter => <div key={parameter.label}><dt>{parameter.label}</dt><dd>{parameter.value || "—"}</dd></div>)}</dl>
    {children && <div className={styles["content"]}>{children}</div>}
    {footer && <footer className={styles["footer"]}>{footer}</footer>}
  </article>;
}

export function TechniqueIntensityTable({ modes, extremeConsequence, paymentKind, maintenanceInterval, paymentText }: {
  modes: ReturnType<typeof calculateTechnique>["modes"];
  extremeConsequence?: string | null | undefined;
  paymentKind?: string | null | undefined;
  maintenanceInterval?: string | null | undefined;
  paymentText?: string | null | undefined;
}) {
  if (!modes.length) return null;
  const fixed = modes.length === 1 && modes[0]?.name === "Fixa";
  return <table className={styles["intensities"]} aria-label={fixed ? "Resultado fixo da Técnica" : "Intensidades da Técnica"}>
    <caption>{fixed ? "RESULTADO FIXO · CALCULADO" : "INTENSIDADE · RESULTADOS CALCULADOS"}</caption>
    <thead><tr><th scope="col">{fixed ? "FIXO" : "INTENSIDADE"}</th><th scope="col">RESULTADO</th><th scope="col">PAGAMENTO</th></tr></thead>
    <tbody>{modes.map(mode => <tr key={mode.id}>
      <th scope="row">{mode.name}</th>
      <td><DescriptionText>{mode.benefit || "Pendente"}</DescriptionText></td>
      <td>{techniquePaymentReadout(mode.cost, paymentKind, maintenanceInterval, paymentText)}
        {mode.id === "extreme" && <small> + {extremeConsequence || "consequência pendente"}</small>}
        {mode.extraCosts.length > 0 && <small> + {mode.extraCosts.join(" + ")}</small>}
      </td>
    </tr>)}</tbody>
  </table>;
}
