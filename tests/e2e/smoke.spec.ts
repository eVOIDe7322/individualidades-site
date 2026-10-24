import { expect, test } from "@playwright/test";

test("serves the technical placeholder shell", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("heading", { name: "Ambiente de desenvolvimento" })).toBeVisible();
});
