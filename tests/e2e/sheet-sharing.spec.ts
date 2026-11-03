import { test, expect } from "@playwright/test";

async function signIn(page: import("@playwright/test").Page, email: string, password: string) {
  await page.goto("/login");
  await page.getByLabel("Email", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Entrar", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Minhas fichas", exact: true })).toBeVisible();
}

test("RQ-022 Owner manages sharing; Editor and Viewer cannot manage members", async ({ page, browser }) => {
  if (process.env["RQ005_E2E"] !== "1") throw Error("Isolated fixture required");
  const ownerEmail = process.env["RQ005_TEST_EMAIL"]!;
  const ownerPassword = process.env["RQ005_TEST_PASSWORD"]!;
  const memberEmail = process.env["RQ005_OTHER_EMAIL"]!;
  const memberPassword = process.env["RQ005_OTHER_PASSWORD"]!;
  const sheetId = process.env["RQ005_PRIVATE_SHEET_ID"]!;

  await signIn(page, ownerEmail, ownerPassword);
  await page.goto(`/sheets/${sheetId}`);
  const fixtureSheet = page.getByRole("article", { name: "Individualidades — Ficha Geral" });
  await expect(fixtureSheet.getByRole("heading", { name: "Fixture HTTP", exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Compartilhar", exact: true }).click();
  const dialog = page.getByRole("dialog", { name: "Compartilhar ficha" });
  await expect(dialog.getByText(ownerEmail, { exact: true })).toBeVisible();
  await dialog.getByLabel("Email", { exact: true }).fill(memberEmail);
  await dialog.getByLabel("Papel", { exact: true }).selectOption("EDITOR");
  await dialog.getByRole("button", { name: "Adicionar", exact: true }).click();
  await expect(dialog.getByText(memberEmail, { exact: true })).toBeVisible();
  await expect(dialog.getByLabel(`Papel de ${memberEmail}`)).toHaveValue("EDITOR");

  const memberContext = await browser.newContext({ viewport: { width: 1440, height: 960 } });
  const memberPage = await memberContext.newPage();
  try {
    await signIn(memberPage, memberEmail, memberPassword);
    await memberPage.goto(`/sheets/${sheetId}`);
    await expect(memberPage.getByRole("article", { name: "Individualidades — Ficha Geral" }).getByRole("heading", { name: "Fixture HTTP", exact: true })).toBeVisible();
    await expect(memberPage.getByText("Edição", { exact: true })).toBeVisible();
    await expect(memberPage.getByRole("button", { name: "Compartilhar", exact: true })).toHaveCount(0);

    await dialog.getByLabel(`Papel de ${memberEmail}`).selectOption("VIEWER");
    await expect(dialog.getByLabel(`Papel de ${memberEmail}`)).toHaveValue("VIEWER");
    await memberPage.reload();
    await expect(memberPage.getByText("Somente leitura", { exact: true })).toBeVisible();
    await expect(memberPage.getByRole("button", { name: "Compartilhar", exact: true })).toHaveCount(0);

    const memberRow = dialog.locator("li").filter({ hasText: memberEmail });
    await memberRow.getByRole("button", { name: `Remover acesso de ${memberEmail}` }).click();
    await memberRow.getByRole("button", { name: "Remover", exact: true }).click();
    await expect(dialog.getByText(memberEmail, { exact: true })).toHaveCount(0);
    await memberPage.reload();
    await expect(memberPage.getByRole("heading", { name: "Ficha indisponível", exact: true })).toBeVisible();
  } finally {
    await memberContext.close();
  }
});
