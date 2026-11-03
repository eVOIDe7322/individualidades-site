import { test, expect } from "@playwright/test";

async function signIn(page: import("@playwright/test").Page, email: string, password: string) {
  await page.goto("/login");
  await page.getByLabel("Email", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Entrar", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Minhas fichas", exact: true })).toBeVisible();
}

test("RQ-022 platform invitation screen is System Admin only and sends the entered request", async ({ page, browser }) => {
  if (process.env["RQ005_E2E"] !== "1") throw Error("Isolated fixture required");
  const adminEmail = process.env["RQ022_ADMIN_EMAIL"]!;
  const adminPassword = process.env["RQ022_ADMIN_PASSWORD"]!;
  const ownerEmail = process.env["RQ005_TEST_EMAIL"]!;
  const ownerPassword = process.env["RQ005_TEST_PASSWORD"]!;

  const ownerContext = await browser.newContext({ viewport: { width: 1440, height: 960 } });
  const ownerPage = await ownerContext.newPage();
  try {
    await signIn(ownerPage, ownerEmail, ownerPassword);
    await ownerPage.goto("/admin/users/invitations");
    await expect(ownerPage.getByRole("heading", { name: "Acesso não autorizado", exact: true })).toBeVisible();
  } finally {
    await ownerContext.close();
  }

  let requestBody: unknown;
  await page.route("**/functions/v1/admin-invite", async route => {
    requestBody = route.request().postDataJSON();
    await route.fulfill({ status: 202, contentType: "application/json", body: JSON.stringify({ status: "accepted" }) });
  });
  await signIn(page, adminEmail, adminPassword);
  await page.goto("/admin/users/invitations");
  await expect(page.getByRole("heading", { name: "Usuários e acesso", exact: true })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Novo convite", exact: true })).toBeVisible();
  await page.getByLabel("Email da pessoa", { exact: true }).fill("new-member@example.test");
  await page.getByLabel("Motivo do convite", { exact: true }).fill("Pessoa da campanha sintética");
  await page.getByRole("button", { name: "Enviar convite", exact: true }).click();
  await expect(page.getByText("Acesso autorizado. O convite foi capturado", { exact: false })).toBeVisible();
  expect(requestBody).toEqual({ email: "new-member@example.test", reason: "Pessoa da campanha sintética" });
});
