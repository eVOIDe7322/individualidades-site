import { expect, test, type Page } from "@playwright/test";
import { mkdirSync } from "node:fs";

const email = process.env["RQ005_TEST_EMAIL"];
const password = process.env["RQ005_TEST_PASSWORD"];
test.beforeAll(() => {
  if (!email?.endsWith("@example.test") || !password || process.env["RQ005_E2E"] !== "1") throw new Error("This suite requires the guarded synthetic local fixture runner.");
  mkdirSync("tmp/rq005-ui", { recursive: true });
});
async function login(page: Page, accountEmail = email, accountPassword = password) {
  await page.goto("/login");
  await page.getByLabel("Email", { exact: true }).fill(accountEmail!);
  await page.getByLabel("Senha", { exact: true }).fill(accountPassword!);
  await page.getByRole("button", { name: "Entrar", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Minhas fichas" })).toBeVisible();
}

for (const [width, height] of [[1440, 960], [1280, 800], [1024, 768]]) {
  test(`creates, reloads and reads the five Sheet pages at ${width}×${height}`, async ({ page }) => {
    await page.setViewportSize({ width: width!, height: height! });
    await login(page);
    if (width! <= 1050) await page.getByRole("button", { name: "Abrir navegação" }).click();
    await page.getByRole("link", { name: "Templates", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Templates", exact: true })).toBeVisible();
    await page.getByRole("link", { name: "Criar ficha", exact: true }).first().click();
    const name = `Ficha de teste ${width}`;
    await page.getByLabel("3 Nome da ficha").fill(name);
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: `tmp/rq005-ui/new-${width}.png`, fullPage: true });
    await page.getByRole("button", { name: "Criar ficha", exact: true }).click();
    await expect(page).toHaveURL(/\/sheets\/[a-f0-9-]+$/);
    await expect(page.getByRole("heading", { level: 1, name, exact: true })).toBeVisible();
    await expect(page.getByRole("article")).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: `tmp/rq005-ui/sheet-${width}.png`, fullPage: true });
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
    const pages = page.getByRole("navigation", { name: "Páginas da ficha" });
    for (const label of ["Individualidade", "Talentos e Habilidades", "Técnicas", "Evolução / Equipamento"]) {
      await pages.getByRole("link", { name: label, exact: true }).click();
      await expect(page.getByRole("article", { name: `Individualidades — ${label}` })).toBeVisible();
    }
    await expect(page.getByText("Nenhum equipamento registrado.")).toBeVisible();
    await expect(page.getByRole("spinbutton", { name: "Experiência acumulada", exact: true })).toHaveValue("0");
    await expect(page.getByRole("spinbutton", { name: "Pontos de treinamento recebidos", exact: true })).toHaveValue("25");
    await page.reload();
    await expect(page.getByRole("spinbutton", { name: "Pontos de treinamento recebidos", exact: true })).toHaveValue("25");
    await page.getByRole("button", { name: "Detalhes da ficha", exact: true }).first().click();
    await expect(page.getByRole("heading", { name: "Detalhes", exact: true })).toBeVisible();
    await page.getByRole("button", { name: "Fechar detalhes" }).click();
    await page.getByRole("button", { name: "Sair", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Acesse suas fichas" })).toBeVisible();
  });
}

test("a lost committed response survives reload and retries the same command", async ({ page }) => {
  await login(page);
  await page.goto("/sheets/new");
  await expect(page.getByLabel("Template e versão")).toBeVisible();
  let first = true;
  const commands: unknown[] = [];
  await page.route("**/rest/v1/rpc/create_sheet_from_template", async route => {
    commands.push(route.request().postDataJSON());
    const response = await route.fetch();
    if (first) { first = false; await route.abort("failed"); }
    else await route.fulfill({ response });
  });
  await page.getByLabel("3 Nome da ficha").fill("Ficha com resposta perdida");
  await page.getByRole("button", { name: "Criar ficha", exact: true }).click();
  await expect(page.getByRole("alert")).toContainText("mesmo pedido");
  await page.reload();
  await expect(page.getByRole("button", { name: "Verificar criação" })).toBeVisible();
  expect(commands).toHaveLength(1);
  await page.getByRole("button", { name: "Verificar criação" }).click();
  await expect(page.getByRole("heading", { level: 1, name: "Ficha com resposta perdida", exact: true })).toBeVisible();
  expect(commands).toHaveLength(2);
  expect(commands[0]).toEqual(commands[1]);
});

test("an ungranted account cannot discover templates or open another user's Sheet", async ({ page }) => {
  await login(page, process.env["RQ005_OTHER_EMAIL"], process.env["RQ005_OTHER_PASSWORD"]);
  await page.goto("/templates");
  await expect(page.getByRole("heading", { name: "Nenhum template disponível." })).toBeVisible();
  await page.goto(`/sheets/${process.env["RQ005_PRIVATE_SHEET_ID"]}`);
  await expect(page.getByRole("heading", { name: "Ficha indisponível", exact: true })).toBeVisible();
  await expect(page.getByRole("article")).toHaveCount(0);
});
