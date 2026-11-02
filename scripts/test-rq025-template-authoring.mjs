import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
import { spawn } from 'node:child_process';
import { fixtureSql, fixtureCli, prepareFixture, guardFixture, root } from './rq005-local-fixture.mjs';
guardFixture();
assert.match(fixtureSql("begin;set local role sheet_api;select individualidades_private.valid_template_definition(individualidades_private.empty_template_definition());rollback;"),/^t$/m);
const tap = fixtureSql(readFileSync(new URL('../supabase/tests/template_authoring.test.sql',import.meta.url),'utf8'));
assert.match(tap,/1\.\.44/);
assert.doesNotMatch(tap,/not ok/);
const actor=crypto.randomUUID(), command=crypto.randomUUID();
const email=`rq025-${actor}@example.test`;
const asActor=`select set_config('request.jwt.claim.sub','${actor}',true); set local role authenticated;`;
const created = fixtureSql(`begin;
select app_private.operator_authorize_email('${email}',true,'Race fixture','individualidades-site','AUTHORIZE ${email}');
insert into auth.users(id,aud,role,email,email_confirmed_at,raw_app_meta_data,raw_user_meta_data,created_at,updated_at) values('${actor}','authenticated','authenticated','${email}',now(),'{"provider":"email"}','{}',now(),now());
select app_private.operator_set_system_admin('${actor}',true,'Race fixture','individualidades-site','GRANT SYSTEM ADMIN TO ${actor}');
${asActor}
select public.create_template('Concurrent fixture','${email}','${command}'); commit;`).split('\n').find(line=>line.startsWith('{'));
const ids=JSON.parse(created);
function call(operation,head,payload='null') {
 return `select public.template_authoring('${operation}','${ids.templateId}','${ids.versionId}','${crypto.randomUUID()}','${head}',${payload});`;
}
function read() {return JSON.parse(fixtureSql(`begin;${asActor} select public.template_authoring('READ','${ids.templateId}','${ids.versionId}');commit;`).split('\n').find(line=>line.startsWith('{')));}
function worker(sql,ready) {
 const child=spawn('docker',['exec','-i','supabase_db_rq005-sheet-test','psql','-X','-U','postgres','-d','postgres','-v','ON_ERROR_STOP=1','-At'],{cwd:root,windowsHide:true,stdio:['pipe','pipe','pipe']});
 let out='',err='';
 child.stdout.on('data',chunk=>{out+=chunk; if(out.includes('revisionId')||out.includes('versionLabel'))ready?.();});
 child.stderr.on('data',chunk=>{err+=chunk;});
 child.stdin.end(`begin;${asActor}${sql}commit;`);
 return new Promise((resolve,reject)=>{child.once('error',reject);child.once('exit',code=>resolve({code,out,err}));});
}
async function orderedRace(first,second,error) {
 let release; const started=new Promise(resolve=>{release=resolve;});
 const winner=worker(first+'select pg_sleep(0.5);',release);
 await Promise.race([started,winner.then(result=>{throw new Error('First transaction failed: '+result.err);})]);
 const loser=worker(second);
 const [a,b]=await Promise.all([winner,loser]);
 assert.equal(a.code,0,a.err); assert.notEqual(b.code,0); assert.match(b.err,error);
}
let state=read();
const payload=`'${JSON.stringify({...state.definition,values:{...state.definition.values,strength:6}}).replaceAll("'","''")}'::jsonb`;
await orderedRace(call('SAVE',state.revisionId,payload),call('SAVE',state.revisionId,payload),/Revision conflict/);
state=read();
await orderedRace(call('SAVE',state.revisionId,payload),`select public.publish_template_revision('${ids.templateId}','${ids.versionId}','${state.revisionId}');`,/Revision conflict/);
state=read();
await orderedRace(`select public.publish_template_revision('${ids.templateId}','${ids.versionId}','${state.revisionId}');`,call('SAVE',state.revisionId,payload),/Resource unavailable/);
// Races require committed fixtures; restore only this verified disposable project afterwards.
prepareFixture();
fixtureCli(['db','reset','--local']);
const regression=fixtureCli(['test','db']);
assert.match(regression,/All tests successful/);
const databaseRegressionAssertions=Number(/Tests=(\d+)/.exec(regression)?.[1]);
assert.ok(databaseRegressionAssertions>=35);
const evidence={scope:'LOCAL isolated rq005-sheet-test',pgTapAssertions:44,databaseRegressionAssertions,concurrentSaves:'one commit, one revision conflict',saveBeforePublish:'publish rejects stale head',publishBeforeSave:'save rejected',production:false};
writeFileSync(new URL('../docs/sources/rq025-template-authoring-validation.json',import.meta.url),JSON.stringify(evidence,null,2)+'\n');
console.log(JSON.stringify(evidence));
