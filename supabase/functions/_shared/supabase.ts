import { createClient, type SupabaseClient, type User } from "@supabase/supabase-js";

import { HttpError } from "./http.ts";

/**
 * Service-role client. Bypasses RLS, so every function using it MUST first
 * authenticate the caller (getCaller) and authorise the specific action.
 * SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY are injected by the platform.
 */
export function adminClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL");
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !key) throw new Error("Supabase service credentials are not configured");
  return createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/** Resolves the signed-in user from the request's bearer token, or 401s. */
export async function getCaller(admin: SupabaseClient, req: Request): Promise<User> {
  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "").trim();
  if (!token) throw new HttpError(401, "Missing bearer token");

  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user) throw new HttpError(401, "Invalid or expired session");
  return data.user;
}

export async function getProfileName(admin: SupabaseClient, userId: string): Promise<string> {
  const { data } = await admin.from("profiles").select("name").eq("id", userId).maybeSingle();
  return (data?.name as string | undefined)?.trim() || "A LawLink user";
}

/** Email comes from auth.users (verified source of truth), not from a client-editable column. */
export async function getUserEmail(admin: SupabaseClient, userId: string): Promise<string | null> {
  const { data, error } = await admin.auth.admin.getUserById(userId);
  if (error) return null;
  return data.user?.email ?? null;
}
