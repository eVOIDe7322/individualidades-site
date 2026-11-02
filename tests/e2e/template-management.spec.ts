import { expect, test, type Page } from "@playwright/test";

const email = process.env["RQ005_TEST_EMAIL"];
const password = process.env["RQ005_TEST_PASSWORD"];
const targetEmail = process.env["RQ024_TARGET_EMAIL"];
test.beforeAll(() => {
  if (!email?.endsWith("@example.test") || !password || !targetEmail?.endsWith("@example.test") || process.env["RQ005_E2E"] !== "1") {
    throw new Error("This suite requires the guarded synthetic local fixture runner.");
  }
});
async function login(page: Page) {
  await page.goto("/login");
  await page.getByLabel("Email", { exact: true }).fill(email!);
  await page.getByLabel("Senha", { exact: true }).fill(password!);
  await page.getByRole("button", { name: "Entrar", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Minhas fichas" })).toBeVisible();
}

test("RQ-024 author manages a Template's grants and version lifecycle", async ({ page }) => {
  await login(page);
  await page.getByRole("link", { name: "Templates que gerencio", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Templates que gerencio", exact: true })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Individualidades — Ficha em branco", exact: true })).toBeVisible();
  await expect(page.getByText("Versão atual: v2", { exact: true })).toBeVisible();
  await expect(page.getByText("Rascunho", { exact: true })).toHaveCount(0);

  await page.getByLabel("Email completo", { exact: true }).fill(targetEmail!);
  await page.locator("#template-grant-reason").fill("Participante da campanha de teste");
  await page.getByRole("button", { name: "Conceder acesso", exact: true }).click();
  await expect(page.getByRole("status")).toContainText("Acesso concedido.");
  const grantRow = page.locator("li").filter({ hasText: targetEmail! });
  await expect(grantRow).toBeVisible();
  await grantRow.getByRole("button", { name: "Remover", exact: true }).click();
  await page.locator("#grant-remove-reason").fill("Acesso de teste encerrado");
  await page.getByRole("dialog").getByRole("button", { name: "Remover acesso", exact: true }).click();
  await expect(page.getByRole("status")).toContainText("Acesso removido.");
  await expect(grantRow).toHaveCount(0);

  await page.locator("#template-base-version").selectOption({ label: "v1" });
  await page.getByRole("button", { name: "Criar rascunho", exact: true }).click();
  await expect(page.getByRole("status")).toContainText("Rascunho criado com uma cópia");
  const draftRow = page.locator("li").filter({ hasText: "Cópia de v1" });
  await expect(draftRow).toBeVisible();
  await draftRow.getByRole("link", { name: "Editar conteúdo", exact: true }).click();
  await page.getByRole("button", { name: "Publicar", exact: true }).click();
  await page.getByRole("button", { name: "Confirmar publicação", exact: true }).click();
  await expect(page.getByRole("status")).toContainText("Versão 3 publicada.");
  const publishedRow = page.locator("li").filter({ hasText: "Versão 3" });
  await expect(publishedRow).toBeVisible();
  await publishedRow.getByRole("button", { name: "Marcar atual", exact: true }).click();
  await expect(page.getByText("Versão atual: v3", { exact: true })).toBeVisible();
});
