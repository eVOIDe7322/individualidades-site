function jsonResponse(origin, allowedOrigins, status, body) {
  const headers = new Headers({ "content-type": "application/json", "cache-control": "no-store", vary: "Origin" });
  if (allowedOrigins.has(origin)) {
    headers.set("access-control-allow-origin", origin);
    headers.set("access-control-allow-headers", "authorization, apikey, content-type, x-client-info");
    headers.set("access-control-allow-methods", "POST, OPTIONS");
  }
  return new Response(status === 204 ? null : JSON.stringify(body), { status, headers });
}

export function createAdminListAccessHandler({ siteUrl, getEnv, createClient, pageSize = 1000, maxPages = 100 }) {
  const allowedOrigins = new Set([siteUrl, "http://127.0.0.1:5173", "http://localhost:5173"]);
  return async function handleAdminListAccess(request) {
    const origin = request.headers.get("origin") ?? "";
    if (request.method === "OPTIONS") return jsonResponse(origin, allowedOrigins, 204, {});
    if (request.method !== "POST") return jsonResponse(origin, allowedOrigins, 405, { error: "Não foi possível carregar os acessos." });

    const authorization = request.headers.get("authorization");
    const url = getEnv("SUPABASE_URL");
    const anonKey = getEnv("SUPABASE_ANON_KEY");
    const serviceKey = getEnv("SUPABASE_SERVICE_ROLE_KEY");
    if (!authorization?.startsWith("Bearer ") || !url || !anonKey || !serviceKey) {
      return jsonResponse(origin, allowedOrigins, 401, { error: "Não foi possível carregar os acessos." });
    }

    const caller = createClient(url, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: userData, error: userError } = await caller.auth.getUser();
    if (userError || !userData.user) return jsonResponse(origin, allowedOrigins, 401, { error: "Não foi possível carregar os acessos." });

    const { data: isAdmin, error: roleError } = await caller.rpc("current_user_is_system_admin");
    if (roleError || isAdmin !== true) return jsonResponse(origin, allowedOrigins, 403, { error: "Não foi possível carregar os acessos." });

    const { data, error: listError } = await caller.rpc("admin_list_authorized_emails");
    if (listError || !Array.isArray(data)) return jsonResponse(origin, allowedOrigins, 500, { error: "Não foi possível carregar os acessos." });
    const rows = data;
    const allowedEmails = new Set(rows.map(row => row.email));

    const admin = createClient(url, serviceKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const usersByEmail = new Map();
    try {
      let page = 1;
      while (page <= maxPages) {
        const { data: usersData, error: usersError } = await admin.auth.admin.listUsers({ page, perPage: pageSize });
        if (usersError) throw usersError;
        for (const user of usersData.users) {
          const email = user.email?.trim().toLowerCase();
          if (!email || !allowedEmails.has(email)) continue;
          usersByEmail.set(email, user.email_confirmed_at ? "CONFIRMED" : user.invited_at ? "SENT" : "UNCONFIRMED");
        }
        if (usersData.users.length < pageSize) break;
        page += 1;
      }
      if (page > maxPages) throw new Error("Auth user directory exceeds the supported page limit.");
    } catch {
      return jsonResponse(origin, allowedOrigins, 500, { error: "Não foi possível carregar os acessos." });
    }

    const entries = rows.map(row => ({
      email: row.email,
      accessStatus: !row.authorization_active ? "REVOKED"
        : row.has_active_account ? "ACTIVE"
          : row.has_disabled_account ? "DISABLED" : "PENDING",
      invitationStatus: usersByEmail.get(row.email) ?? "NONE",
      authorizedAt: row.authorized_at,
    }));
    return jsonResponse(origin, allowedOrigins, 200, { entries });
  };
}
