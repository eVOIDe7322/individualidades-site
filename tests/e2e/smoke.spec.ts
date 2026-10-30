import { expect, test } from "@playwright/test";

test("serves the private Auth screen with public signup disabled", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("heading", { name: "Acesse suas fichas" })).toBeVisible();
  await expect(page.getByRole("button", { name: "Continuar com Google" })).toBeVisible();
  await expect(page.getByText("Não existe cadastro público.")).toBeVisible();
});
