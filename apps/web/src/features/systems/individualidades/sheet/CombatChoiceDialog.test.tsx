import { afterEach, beforeAll, describe, expect, it, vi } from "vitest";
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { CombatChoiceDialog } from "./CombatChoiceDialog";
import type { CombatSpecialization } from "./combatChoices";

beforeAll(() => {
  Object.defineProperty(HTMLDialogElement.prototype, "showModal", { configurable: true, value(this: HTMLDialogElement) { this.open = true; } });
  Object.defineProperty(HTMLDialogElement.prototype, "close", { configurable: true, value(this: HTMLDialogElement) { this.open = false; } });
});
afterEach(cleanup);
const props = () => ({ initialStep: "specialization" as const, specialization: null, busy: false, onClose: vi.fn(), onSave: vi.fn().mockResolvedValue(true), onRetry: vi.fn().mockResolvedValue(true) });

describe("Combat choice flow", () => {
  it("opens the matching focus modal and saves both choices only on the final selection", async () => {
    const actions = props(); render(<CombatChoiceDialog {...actions} />);
    fireEvent.click(screen.getByRole("button", { name: "USAR OFENSIVA" }));
    expect(screen.getByRole("dialog", { name: "ESCOLHER ENFOQUE PRINCIPAL" })).toBeVisible();
    expect(actions.onSave).not.toHaveBeenCalled();
    expect(screen.queryByRole("button", { name: "USAR TÁTICA" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "ESCOLHER GUARDIÃO" })).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "ESCOLHER DUELISTA" }));
    await waitFor(() => expect(actions.onClose).toHaveBeenCalledOnce());
    expect(actions.onSave).toHaveBeenCalledExactlyOnceWith({ values: { specialization: "ofensiva", focus: "duelista" } });
  });
  it.each([
    ["ofensiva", ["VANGUARDA", "DUELISTA", "ARTILHEIRO"]],
    ["tatica", ["ATIRADOR", "ESCARAMUÇADOR", "CONTROLADOR"]],
    ["suporte", ["GUARDIÃO", "AMPARADOR", "ESTRATEGISTA"]],
  ] as const)("opens only the three focus choices belonging to %s", (specialization, names) => {
    render(<CombatChoiceDialog {...props()} initialStep="focus" specialization={specialization as CombatSpecialization} />);
    for (const name of names) expect(screen.getByRole("button", { name: `ESCOLHER ${name}` })).toBeVisible();
    expect(screen.getAllByRole("button", { name: /^ESCOLHER / })).toHaveLength(3);
  });
  it("keeps the published selection untouched when going back or cancelling", () => {
    const actions = props(); render(<CombatChoiceDialog {...actions} specialization="suporte" />);
    fireEvent.click(screen.getByRole("button", { name: "USAR TÁTICA" }));
    fireEvent.click(screen.getByRole("button", { name: "← VOLTAR" }));
    expect(screen.getByRole("dialog", { name: "ESCOLHER ESPECIALIZAÇÃO" })).toBeVisible();
    fireEvent.click(screen.getByRole("button", { name: "USAR SUPORTE" }));
    fireEvent(screen.getByRole("dialog"), new Event("cancel", { bubbles: true, cancelable: true }));
    expect(actions.onSave).not.toHaveBeenCalled(); expect(actions.onClose).toHaveBeenCalledOnce();
  });
  it("retries a failed final save without issuing a second selection command", async () => {
    const actions = props(); actions.onSave.mockResolvedValue(false);
    render(<CombatChoiceDialog {...actions} initialStep="focus" specialization="suporte" />);
    fireEvent.click(screen.getByRole("button", { name: "ESCOLHER GUARDIÃO" }));
    await screen.findByRole("alert");
    expect(actions.onClose).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Tentar novamente" }));
    await waitFor(() => expect(actions.onClose).toHaveBeenCalledOnce());
    expect(actions.onSave).toHaveBeenCalledOnce(); expect(actions.onRetry).toHaveBeenCalledOnce();
  });
});
