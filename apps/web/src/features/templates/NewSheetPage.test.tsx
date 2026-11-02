import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { cleanup, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { MemoryRouter, Route, Routes } from "react-router";
import { NewSheetPage } from "./NewSheetPage";

const { rpc } = vi.hoisted(() => ({ rpc: vi.fn() }));
vi.mock("../authentication", () => ({ getSupabaseClient: () => ({ rpc }) }));
const userId = "10000000-0000-4000-8000-000000000001";
const version = { templateVersionId: "30000000-0000-4000-8000-000000000001", templateId: "20000000-0000-4000-8000-000000000001", systemId: "individualidades", systemName: "Individualidades", templateName: "Ficha em branco", versionLabel: "1", publishedAt: "2026-10-28T10:00:00+00:00", isCurrent: true };
const result = { sheetId: "50000000-0000-4000-8000-000000000001", templateId: version.templateId, templateVersionId: version.templateVersionId, systemId: version.systemId, name: "Nome de teste" };
const storageKey = `fichas:pending-creation:${userId}`;

function setup(url = "/sheets/new") {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  render(<QueryClientProvider client={client}><MemoryRouter initialEntries={[url]}><Routes><Route path="/sheets/new" element={<NewSheetPage userId={userId} userLabel="Teste" onSignOut={() => {}} />} /><Route path="/sheets/:id" element={<h1>Ficha aberta</h1>} /></Routes></MemoryRouter></QueryClientProvider>);
  return userEvent.setup();
}
beforeEach(() => { rpc.mockReset(); sessionStorage.clear(); });
afterEach(() => { cleanup(); vi.restoreAllMocks(); });

describe("new Sheet", () => {
  it("retries an ambiguous failure with the same command and clears it only after success", async () => {
    let attempts = 0;
    rpc.mockImplementation(async (name: string) => name === "list_available_templates" ? { data: [version], error: null } : ++attempts === 1 ? { data: null, error: { code: "timeout" } } : { data: result, error: null });
    const user = setup();
    await screen.findByRole("heading", { name: "Ficha em branco" });
    await user.type(screen.getByLabelText("3 Nome da ficha"), "  Nome de teste  ");
    await user.click(screen.getByRole("button", { name: "Criar ficha" }));
    await screen.findByRole("alert");
    expect(sessionStorage.getItem(storageKey)).not.toBeNull();
    await user.click(screen.getByRole("button", { name: "Verificar criação" }));
    await screen.findByRole("heading", { name: "Ficha aberta" });
    const calls = rpc.mock.calls.filter(call => call[0] === "create_sheet_from_template");
    expect(calls).toHaveLength(2);
    expect(calls[0]?.[1]).toEqual(calls[1]?.[1]);
    expect(calls[0]?.[1]).toMatchObject({ name: "Nome de teste", template_version_id: version.templateVersionId });
    expect(sessionStorage.getItem(storageKey)).toBeNull();
  });

  it("restores a pending command after reload even when its Template was withdrawn", async () => {
    const pending = { commandId: "40000000-0000-4000-8000-000000000001", templateVersionId: version.templateVersionId, name: "Nome de teste" };
    sessionStorage.setItem(storageKey, JSON.stringify(pending));
    rpc.mockImplementation(async (name: string) => ({ data: name === "list_available_templates" ? [] : result, error: null }));
    const user = setup();
    expect(screen.getByLabelText("3 Nome da ficha")).toBeDisabled();
    await user.click(screen.getByRole("button", { name: "Verificar criação" }));
    await screen.findByRole("heading", { name: "Ficha aberta" });
    expect(rpc.mock.calls.find(call => call[0] === "create_sheet_from_template")?.[1]).toMatchObject({ command_id: pending.commandId });
  });

  it("does not silently substitute another version from a forged or stale URL", async () => {
    rpc.mockResolvedValue({ data: [version], error: null });
    setup("/sheets/new?templateVersion=30000000-0000-4000-8000-000000000099");
    await screen.findByText("A versão solicitada está indisponível.");
    expect(screen.getByRole("button", { name: "Criar ficha" })).toBeDisabled();
    expect(rpc.mock.calls.every(call => call[0] === "list_available_templates")).toBe(true);
  });

  it("does not issue a mutation if the command cannot be retained for safe retry", async () => {
    rpc.mockResolvedValue({ data: [version], error: null });
    const user = setup();
    await screen.findByRole("heading", { name: "Ficha em branco" });
    await user.type(screen.getByLabelText("3 Nome da ficha"), "Nome de teste");
    vi.spyOn(Storage.prototype, "setItem").mockImplementation(() => { throw new Error("Storage blocked"); });
    await user.click(screen.getByRole("button", { name: "Criar ficha" }));
    await waitFor(() => expect(screen.getByRole("alert")).toHaveTextContent("armazenamento"));
    expect(rpc.mock.calls.every(call => call[0] === "list_available_templates")).toBe(true);
  });
});
