import { expect, test, type Page } from "@playwright/test";
import { mkdirSync, writeFileSync } from "node:fs";

async function login(page: Page, other = false) {
  if (process.env["RQ005_E2E"] !== "1") throw Error("Guarded local fixture required");
  await page.goto("/login");
  await page.getByLabel("Email", { exact: true }).fill(process.env[other ? "RQ005_OTHER_EMAIL" : "RQ005_TEST_EMAIL"]!);
  await page.getByLabel("Senha", { exact: true }).fill(process.env[other ? "RQ005_OTHER_PASSWORD" : "RQ005_TEST_PASSWORD"]!);
  await page.getByRole("button", { name: "Entrar", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Minhas fichas", exact: true })).toBeVisible();
}
async function saved(page: Page) { await expect(page.getByRole("status", { name: "Estado do salvamento" })).toHaveText("✓ Salvo"); }
async function fill(page: Page, label: string, value: string) {
  const input = page.getByLabel(label, { exact: true });
  await input.fill(value); await input.press("Tab"); await saved(page);
}
async function tab(page: Page, label: string) { await page.getByRole("navigation", { name: "Páginas da ficha" }).getByRole("link", { name: label, exact: true }).click(); }
test("real editing, skill totals, records, shared pages, revision history and reload", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 960 });
  await login(page); await page.goto("/sheets/new");
  await page.getByLabel("3 Nome da ficha").fill("Personagem interativo");
  await page.getByRole("button", { name: "Criar ficha", exact: true }).click();
  await expect(page.getByRole("table", { name: "Perícias", exact: true }).getByRole("row")).toHaveCount(24);
  await fill(page,"Nome do personagem","Akira de teste");
  await fill(page,"Campanha","Cidade em movimento");
  await fill(page,"VELOCIDADE distribuição","4");
  await page.getByRole("checkbox",{name:"Treino em Acrobacia",exact:true}).check(); await saved(page);
  await fill(page,"Outros em Acrobacia","-1");
  await expect(page.getByLabel("Total de Acrobacia",{exact:true})).toHaveText("+5");
  await page.getByRole("button",{name:"+ CONDIÇÃO",exact:true}).click();
  const dialog = page.getByRole("dialog");
  await dialog.getByLabel("BUSCAR POR NOME OU DESCRIÇÃO").fill("Abalado");
  await dialog.getByRole("button",{name:/^ABALADO/}).click();
  await dialog.getByLabel("Origem",{exact:true}).fill("Teste local");
  await dialog.getByRole("button",{name:"ADICIONAR",exact:true}).click(); await saved(page);
  await expect(page.getByText("ABALADO",{exact:true})).toBeVisible();
  await page.getByRole("button",{name:"+ TIPO DE DANO",exact:true}).click();
  await dialog.getByRole("button",{name:/^Fogo/}).click();
  await dialog.getByLabel(/^Redução de dano \(RD\)/).fill("2");
  await dialog.getByLabel(/^Resistência/).check();
  await dialog.getByRole("button",{name:"Salvar registro",exact:true}).click(); await saved(page);
  await expect(page.getByRole("switch",{name:"Resistência: Fogo"})).toBeChecked();
  await tab(page,"Individualidade"); await fill(page,"Conceito da Individualidade","Percebe e projeta vibrações.");
  await fill(page,"PI máximo base","8");
  await page.getByLabel("ATRIBUTO DO ATAQUE",{exact:true}).selectOption("power"); await saved(page);
  await page.getByLabel("Perícia do ataque",{exact:true}).selectOption("fight"); await saved(page);
  await expect(page.getByText("1d20 +1",{exact:true})).toHaveCount(2);
  await tab(page,"Ficha Geral");
  await page.getByRole("checkbox",{name:"Treino em Luta",exact:true}).check(); await saved(page);
  await tab(page,"Individualidade");
  await expect(page.getByText("1d20 +3",{exact:true})).toHaveCount(2);
  await tab(page,"Talentos e Habilidades");
  await page.getByRole("button",{name:"Escolher especialização de combate",exact:true}).click();
  await dialog.getByRole("button",{name:"USAR SUPORTE",exact:true}).click();
  await expect(dialog.getByRole("button",{name:"ESCOLHER GUARDIÃO",exact:true})).toBeVisible();
  await expect(dialog.getByRole("button",{name:"ESCOLHER VANGUARDA",exact:true})).toHaveCount(0);
  await page.keyboard.press("Escape");
  await expect(page.getByRole("button",{name:"Escolher especialização de combate",exact:true})).toContainText("Selecionar…");
  await page.getByRole("button",{name:"Escolher especialização de combate",exact:true}).click();
  mkdirSync("tmp/combat-choice-ui",{recursive:true});
  await dialog.screenshot({path:"tmp/combat-choice-ui/specialization-1440.png"});
  await dialog.getByRole("button",{name:"USAR OFENSIVA",exact:true}).click();
  await expect(dialog.getByRole("heading",{name:"ESCOLHER ENFOQUE PRINCIPAL",exact:true})).toBeVisible();
  await dialog.screenshot({path:"tmp/combat-choice-ui/focus-ofensiva-1440.png"});
  await dialog.getByRole("button",{name:"ESCOLHER VANGUARDA",exact:true}).click(); await saved(page);
  await page.getByRole("button",{name:"Escolher enfoque principal",exact:true}).click();
  await expect(dialog.getByRole("button",{name:"ESCOLHER DUELISTA",exact:true})).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(page.getByRole("heading",{name:"Fundamentos Ofensivos",exact:true})).toBeVisible();
  await tab(page,"Evolução / Equipamento");
  await fill(page,"Experiência acumulada","1200");
  await expect(page.getByLabel("Nível 3",{exact:true})).toHaveText("03");
  await page.getByRole("button",{name:"+ EQUIPAMENTO",exact:true}).click();
  await dialog.getByRole("button",{name:"+ CRIAR PERSONALIZADO",exact:true}).click();
  await dialog.getByLabel("Nome *",{exact:true}).fill("Bastão de teste");
  await dialog.getByLabel("Função e propriedades *",{exact:true}).fill("Modelo de teste da mesa.");
  await dialog.getByLabel("Quantidade inicial",{exact:true}).fill("2");
  await dialog.getByRole("button",{name:"CRIAR E VOLTAR",exact:true}).click();
  await dialog.getByRole("button",{name:"SELECIONAR",exact:true}).click(); await saved(page);
  await fill(page,"Quantidade de Bastão de teste","3");
  await fill(page,"Anotações de campanha","Uma pista para a próxima sessão.");
  await page.reload();
  await expect(page.getByLabel("Experiência acumulada",{exact:true})).toHaveValue("1200");
  await expect(page.getByLabel("Quantidade de Bastão de teste",{exact:true})).toHaveValue("3");
  await tab(page,"Ficha Geral");
  await expect(page.getByLabel("Nome do personagem",{exact:true})).toHaveValue("Akira de teste");
  await expect(page.getByLabel("Total de Acrobacia",{exact:true})).toHaveText("+6");
  await page.getByRole("button",{name:"Histórico",exact:true}).click();
  await expect(page.getByRole("complementary",{name:"Histórico de alterações"}).getByText("Revisão 1",{exact:true})).toBeVisible();
  await page.getByRole("button",{name:"Fechar histórico"}).click();
  mkdirSync("tmp/rq006-ui",{recursive:true});
  await page.evaluate(() => document.fonts.ready);
  const bounds = await page.getByRole("table",{name:"Perícias",exact:true}).boundingBox();
  const sheetBounds = await page.getByRole("article").boundingBox();
  writeFileSync("tmp/rq006-ui/layout-1280.json",JSON.stringify({sheet:sheetBounds,skills:bounds},null,2));
  await page.getByRole("article").evaluate(element=>{for(let p=element.parentElement;p;p=p.parentElement){p.style.overflow="visible";p.style.height="auto";p.style.minHeight="0";}});
  await page.getByRole("article").screenshot({path:"tmp/rq006-ui/general-1280.png"});
  const sheetUrl = new URL(page.url()); sheetUrl.search = "";
  for (const id of ["base","options","techniques","progression"]) {
    await page.goto(`${sheetUrl.href}?page=${id}`);
    await expect(page.getByRole("article")).toBeVisible();
    await page.evaluate(() => document.fonts.ready);
    await page.getByRole("article").evaluate(element=>{for(let p=element.parentElement;p;p=p.parentElement){p.style.overflow="visible";p.style.height="auto";p.style.minHeight="0";}});
    await page.getByRole("article").screenshot({path:`tmp/rq006-ui/${id}-1280.png`});
  }
});

test("a lost edit response retries the original command without duplicating a revision", async ({ page }) => {
  await login(page); await page.goto("/sheets/new");
  await page.getByLabel("3 Nome da ficha").fill("Retry edição");
  await page.getByRole("button", { name: "Criar ficha", exact: true }).click();
  await expect(page.getByLabel("Campanha", { exact: true })).toBeVisible();
  const commands: unknown[] = [];
  let first = true;
  await page.route("**/rest/v1/rpc/save_individualidades_sheet", async route => {
    commands.push(route.request().postDataJSON());
    const response = await route.fetch();
    if (first) { first = false; await route.abort("failed"); } else await route.fulfill({ response });
  });
  await page.getByLabel("Campanha", { exact: true }).fill("Campanha preservada");
  await page.getByLabel("Campanha", { exact: true }).press("Tab");
  await expect(page.getByRole("alert")).toContainText("aguarda confirmação");
  await page.getByRole("button", { name: "Tentar novamente", exact: true }).click();
  await saved(page);
  expect(commands).toHaveLength(2); expect(commands[0]).toEqual(commands[1]);
  await page.reload(); await expect(page.getByLabel("Campanha", { exact: true })).toHaveValue("Campanha preservada");
  await page.getByRole("button", { name: "Histórico", exact: true }).click();
  await expect(page.getByText("Revisão 1", { exact: true })).toBeVisible();
  await expect(page.getByText("Revisão 2", { exact: true })).toHaveCount(0);
});

test("a stale tab reports a conflict instead of overwriting another save", async ({ page, context }) => {
  await login(page); await page.goto("/sheets/new");
  await page.getByLabel("3 Nome da ficha").fill("Duas sessões");
  await page.getByRole("button", { name: "Criar ficha", exact: true }).click();
  await expect(page.getByLabel("Campanha", { exact: true })).toBeVisible();
  const other = await context.newPage(); await other.goto(page.url());
  await expect(other.getByLabel("Campanha", { exact: true })).toBeVisible();
  await fill(page, "Campanha", "Versão confirmada");
  await other.getByLabel("Campanha", { exact: true }).fill("Versão antiga");
  await other.getByLabel("Campanha", { exact: true }).press("Tab");
  await expect(other.getByRole("alert")).toContainText("outra sessão");
  await other.getByRole("button", { name: "Carregar versão atual" }).click();
  await expect(other.getByLabel("Campanha", { exact: true })).toHaveValue("Versão confirmada");
  await other.close();
});

test("a Viewer reads the same design with edits and history disabled", async ({ page }) => {
  await login(page, true);
  await page.goto(`/sheets/${process.env["RQ006_VIEW_SHEET_ID"]}`);
  await expect(page.getByLabel("Nome do personagem", { exact: true })).toBeDisabled();
  await expect(page.getByRole("checkbox", { name: "Treino em Acrobacia", exact: true })).toBeDisabled();
  await expect(page.getByRole("button", { name: "Histórico", exact: true })).toHaveCount(0);
  await expect(page.getByRole("table", { name: "Perícias", exact: true }).getByRole("row")).toHaveCount(24);
});
