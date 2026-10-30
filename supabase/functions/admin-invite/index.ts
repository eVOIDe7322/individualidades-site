import { createClient } from "npm:@supabase/supabase-js@2.118.0";

const siteUrl = Deno.env.get("SUPABASE_SITE_URL") ?? "http://127.0.0.1:5173";
const allowedOrigins = new Set([siteUrl, "http://127.0.0.1:5173", "http://localhost:5173"]);

function response(request: Request, status: number, body: Record<string, string>) {
  const origin = request.headers.get("origin") ?? "";
  const headers = new Headers({ "content-type": "application/json", "cache-control": "no-store", vary: "Origin" });
  if (allowedOrigins.has(origin)) {
    headers.set("access-control-allow-origin", origin);
    headers.set("access-control-allow-headers", "authorization, apikey, content-type, x-client-info");
    headers.set("access-control-allow-methods", "POST, OPTIONS");
  }
  return new Response(status === 204 ? null : JSON.stringify(body), { status, headers });
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") return response(request, 204, {});
  if (request.method !== "POST") return response(request, 405, { error: "Não foi possível concluir a operação." });

  const authorization = request.headers.get("authorization");
  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!authorization?.startsWith("Bearer ") || !url || !anonKey || !serviceKey) {
    return response(request, 401, { error: "Não foi possível concluir a operação." });
  }

  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
  const { data: userData, error: userError } = await caller.auth.getUser();
  if (userError || !userData.user) return response(request, 401, { error: "Não foi possível concluir a operação." });

  const { data: isAdmin, error: roleError } = await caller.rpc("current_user_is_system_admin");
  if (roleError || isAdmin !== true) return response(request, 403, { error: "Não foi possível concluir a operação." });

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return response(request, 400, { error: "Não foi possível concluir a operação." });
  }
  if (!payload || typeof payload !== "object") return response(request, 400, { error: "Não foi possível concluir a operação." });
  const body = payload as Record<string, unknown>;
  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const reason = typeof body.reason === "string" ? body.reason.trim() : "";
  if (!email || email.length > 320 || !/^\S+@\S+\.\S+$/.test(email) || !reason || reason.length > 500) {
    return response(request, 400, { error: "Não foi possível concluir a operação." });
  }

  const { data: allowlistId, error: allowlistError } = await caller.rpc("admin_set_email_authorization", {
    email,
    allowed: true,
    reason,
  });
  if (allowlistError || typeof allowlistId !== "string") {
    return response(request, 400, { error: "Não foi possível concluir a operação." });
  }

  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
  const { error: inviteError } = await admin.auth.admin.inviteUserByEmail(email, {
    redirectTo: `${siteUrl}/auth/callback`,
  });
  if (inviteError) return response(request, 409, { error: "Não foi possível concluir a operação." });

  const { error: auditError } = await caller.rpc("admin_record_invitation_sent", {
    allowlist_id: allowlistId,
    reason,
  });
  if (auditError) return response(request, 500, { error: "Não foi possível concluir a operação." });

  return response(request, 202, { status: "accepted" });
});
