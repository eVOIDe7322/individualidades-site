import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";

export type CombatSpecialization = NonNullable<IndividualidadesEditableSheet["values"]["specialization"]>;
export type CombatFocus = NonNullable<IndividualidadesEditableSheet["values"]["focus"]>;
export const combatLabels = { ofensiva: "Ofensiva", tatica: "Tática", suporte: "Suporte", vanguarda: "Vanguarda", duelista: "Duelista", artilheiro: "Artilheiro", atirador: "Atirador", escaramucador: "Escaramuçador", controlador: "Controlador", guardiao: "Guardião", amparador: "Amparador", estrategista: "Estrategista" } as const;
export const combatSpecializations = ["ofensiva", "tatica", "suporte"] as const;
// Penpot 02.2 (Ofensiva); current book pp. 34–35 and 41–42 for Tática/Suporte.
export const combatFocusChoices = {
  ofensiva: [
    { id: "vanguarda", description: "Mantenha a pressão e use o impacto dos ataques para abrir espaço." },
    { id: "duelista", description: "Leia o adversário e aproveite aberturas em um confronto direto." },
    { id: "artilheiro", description: "Aprimore manifestações em área e escolha quem será atingido." },
  ],
  tatica: [
    { id: "atirador", description: "Aproveite posições favoráveis e mantenha a precisão dos ataques à distância." },
    { id: "escaramucador", description: "Alterne aproximação e retirada para escolher onde o confronto acontece." },
    { id: "controlador", description: "Conduza seus efeitos para restringir caminhos e opções dos adversários." },
  ],
  suporte: [
    { id: "guardiao", description: "Sustente sua posição e intervenha para reduzir os impactos recebidos." },
    { id: "amparador", description: "Torne mais confiáveis os efeitos de recuperação e as barreiras que você produz." },
    { id: "estrategista", description: "Transforme o apoio oferecido aos aliados em oportunidades de ação." },
  ],
} as const satisfies Record<CombatSpecialization, readonly { id: CombatFocus; description: string }[]>;
