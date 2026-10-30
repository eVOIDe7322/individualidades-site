import { test, expect, type Page } from "@playwright/test";
import { mkdirSync } from "node:fs";

async function login(page: Page,email: string,password: string) {
  await page.goto("http://127.0.0.1:4175/login"); await page.getByLabel("Email",{exact:true}).fill(email); await page.getByLabel("Senha",{exact:true}).fill(password); await page.getByRole("button",{name:"Entrar",exact:true}).click(); await expect(page.getByRole("heading",{name:"Minhas fichas",exact:true})).toBeVisible();
}
test("System Admin publishes without a Sheet; a player receives the update automatically; lost-response retry is idempotent",async({page,browser})=>{
  test.setTimeout(90000);
  if(process.env["RQ005_E2E"]!=="1")throw Error("Guarded fixture required");
  await login(page,process.env["RQ008_ADMIN_EMAIL"]!,process.env["RQ008_ADMIN_PASSWORD"]!);
  await page.getByRole("link",{name:"Habilidades oficiais",exact:true}).click();
  await expect(page.getByRole("table",{name:"Habilidades oficiais",exact:true})).toBeVisible();
  await page.getByRole("combobox",{name:"Tipo de habilidade oficial",exact:true}).selectOption("basic_ability");
  const playerContext=await browser.newContext({baseURL:"http://127.0.0.1:4175"});
  try{
    const player=await playerContext.newPage();
    await login(player,process.env["RQ005_TEST_EMAIL"]!,process.env["RQ005_TEST_PASSWORD"]!);
    await player.goto(`/sheets/${process.env["RQ008_PLAYER_SHEET_ID"]}?page=options`);
    await expect(player.getByRole("heading",{name:"Fundamentos Ofensivos",exact:true})).toBeVisible();
    const stage=player.getByRole("region",{name:"Enfoque Avançado",exact:true});
    const formula=stage.getByRole("tooltip",{includeHidden:true}).filter({hasText:"0,5 × FOR("});
    await expect(formula).toHaveCount(1);
    await formula.locator("..").focus();
    await expect(formula).toBeVisible();
    mkdirSync("tmp/rq011-ui",{recursive:true});
    await stage.screenshot({path:"tmp/rq011-ui/focus-formulas.png"});
    await player.keyboard.press("Escape");await expect(formula).toBeHidden();
    const commands:unknown[]=[];let first=true;
    await page.route("**/rest/v1/rpc/publish_individualidades_official_ability",async route=>{
      commands.push(route.request().postDataJSON());const response=await route.fetch();
      if(first){first=false;await route.abort("failed");}else await route.fulfill({response});
    });
    await page.getByRole("button",{name:"Editar Fundamentos Ofensivos",exact:true}).click();
    const dialog=page.getByRole("dialog");const marker="Publicação administrativa recebida automaticamente na ficha.";
    await expect(dialog.getByRole("textbox",{name:"Ativação",exact:true})).toHaveValue("Passiva.");
    await expect(dialog.getByRole("textbox",{name:"Custo / recurso",exact:true})).toHaveValue("Sem custo adicional.");
    await dialog.getByLabel("Descrição da habilidade oficial",{exact:true}).fill(marker);
    mkdirSync("tmp/rq008-ui",{recursive:true});await dialog.screenshot({path:"tmp/rq008-ui/official-ability-editor.png"});
    await dialog.getByRole("button",{name:"SALVAR NO CATÁLOGO",exact:true}).click();
    await expect(dialog.getByRole("alert")).toBeVisible();
    await dialog.getByRole("button",{name:"TENTAR NOVAMENTE",exact:true}).click();
    await expect(dialog).toHaveCount(0);expect(commands).toHaveLength(2);expect(commands[0]).toEqual(commands[1]);
    await expect(page.getByRole("status")).toContainText("Alterações publicadas");
    await player.bringToFront();
    await expect(player.getByText(marker,{exact:true})).toBeVisible({timeout:35000});
    await player.getByRole("article").screenshot({path:"tmp/rq008-ui/player-updated-ability.png"});
    await player.goto("/admin/official-abilities");
    await expect(player.getByRole("heading",{name:"Acesso não autorizado",exact:true})).toBeVisible();
    await expect(player.getByRole("table",{name:"Habilidades oficiais",exact:true})).toHaveCount(0);
  }finally{await playerContext.close();}
});
