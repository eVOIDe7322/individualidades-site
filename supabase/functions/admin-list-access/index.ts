import { createClient } from "npm:@supabase/supabase-js@2.118.0";
import { createAdminListAccessHandler } from "./handler.mjs";

const handler = createAdminListAccessHandler({
  siteUrl: Deno.env.get("SUPABASE_SITE_URL") ?? "http://127.0.0.1:5173",
  getEnv: (name: string) => Deno.env.get(name),
  createClient,
});

Deno.serve(handler);
