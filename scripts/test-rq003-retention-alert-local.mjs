import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { assertLocalSupabaseTarget } from "./supabase-local.mjs";

const root = process.cwd();
let syntheticRunId;
let originalState;
let testOwnsState = false;

function query(sql, label = "SQL query") {
  const result = spawnSync("docker", [
    "exec", "supabase_db_individualidades-site", "psql", "-U", "postgres", "-d", "postgres",
    "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1", "-c", sql,
  ], {
    cwd: root,
    encoding: "utf8",
    windowsHide: true,
  });
  if (result.error || result.status !== 0) {
    const detail = `${result.error?.message ?? ""} ${result.stdout ?? ""} ${result.stderr ?? ""}`
      .replace(/https:\/\/discord\.com\/api\/webhooks\/\S+/gi, "[WEBHOOK REDACTED]")
      .replace(/eyJ[A-Za-z0-9._-]{20,}/g, "[JWT REDACTED]")
      .slice(-700);
    throw new Error(`LOCAL retention-alert SQL operation failed (${label}). ${detail}`);
  }
  return result.stdout.trim();
}

function literal(value) {
  return `'${String(value).replaceAll("'", "''")}'`;
}

function clearTestState() {
  query(`
    update app_private.access_audit_alert_state set
      alert_key=null, request_id=null, request_started_at=null, attempts=0,
      last_http_status=null, delivered_at=null, updated_at=now()
    where singleton
  `, "reset alert state");
  if (syntheticRunId) query(`delete from cron.job_run_details where runid=${Number(syntheticRunId)}`, "remove synthetic cron run");
}

try {
  assertLocalSupabaseTarget();
  const stateOutput = query(`select to_jsonb(state)::text from app_private.access_audit_alert_state state where singleton`, "read alert state");
  originalState = stateOutput ? JSON.parse(stateOutput) : null;
  if (originalState?.alert_key || originalState?.request_id) {
    throw new Error("A LOCAL retention alert is already active; resolve it before running the synthetic delivery test.");
  }
  testOwnsState = true;

  const runOutput = query(`
    insert into cron.job_run_details(jobid,runid,job_pid,database,username,command,status,return_message,start_time,end_time)
    select jobid,(select coalesce(min(runid),0)-1 from cron.job_run_details),0,current_database(),session_user,'RQ-003 synthetic retention alert test','failed',
      'synthetic test failure',clock_timestamp(),clock_timestamp()
    from cron.job where jobname='purge-expired-access-audit'
    returning runid
  `, "create synthetic cron failure");
  syntheticRunId = Number(runOutput.split(/\s+/).find((value) => /^-?\d+$/.test(value)));
  assert.ok(Number.isSafeInteger(syntheticRunId) && syntheticRunId !== 0, "synthetic failed purge run is recorded");

  let state;
  for (let attempt = 0; attempt < 12; attempt += 1) {
    query("select app_private.monitor_access_audit_retention()", "invoke monitor");
    const stateOutput = query(`select json_build_object('alert_key',alert_key,'request_id',request_id,'attempts',attempts,'last_http_status',last_http_status,'delivered_at',delivered_at)::text from app_private.access_audit_alert_state where singleton`, "read delivery state");
    state = stateOutput ? JSON.parse(stateOutput) : null;
    if (state?.delivered_at) break;
    await new Promise((resolve) => setTimeout(resolve, 1_000));
  }

  assert.equal(state?.alert_key, `purge-failed:${syntheticRunId}`, "monitor detected the synthetic purge failure");
  assert.ok(state?.delivered_at, "monitor received and recorded the webhook response");
  assert.equal(Number(state.last_http_status), 204, "Discord accepted the end-to-end synthetic failure alert");
  console.log(JSON.stringify({ result: "PASS", checks: ["synthetic-purge-failure-detected", "discord-delivery-confirmed"], target: "local", status: 204 }));
} catch (error) {
  console.error(`RQ-003 local retention alert failed: ${error instanceof Error ? error.message : "unknown error"}`);
  process.exitCode = 1;
} finally {
  try {
    if (testOwnsState) {
      clearTestState();
      if (originalState) {
        query(`update app_private.access_audit_alert_state set alert_key=${originalState.alert_key ? literal(originalState.alert_key) : "null"}, request_id=${originalState.request_id ?? "null"}, request_started_at=${originalState.request_started_at ? literal(originalState.request_started_at) : "null"}, attempts=${Number(originalState.attempts) || 0}, last_http_status=${originalState.last_http_status ?? "null"}, delivered_at=${originalState.delivered_at ? literal(originalState.delivered_at) : "null"}, updated_at=now() where singleton`);
      }
      const leftoverRuns = Number(query("select count(*) from cron.job_run_details where command='RQ-003 synthetic retention alert test'", "verify synthetic cron cleanup"));
      if (leftoverRuns !== 0) {
        console.error("Synthetic cron history cleanup did not remove the test record.");
        process.exitCode = 1;
      }
    }
  } catch {
    console.error("LOCAL synthetic cron row or retention-alert state cleanup failed; inspect the LOCAL database before continuing.");
    process.exitCode = 1;
  }
}
