// UX names only. Definitions/costs come from the existing, versioned content catalog.
export const modificationIntents = [
  { name: "Aumentar alcance", names: ["Alcance ampliado"], summary: "Leve o efeito mais longe." },
  { name: "Aumentar potência", names: ["Potência aumentada"], summary: "Reforce a potência do efeito rolado." },
  { name: "Afetar uma área", names: ["Área"], summary: "Aplique o efeito em uma região." },
  { name: "Adicionar duração", names: ["Duração curta", "Duração significativa"], summary: "Mantenha um benefício por mais tempo." },
  { name: "Alterar ação", names: ["Reação", "Ação Bônus", "Automática", "Ação Independente"], summary: "Escolha outra forma de ativação." },
  { name: "Precisão e impacto", names: ["Precisão", "Perfuração", "Rajada"], summary: "Acerte melhor, perfure ou divida os golpes." },
  { name: "Alvos e controle", names: ["Empurrão pequeno", "Alvo adicional limitado", "Proteção de aliado", "Controle amplo"], summary: "Mude quem é afetado e como." },
  { name: "Movimento", names: ["Movimento breve", "Mobilidade adicional"], summary: "Acrescente um percurso ao efeito." },
  { name: "Condições", names: ["Condição Fraca", "Condição relevante", "Condição Excepcional"], summary: "Escolha o impacto da condição." },
  { name: "Ampliar uma área", names: ["Grande área"], summary: "Aumente uma área existente." },
  { name: "Outras formas de usar", names: ["Reação Repetível", "Versatilidade elevada"], summary: "Repita uma reação ou varie o resultado." },
] as const;
export const simpleModificationName = (name: string) => modificationIntents.slice(0, 3).find(i => (i.names as readonly string[]).includes(name))?.name ?? name;
export const searchModificationText = (s: string) => s.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLocaleLowerCase("pt-BR");
