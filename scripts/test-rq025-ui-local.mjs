import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { spawn } from 'node:child_process';
import { mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import { fixtureApi, fixtureCli, fixtureCredentials, fixtureSql, guardFixture, prepareFixture, root } from './rq005-local-fixture.mjs';
const require=createRequire(join(root,'apps/web/package.json'));
const {createClient}=require('@supabase/supabase-js');
let vite; let started=false;
const quote=value=>"'"+String(value).replaceAll("'","''")+"'";
try {
  prepareFixture(); guardFixture(); fixtureCli(['start','--exclude','realtime,storage-api,imgproxy,postgres-meta,studio,edge-runtime,logflare,vector,supavisor']); started=true;
  if(process.env.RQ025_REUSE_FIXTURE!=='1')fixtureCli(['db','reset','--local']);
  const keys=fixtureCredentials();const admin=createClient(fixtureApi,keys.serviceKey,{auth:{persistSession:false,autoRefreshToken:false}});
  const env={...process.env,VITE_SUPABASE_URL:fixtureApi,VITE_SUPABASE_PUBLISHABLE_KEY:keys.anonKey,RQ025_E2E:'1'};
  for(const role of ['ADMIN','AUTHOR','READER']){
    const email=`rq025-ui-${role.toLowerCase()}-${crypto.randomUUID().slice(0,8)}@example.test`,password=`Fixture-${crypto.randomUUID()}-Aa9!`;
    fixtureSql(`select app_private.operator_authorize_email(${quote(email)},true,'UI fixture','individualidades-site',${quote('AUTHORIZE '+email)});`);
    const account=await admin.auth.admin.createUser({email,password,email_confirm:true});assert.ifError(account.error);
    env[`RQ025_${role}_EMAIL`]=email;env[`RQ025_${role}_PASSWORD`]=password;
    if(role==='ADMIN')fixtureSql(`select app_private.operator_set_system_admin('${account.data.user.id}',true,'UI fixture','individualidades-site','GRANT SYSTEM ADMIN TO ${account.data.user.id}');`);
  }
  fixtureSql("insert into sheet_private.rpg_systems values('individualidades','Individualidades') on conflict do nothing;");
  env.RQ025_EQUIPMENT_NAME=fixtureSql("select definition->>'name' from content_private.items where content_type='equipment' and owner_id is null order by id limit 1;");
  mkdirSync(join(root,'tmp/rq025-ui'),{recursive:true});
  let log='';vite=spawn(process.execPath,[join(root,'apps/web/node_modules/vite/bin/vite.js'),join(root,'apps/web'),'--host','127.0.0.1','--port','4175','--strictPort'],{cwd:root,env,windowsHide:true,stdio:['ignore','pipe','pipe']});
  for(const stream of [vite.stdout,vite.stderr])stream.on('data',chunk=>{log=(log+chunk).slice(-2500);});
  let ready=false;for(let attempt=0;attempt<200;attempt++){if(vite.exitCode!==null)throw new Error('Vite failed: '+log);try{if((await fetch('http://127.0.0.1:4175')).ok){ready=true;break;}}catch{/* wait */}await delay(100);}assert.ok(ready,'fixture web server starts');
  const cli=realpathSync(join(root,'../../node_modules/@playwright/test/cli.js'));
  const child=spawn(process.execPath,[cli,'test','--config','playwright.rq025.config.ts'],{cwd:root,env,windowsHide:true,stdio:'inherit'});
  await new Promise((resolve,reject)=>{child.once('error',reject);child.once('exit',code=>code===0?resolve():reject(new Error('RQ025 browser failed ('+code+')')));});
  const result=JSON.parse(readFileSync(join(root,'tmp/rq025-ui/playwright.json'),'utf8'));
  writeFileSync(join(root,'docs/sources/rq025-template-ui-validation.json'),JSON.stringify({scope:'LOCAL isolated rq005-sheet-test',browser:'Chromium',expected:result.stats.expected,unexpected:result.stats.unexpected,viewports:[{width:1440,height:960,scope:'desktop handoff'},{width:1024,height:768,scope:'functional layout check; no visual acceptance inferred'}],flows:['System Admin assigns author','official catalog and Technique Modification selection','unsaved Link and browser Back guards','modal survives browser tab switch','live read-only preview','save/history/restore','stale revision preserves edits','lost response retries identical command','publish confirmed revision','discard preserves publications','granted user previews actual published content and creates Sheet','non-author denied'],screenshots:'tmp/rq025-ui',penpotLiveComparison:'pending connection',production:false},null,2)+'\n');
  console.log('RQ025 UI journey passed on isolated localhost. Screenshots: tmp/rq025-ui');
} finally {if(vite&&vite.exitCode===null) {vite.kill();await new Promise(resolve=>vite.once('exit',resolve));}if(started&&process.env.RQ025_KEEP_FIXTURE!=='1')fixtureCli(['stop','--no-backup']);}
