import { useMemo, useState } from "react";
import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { ModalDialog } from "../../../../shared/ui/ModalDialog";
import styles from "./CatalogDialog.module.css";
import { damageTypes } from "./techniqueEditorState";

const descriptions: Record<(typeof damageTypes)[number], string> = {
  "Ácido": "Substâncias corrosivas.",
  "Corte": "Armas afiadas e garras.",
  "Eletricidade": "Descargas elétricas.",
  "Energia": "Manifestações de energia, como ondas de choque ou variações térmicas.",
  "Interno": "Dano dentro do corpo.",
  "Fogo": "Calor e chamas.",
  "Frio": "Baixas temperaturas.",
  "Contusão": "Impactos, explosões, quedas e ataques sônicos.",
  "Mental": "Efeitos que atingem a mente.",
  "Necrótico": "Necrose.",
  "Perfuração": "Pontas, projéteis e mordidas.",
  "Veneno": "Toxinas naturais ou produzidas.",
  "Verdadeiro": "Ignora resistência e redução.",
};

export function DamageTypeSelectorDialog({ defenses, busy, onClose, onSelect }: {
  defenses: IndividualidadesEditableSheet["damage_defenses"];
  busy: boolean;
  onClose: () => void;
  onSelect: (record: IndividualidadesEditableSheet["damage_defenses"][number]) => Promise<boolean>;
}) {
  const [query, setQuery] = useState("");
  const existing = useMemo(() => new Set(defenses.map(item => item.context.trim().toLocaleLowerCase("pt-BR"))), [defenses]);
  const visible = damageTypes.filter(type => `${type} ${descriptions[type]}`.toLocaleLowerCase("pt-BR").includes(query.trim().toLocaleLowerCase("pt-BR")));

  async function choose(context: (typeof damageTypes)[number]) {
    const record = { id: crypto.randomUUID(), context, rd: 0, resistant: false, immune: false };
    if (await onSelect(record)) onClose();
  }

  return <ModalDialog size="standard" className={styles["dialog"]} labelledBy="damage-type-title" mode="compact" dismissible={!busy} onRequestClose={onClose}>
    <header className={styles["header"]}><span>INDIVIDUALIDADES / DEFESAS</span><h2 id="damage-type-title">Adicionar tipo de dano</h2><button type="button" aria-label="Fechar seletor" disabled={busy} onClick={onClose}>×</button></header>
    <div className={styles["damageTypeIntro"]}><span>LIVRO DO JOGADOR · §7.12</span><p>Escolha um tipo para adicionar à ficha. Depois você poderá ajustar RD, Resistência e Imunidade.</p></div>
    <label className={styles["damageTypeSearch"]}>Buscar tipo de dano<input type="search" autoFocus placeholder="Ex.: fogo, impacto, toxina" value={query} onChange={event => setQuery(event.target.value)} /></label>
    <div className={styles["damageTypeList"]} aria-label="Tipos de dano do livro">
      {visible.map(type => {
        const added = existing.has(type.toLocaleLowerCase("pt-BR"));
        return <button key={type} type="button" className={styles["damageTypeOption"]} disabled={busy || added} onClick={() => void choose(type)}>
          <span><strong>{type}</strong><small>{descriptions[type]}</small></span><b>{added ? "Adicionado" : "＋"}</b>
        </button>;
      })}
      {visible.length === 0 && <p className={styles["damageTypeEmpty"]}>Nenhum tipo encontrado.</p>}
    </div>
    <footer className={styles["footer"]}><span>{visible.length} tipos do livro</span><div><button type="button" disabled={busy} onClick={onClose}>Cancelar</button></div></footer>
  </ModalDialog>;
}
