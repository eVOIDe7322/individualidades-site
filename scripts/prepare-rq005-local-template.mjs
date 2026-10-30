// Local development fixture, not an authoring/publication API.
import { spawnSync } from "node:child_process";
import { assertLocalSupabaseTarget } from "./supabase-local.mjs";
import { individualidadesRulesetSourceHash } from "../packages/domain/src/systems/individualidades/index.ts";

assertLocalSupabaseTarget();
const email = process.argv[2]?.trim().toLowerCase();
if (!email || !/^[^\s@']+@[^\s@']+$/.test(email)) throw new Error("Pass the existing authorized local account email as an argument.");
const sql = value => "'" + value.replaceAll("'", "''") + "'";
const result = spawnSync("docker", ["exec", "-i", "supabase_db_individualidades-site", "psql", "-X", "-U", "postgres", "-d", "postgres", "-v", "ON_ERROR_STOP=1"], {
  encoding: "utf8", windowsHide: true, input: `begin;
do $$ declare actor uuid; begin
 select u.id into actor from auth.users u join app_private.account_access a on a.user_id=u.id
 join app_private.authorized_emails e on e.normalized_email=a.normalized_email
 where lower(u.email)=${sql(email)} and u.email_confirmed_at is not null and a.account_state='ACTIVE' and a.can_access_app and e.is_active;
 if actor is null then raise exception 'Existing confirmed active local account required'; end if;
 insert into sheet_private.rpg_systems values('individualidades','Individualidades') on conflict do nothing;
 insert into sheet_private.templates(id,system_id,author_user_id,name) values('a0050000-0000-4000-8000-000000000001','individualidades',actor,'Individualidades — Ficha em branco') on conflict do nothing;
 if not exists(select 1 from sheet_private.templates where id='a0050000-0000-4000-8000-000000000001' and author_user_id=actor) then raise exception 'Local fixture belongs to another author'; end if;
 insert into sheet_private.template_versions(id,template_id,system_id,author_user_id,version_label,definition_key,format_version,source_hash,published_at)
 values('a0050000-0000-4000-8000-000000000002','a0050000-0000-4000-8000-000000000001','individualidades',actor,'1','blank-character-v1',1,${sql(individualidadesRulesetSourceHash)},now()) on conflict do nothing;
 insert into sheet_private.template_grants values('a0050000-0000-4000-8000-000000000001',actor) on conflict do nothing;
end $$;
commit;`,
});
if (result.error || result.status !== 0) throw new Error("Local fixture setup failed: " + (result.stderr || result.error?.message));
console.log("Blank local Template and explicit grant prepared. No Sheet or remote data created.");
