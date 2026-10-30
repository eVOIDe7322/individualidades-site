import {test,expect} from "@playwright/test";
import {mkdirSync} from "node:fs";
test("selected abilities and talents display the admin-form fields with intact formulas",async({page})=>{
 if(process.env["RQ005_E2E"]!=="1")throw Error("Isolated fixture required");
 await page.goto('/login');await page.getByLabel('Email',{exact:true}).fill(process.env["RQ005_TEST_EMAIL"]!);await page.getByLabel('Senha',{exact:true}).fill(process.env["RQ005_TEST_PASSWORD"]!);await page.getByRole('button',{name:'Entrar',exact:true}).click();
 await expect(page.getByRole('heading',{name:'Minhas fichas',exact:true})).toBeVisible();
 await page.goto('/sheets/new');await page.getByLabel('3 Nome da ficha').fill('Campos de habilidades');await page.getByRole('button',{name:'Criar ficha',exact:true}).click();await expect(page.getByRole('article')).toBeVisible();
 await page.getByRole('navigation',{name:'Páginas da ficha'}).getByRole('link',{name:'Talentos e Habilidades',exact:true}).click();
 for(const [trigger,name] of [['+ HABILIDADE','TÉCNICA REFLEXA'],['+ TALENTO','AURA INTIMIDADORA']]){
  await page.getByRole('button',{name:trigger!,exact:true}).click();const dialog=page.getByRole('dialog');await dialog.getByLabel('BUSCAR POR NOME OU DESCRIÇÃO').fill(name!);await dialog.getByRole('button',{name:new RegExp('^'+name)}).click();await expect(dialog.getByRole('heading',{name:name!,exact:true})).toBeVisible();await dialog.getByRole('button',{name:'SELECIONAR',exact:true}).click();await expect(dialog).toHaveCount(0);
 }
 await page.reload();
 const ability=page.locator('section').filter({has:page.getByRole('heading',{name:'TÉCNICA REFLEXA',exact:true})}).last();
 await expect(ability.getByText('Custo / recurso:',{exact:true}).locator('..')).toContainText('2 PI da defesa + custo normal da técnica + 3 PI.');
 const talent=page.locator('section').filter({has:page.getByRole('heading',{name:'AURA INTIMIDADORA',exact:true})}).last();
 for(const label of ['Requisitos:','Ativação:','Frequência / recuperação:','Alcance / alvos:','Duração:','Resistência:'])await expect(talent.getByText(label,{exact:true})).toBeVisible();
 const formula=talent.getByRole('tooltip',{includeHidden:true}).filter({hasText:'10 + PROF(2) + CAR(1) = 13'}).first();await formula.locator('..').focus();await expect(formula).toBeVisible();
 mkdirSync('tmp/rq013-ui',{recursive:true});await talent.screenshot({path:'tmp/rq013-ui/structured-talent.png'});await ability.screenshot({path:'tmp/rq013-ui/structured-ability.png'});
});
