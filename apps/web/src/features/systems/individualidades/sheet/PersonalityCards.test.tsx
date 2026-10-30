import { afterEach, describe, expect, it, vi } from "vitest";
import { cleanup, render, screen, within, fireEvent } from "@testing-library/react";
import { individualidadesContentSnapshotSchema } from "@individualidades/contracts/systems/individualidades";
import { PersonalityCards } from "./PersonalityCards";

afterEach(cleanup);
const snapshot = (kind: "variant" | "personality", name: string, description: string, details: Record<string,string> = {}) => individualidadesContentSnapshotSchema.parse({ instance_id: crypto.randomUUID(), content_type: kind, origin: "CUSTOM", version: 1, definition: { name, description, category: kind, repeatable: false, requirements: "", reference: "", minimum_level: 1, specialization: null, focus: null, weight: null, cost: null, details } });
const variant = snapshot("variant", "Estratégico", "+1 em Inteligência. +2 em Tática.");
const personality = snapshot("personality", "Corajoso", "Enfrenta o perigo.", { trait: "Enfrenta o perigo.", passives: "+2 em Vontade contra medo e Intimidação.", ability: "FIQUE FIRME - Ação bônus; uma vez por cena. Ajude seus aliados." });
const defaults = { variant: variant.definition.name, personality: personality.definition.name, content: [variant, personality], canEdit: true, disabled: false, onChoose: vi.fn() };

describe("Personality cards", () => {
  it("shows benefits inside their cards and the linked ability in the adjacent card", () => {
    render(<PersonalityCards {...defaults} />);
    expect(within(screen.getByRole("region", { name: "Variante pessoal" })).getByText(variant.definition.description)).toBeVisible();
    expect(within(screen.getByRole("region", { name: "Personalidade" })).getByText(personality.definition.details["passives"]!)).toBeVisible();
    const ability = screen.getByRole("region", { name: "Habilidade da personalidade" });
    expect(within(ability).getByRole("heading", { name: "FIQUE FIRME" })).toBeVisible();
    expect(within(ability).getByText("Ação bônus; uma vez por cena. Ajude seus aliados.")).toBeVisible();
    expect(within(ability).queryByRole("spinbutton")).not.toBeInTheDocument();
  });
  it("replaces the linked ability when the selected personality changes", () => {
    const { rerender } = render(<PersonalityCards {...defaults} />);
    const next = snapshot("personality", "Agressivo", "Reage com intensidade.", { passives: "+1 nos ataques.", ability: "PRESENÇA INTIMIDADORA - Ação bônus; uma vez por descanso longo." });
    rerender(<PersonalityCards {...defaults} personality={next.definition.name} content={[variant, next]} />);
    expect(screen.queryByRole("heading", { name: "FIQUE FIRME" })).not.toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "PRESENÇA INTIMIDADORA" })).toBeVisible();
    fireEvent.click(screen.getByRole("button", { name: "ALTERAR PERSONALIDADE" }));
    expect(defaults.onChoose).toHaveBeenCalledWith("personality");
  });
  it("does not infer book content from a legacy name or expose edit actions to a viewer", () => {
    render(<PersonalityCards {...defaults} content={[]} canEdit={false} />);
    expect(screen.getByRole("heading", { name: "Nenhuma habilidade selecionada" })).toBeVisible();
    expect(screen.queryByText(variant.definition.description)).not.toBeInTheDocument();
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
  });
});
