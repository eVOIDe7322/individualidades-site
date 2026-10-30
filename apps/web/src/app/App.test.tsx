import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { App } from "./App";

describe("App", () => {
  it("shows the private sign-in screen when no session is configured", async () => {
    render(<App />);

    expect(await screen.findByRole("heading", { name: "Acesse suas fichas" })).toBeInTheDocument();
    expect(screen.getByText("Não existe cadastro público.")).toBeInTheDocument();
  });
});
