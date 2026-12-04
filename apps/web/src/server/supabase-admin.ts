import "server-only";
import { createClient } from "@supabase/supabase-js";
import { getPublicEnv } from "@/lib/env";
import type { Database } from "@/lib/supabase/database.types";
import { getServerEnv } from "./env";

/**
 * Service-role Supabase client. BYPASSES RLS.
 *
 * Use only for writes the design explicitly assigns to the server (e.g. inserting
 * a public diagnostic, processing a verified payment webhook). Never return its
 * raw results to a client without filtering, and log admin actions to
 * `admin_audit_log` (AC-001.7, constitution §II.9).
 */
export function createAdminClient() {
  const { NEXT_PUBLIC_SUPABASE_URL } = getPublicEnv();
  const { SUPABASE_SERVICE_ROLE_KEY } = getServerEnv();

  return createClient<Database>(NEXT_PUBLIC_SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
}
