import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";

export type CombatSpecialization = NonNullable<IndividualidadesEditableSheet["values"]["specialization"]>;
export type CombatFocus = NonNullable<IndividualidadesEditableSheet["values"]["focus"]>;
export const combatLabels = { ofensiva: "Ofensiva", tatica: "Tática", suporte: "Suporte", vanguarda: "Vanguarda", duelista: "Duelista", artilheiro: "Artilheiro", atirador: "Atirador", escaramucador: "Flanqueador", controlador: "Controlador", guardiao: "Guardião", amparador: "Amparador", estrategista: "Estrategista" } as const;
export const combatSpecializations = ["ofensiva", "tatica", "suporte"] as const;
// Current V1.0, §4.2, p. 27. The stored focus ID escaramucador remains a compatibility key for existing sheets.
export const combatFocusChoices = {
  ofensiva: [
    { id: "vanguarda", description: "Mantenha a pressão e use o impacto dos ataques para abrir espaço." },
    { id: "duelista", description: "Leia o adversário e aproveite aberturas em um confronto direto." },
    { id: "artilheiro", description: "Prepare setores de fogo e crie condições para o grupo atravessar o confronto." },
  ],
  tatica: [
    { id: "atirador", description: "Acompanhe alvos e prepare o momento de disparar." },
    { id: "escaramucador", description: "Alterne aproximação e retirada para escolher onde o confronto acontece." },
    { id: "controlador", description: "Restrinja rotas e domine o posicionamento por manobras, obstáculos e meios disponíveis." },
  ],
  suporte: [
    { id: "guardiao", description: "Assuma riscos para proteger e reduzir os impactos recebidos." },
    { id: "amparador", description: "Retire aliados de perigo e acompanhe sua recuperação." },
    { id: "estrategista", description: "Organize recursos e oportunidades de ação para o grupo." },
  ],
} as const satisfies Record<CombatSpecialization, readonly { id: CombatFocus; description: string }[]>;
