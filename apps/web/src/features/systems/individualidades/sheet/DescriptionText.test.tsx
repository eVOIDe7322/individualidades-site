import { afterEach, describe, expect, it, vi } from "vitest";
import { cleanup, render, screen, fireEvent, waitFor } from "@testing-library/react";
import { calculateDescription, type DescriptionVariables } from "@individualidades/domain/systems/individualidades";
import { DescriptionText, DescriptionValues } from "./DescriptionText";
import { InlineField } from "./SheetControls";

const values: DescriptionVariables = { FOR:2, VEL:3, INT:4, CAR:5, CON:6, TEC:7, POD:8, PROF:2, NVL:1 };
afterEach(cleanup);
describe("Description arithmetic", () => {
  it("resolves all nine names, precedence, decimal separators and unary signs", () => {
    expect(calculateDescription("FOR + VEL + INT + CAR + CON + TEC + POD + PROF + NVL",values)?.result).toBe(38);
    expect(calculateDescription("(FOR + PROF) * 2 - NVL",values)).toEqual({ result:7, expanded:"(FOR(2) + PROF(2)) * 2 - NVL(1)" });
    expect(calculateDescription("−0,5 × (VEL + PROF) ÷ +2",values)?.result).toBe(-2);
    expect(calculateDescription("VEL / 2 * 2",values)?.result).toBe(3);
    expect(calculateDescription("2 + 3 * 4",values)?.result).toBe(14);
  });
  it.each(["", "for + 1", "XP + 1", "constructor", "FOR.toString()", "alert(1)", "1;2", "1/0", "0/0", "(FOR+2", "FOR 2", "2(3)", "2**3", "1e999", "{FOR}", "9".repeat(257), "(".repeat(33)+"1"+")".repeat(33)])("leaves invalid or unsupported expression as text: %s", expression => {
    expect(calculateDescription(expression,values)).toBeNull();
  });
  it("rejects unavailable/nonfinite values and excessive arithmetic", () => {
    expect(calculateDescription("FOR + 1",{...values,FOR:Infinity})).toBeNull();
    expect(calculateDescription("1000000000000 * 2",values)).toBeNull();
  });
});
describe("Calculated description rendering", () => {
  it("renders multiple results with expanded tooltips, recomputes on changes and dismisses with Escape", () => {
    const {rerender} = render(<DescriptionValues value={values}><DescriptionText>{"Dano {FOR + PROF}; alcance {VEL / 2}m; {for}."}</DescriptionText></DescriptionValues>);
    const tooltip = screen.getByText("FOR(2) + PROF(2) = 4");
    const result = tooltip.parentElement!;
    expect(result).toHaveAttribute("tabindex","0");
    expect(result).toHaveAttribute("aria-describedby",tooltip.id);
    expect(screen.getByText("VEL(3) / 2 = 1")).toBeInTheDocument();
    expect(screen.getByText(/\{for\}/)).toBeInTheDocument();
    fireEvent.focus(result);
    fireEvent.keyDown(result,{key:"Escape"});
    expect(result).toHaveAttribute("data-dismissed","true");
    rerender(<DescriptionValues value={{...values,FOR:5,PROF:3,NVL:6}}><DescriptionText>{"Dano {FOR + PROF}; nível {NVL}."}</DescriptionText></DescriptionValues>);
    expect(screen.getByText("FOR(5) + PROF(3) = 8")).toBeInTheDocument();
    expect(screen.getByText("NVL(6) = 6")).toBeInTheDocument();
  });
  it("preserves the original text outside a sheet context", () => {
    render(<DescriptionText>{"Dano {FOR + 2}"}</DescriptionText>);
    expect(screen.getByText("Dano {FOR + 2}")).toBeInTheDocument();
    expect(screen.queryByRole("tooltip")).not.toBeInTheDocument();
  });
  it("edits the original inline expression and keeps a failed save available for retry", async () => {
    const save = vi.fn().mockResolvedValue(false);
    render(<DescriptionValues value={values}><InlineField label="Descrição" value="Dano {FOR + 2}" multiline disabled={false} onSave={save} onDirty={vi.fn()} /></DescriptionValues>);
    expect(screen.getByText("FOR(2) + 2 = 4")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button",{name:"Editar Descrição"}));
    const editor = screen.getByRole("textbox",{name:"Descrição"});
    expect(editor).toHaveValue("Dano {FOR + 2}");
    fireEvent.change(editor,{target:{value:"Dano {FOR + 3}"}});
    fireEvent.blur(editor);
    await waitFor(()=>expect(save).toHaveBeenCalledWith("Dano {FOR + 3}"));
    expect(editor).toHaveValue("Dano {FOR + 3}");
  });
});
