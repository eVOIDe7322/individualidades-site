import assert from "node:assert/strict";
import test from "node:test";
import { createAdminListAccessHandler } from "../supabase/functions/admin-list-access/handler.mjs";

const authRows = [{ email: "allowed@example.test", authorization_active: true, has_active_account: true, has_disabled_account: false, authorized_at: "2026-11-02T00:00:00Z" }];

function createHandler({ isAdmin = true, userError = null, listError = null, listUsers = async () => ({ data: { users: [] }, error: null }), maxPages = 100 } = {}) {
  const caller = {
    auth: { getUser: async () => ({ data: { user: userError ? null : { id: "synthetic-admin" } }, error: userError }) },
    rpc: async name => {
      if (name === "current_user_is_system_admin") return { data: isAdmin, error: null };
      return listError ? { data: null, error: listError } : { data: authRows, error: null };
    },
  };
  const admin = { auth: { admin: { listUsers } } };
  return createAdminListAccessHandler({
    siteUrl: "http://127.0.0.1:5173",
    getEnv: name => ({ SUPABASE_URL: "http://127.0.0.1:55341", SUPABASE_ANON_KEY: "anon", SUPABASE_SERVICE_ROLE_KEY: "service" })[name],
    createClient: (_url, key) => key === "service" ? admin : caller,
    maxPages,
  });
}

function postRequest({ token = "synthetic-jwt" } = {}) {
  return new Request("http://local/functions/v1/admin-list-access", {
    method: "POST",
    headers: { ...(token ? { authorization: `Bearer ${token}` } : {}), origin: "http://127.0.0.1:5173", "content-type": "application/json" },
    body: "{}",
  });
}

test("missing session and invalid user fail closed", async () => {
  const missing = await createHandler()(postRequest({ token: "" }));
  assert.equal(missing.status, 401);
  const invalid = await createHandler({ userError: new Error("invalid JWT") })(postRequest());
  assert.equal(invalid.status, 401);
});

test("non-admin and disabled/revoked admin cannot access the directory", async () => {
  const response = await createHandler({ isAdmin: false })(postRequest());
  assert.equal(response.status, 403);
});

test("RPC and Auth Admin API failures return generic non-cacheable errors", async () => {
  const rpcFailure = await createHandler({ listError: new Error("database failure") })(postRequest());
  assert.equal(rpcFailure.status, 500);

  const authFailure = await createHandler({ listUsers: async () => { throw new Error("Auth Admin API failure"); } })(postRequest());
  assert.equal(authFailure.status, 500);
  assert.equal(authFailure.headers.get("cache-control"), "no-store");
  assert.deepEqual(await authFailure.json(), { error: "Não foi possível carregar os acessos." });
});

test("Auth identities outside the allowlist are omitted", async () => {
  const response = await createHandler({
    listUsers: async () => ({ data: { users: [
      { email: "allowed@example.test", email_confirmed_at: "2026-11-01T00:00:00Z" },
      { email: "not-allowed@example.test", email_confirmed_at: "2026-11-01T00:00:00Z" },
    ] }, error: null }),
  })(postRequest());
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.deepEqual(body.entries.map(entry => entry.email), ["allowed@example.test"]);
});

test("Auth pagination beyond the supported bound fails closed", async () => {
  const response = await createHandler({
    maxPages: 1,
    listUsers: async () => ({ data: { users: Array.from({ length: 1000 }, () => ({ email: "unlisted@example.test" })) }, error: null }),
  })(postRequest());
  assert.equal(response.status, 500);
  assert.deepEqual(await response.json(), { error: "Não foi possível carregar os acessos." });
});
