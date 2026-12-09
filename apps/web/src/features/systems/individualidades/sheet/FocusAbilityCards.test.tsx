import { afterEach, describe, expect, it } from "vitest";
import { cleanup, render, screen, within } from "@testing-library/react";
import { FocusAbilityCards } from "./FocusAbilityCards";

afterEach(cleanup);
describe("Focus ability cards", () => {
  it("shows three stages, updates their received state with level, and replaces text on focus change", () => {
    const { rerender } = render(<FocusAbilityCards focus="vanguarda" level={1} />);
    expect(screen.getAllByRole("region")).toHaveLength(3);
    expect(screen.getByRole("region", { name: "Enfoque Inicial" })).toHaveAttribute("data-received", "true");
    expect(screen.getByRole("region", { name: "Enfoque Avançado" })).toHaveAttribute("data-received", "false");
    expect(within(screen.getByRole("region", { name: "Enfoque Inicial" })).getByText(/repita um dado de dano/)).toBeVisible();
    rerender(<FocusAbilityCards focus="amparador" level={6} />);
    expect(screen.queryByText(/repita um dado de dano/)).not.toBeInTheDocument();
    expect(screen.getByRole("region", { name: "Enfoque Avançado" })).toHaveAttribute("data-received", "true");
    expect(within(screen.getByRole("region", { name: "Enfoque Avançado" })).getByText(/entregar-lhe um consumível acessível/)).toBeVisible();
    expect(screen.getByRole("region", { name: "Enfoque Máximo" })).toHaveAttribute("data-received", "false");
    rerender(<FocusAbilityCards focus="amparador" level={12} />);
    expect(screen.getAllByText("RECEBIDA AUTOMATICAMENTE")).toHaveLength(3);
  });
  it("keeps three empty cards until a focus is selected", () => {
    render(<FocusAbilityCards focus={null} level={12} />);
    expect(screen.getAllByRole("region")).toHaveLength(3);
    expect(screen.getAllByText("ENFOQUE PENDENTE")).toHaveLength(3);
    expect(screen.queryByText("RECEBIDA AUTOMATICAMENTE")).not.toBeInTheDocument();
  });
});
