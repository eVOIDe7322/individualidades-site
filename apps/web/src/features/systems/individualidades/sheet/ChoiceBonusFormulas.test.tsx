import { cleanup, fireEvent, render, screen, within } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, expect, it, vi } from "vitest";
import { individualidadesCalculationFormulasSchema } from "@individualidades/contracts/systems/individualidades";
import { IndividualidadesSheet } from "./EditableSheet";
import { formulaTargets } from "./formulaTargets";
import { sheetCalculationVariables, sheetTechniqueContext } from "./formulaOverrides";
import { createIndividualidadesTemplatePreview } from "./template-preview";
import { useEditableSheet } from "./useEditableSheet";

vi.mock("./useEditableSheet", () => ({ useEditableSheet: vi.fn() }));
const sheetHook = vi.mocked(useEditableSheet);
const formulas = individualidadesCalculationFormulasSchema.parse([
  { key: "bonuses.passive_defense", formula: "{PROF + 1}" },
  { key: "bonuses.movement", formula: "{VEL / 2}" },
  { key: "bonuses.dodge", formula: "{VEL + 1}" },
  { key: "bonuses.block", formula: "{TEC * 3}" },
  { key: "bonuses.health", formula: "{NVL * 2}" },
  { key: "bonuses.stamina", formula: "{CON / 2}" },
]);

function setup(data = createIndividualidadesTemplatePreview()) {
  const save = vi.fn().mockResolvedValue(true);
  const setData = (state: typeof data) => sheetHook.mockReturnValue({
    data: state, save, busy: false, markDirty: vi.fn(), markClean: vi.fn(),
  } as unknown as ReturnType<typeof useEditableSheet>);
  setData(data);
  const view = () => <MemoryRouter><IndividualidadesSheet sheetId="sheet" userId="user" pageId="general" canEdit onSaveStatus={() => undefined} /></MemoryRouter>;
  const { rerender } = render(view());
  return { save, update: (state: typeof data) => { setData(state); rerender(view()); } };
}

afterEach(cleanup);

it("edits a formula, rejects an invalid entry and replaces a formula with a fixed value", () => {
  const state = createIndividualidadesTemplatePreview();
  state.calculation_formulas = formulas;
  const { save } = setup(state);
  const movement = screen.getByRole("textbox", { name: "Bônus de deslocamento" });
  fireEvent.change(movement, { target: { value: "{VEL / 0}" } });
  fireEvent.blur(movement);
  expect(movement).toHaveAttribute("aria-invalid", "true");
  expect(save).not.toHaveBeenCalled();

  fireEvent.change(movement, { target: { value: "{VEL + 1,5}" } });
  fireEvent.blur(movement);
  expect(save).toHaveBeenLastCalledWith({ calculation_formulas: [
    ...formulas.filter(formula => formula.key !== "bonuses.movement"),
    { key: "bonuses.movement", formula: "{VEL + 1,5}" },
  ] });
  fireEvent.change(movement, { target: { value: "-1,5" } });
  fireEvent.blur(movement);
  expect(save).toHaveBeenLastCalledWith({ values: { bonus_movement: -1.5 } });
});

it("uses all six formulas in the sheet and the same movement and PV in technique calculations", () => {
  const state = createIndividualidadesTemplatePreview();
  const { update } = setup({ ...state, calculation_formulas: formulas });
  const combat = within(screen.getByRole("heading", { name: /Combate rápido/i }).closest("section")!);
  expect(combat.getByText("11 m")).toBeVisible();
  expect(screen.getByLabelText("Valor calculado de bônus de pe máximos")).toHaveTextContent("= 0,5");

  const updated = { ...state, values: { ...state.values, experience: 1200, speed: 3, constitution: 3, technique: 2 }, calculation_formulas: formulas };
  update(updated);
  expect(combat.getByText("13")).toBeVisible();
  expect(combat.getByText("15 m")).toBeVisible();
  expect(combat.getByText("+7")).toBeVisible();
  expect(combat.getByText("+8")).toBeVisible();
  const targets = new Map(formulaTargets(updated).map(target => [target.key, target.automatic]));
  expect(targets.get("resources.health_max")).toBe(32);
  expect(targets.get("resources.stamina_max")).toBe(7);
  const { variables } = sheetCalculationVariables(updated);
  const context = sheetTechniqueContext(updated, variables, { attack: null, dc: null });
  expect(context.maximumHealth).toBe(32);
  expect(context.movementBonus).toBe(1.5);
});
