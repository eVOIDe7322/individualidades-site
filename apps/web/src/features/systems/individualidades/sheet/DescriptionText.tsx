import { createContext, useContext, useId, useState } from "react";
import { calculateDescription, type DescriptionVariables } from "@individualidades/domain/systems/individualidades";
import styles from "./DescriptionText.module.css";

export const DescriptionValues = createContext<DescriptionVariables | null>(null);

function Calculation({ expression, values }: { expression: string; values: DescriptionVariables }) {
  const id = useId();
  const [dismissed, setDismissed] = useState(false);
  const [position, setPosition] = useState<{ left: number; top?: number; bottom?: number }>({left:8,top:8});
  function reveal(element: HTMLElement) {
    const rect = element.getBoundingClientRect();
    const width = Math.min(360, window.innerWidth * .7);
    setPosition({left:Math.max(8, Math.min(rect.left, window.innerWidth - width - 8)), ...(rect.top > 150 ? {bottom: window.innerHeight - rect.top + 6} : {top:rect.bottom + 6})});
    setDismissed(false);
  }
  const calculation = calculateDescription(expression, values);
  if (!calculation) return <>{`{${expression}}`}</>;
  return <span className={styles["calculation"]} tabIndex={0} aria-describedby={id} data-dismissed={dismissed} onMouseEnter={event => reveal(event.currentTarget)} onFocus={event => reveal(event.currentTarget)} onKeyDown={event => { if (event.key === "Escape") { event.preventDefault(); event.stopPropagation(); setDismissed(true); } }}>
    {calculation.result}
    <span className={styles["tooltip"]} style={position} id={id} role="tooltip">{calculation.expanded} = {calculation.result}</span>
  </span>;
}

export function DescriptionText({ children }: { children: string | null | undefined }) {
  const values = useContext(DescriptionValues);
  if (!values || !children) return <>{children}</>;
  return <>{children.split(/(\{[^}]*\})/g).map((part, index) => part.startsWith("{") && part.endsWith("}") ? <Calculation key={index} expression={part.slice(1,-1)} values={values} /> : part)}</>;
}
