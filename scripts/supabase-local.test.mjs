import assert from "node:assert/strict";
import test from "node:test";
import { assertLocalApiUrl, assertLocalProjectIdentity } from "./supabase-local.mjs";

const localConfig = 'project_id = "individualidades-site"';

test("accepts only the known local Supabase project without a linked ref", () => {
  assert.doesNotThrow(() => assertLocalProjectIdentity(localConfig, false));
  assert.throws(() => assertLocalProjectIdentity('project_id = "production"', false), /project_id local/);
  assert.throws(() => assertLocalProjectIdentity(localConfig, true), /project-ref vinculado/);
});

test("accepts loopback API URL and rejects remote hosts or ports", () => {
  assert.doesNotThrow(() => assertLocalApiUrl("http://127.0.0.1:54321"));
  assert.doesNotThrow(() => assertLocalApiUrl("http://localhost:54321"));
  assert.doesNotThrow(() => assertLocalApiUrl("http://127.0.0.1:55341"));
  assert.throws(() => assertLocalApiUrl("http://127.0.0.1:55342"), /fora do Supabase local/);
  assert.throws(() => assertLocalApiUrl("https://project.supabase.co"), /fora do Supabase local/);
  assert.throws(() => assertLocalApiUrl("http://192.168.1.20:54321"), /fora do Supabase local/);
  assert.throws(() => assertLocalApiUrl("http://127.0.0.1:54322"), /fora do Supabase local/);
});
