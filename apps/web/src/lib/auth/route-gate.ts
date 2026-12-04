/**
 * Route gating rules applied by `src/proxy.ts`. This is UX only: authorization
 * is enforced by RLS in the database (constitution §II.9). Kept pure for tests.
 */
export type AuthAssuranceLevel = "aal1" | "aal2";

export interface SessionInfo {
  /** True when the request carries a valid Supabase session. */
  authenticated: boolean;
  /** Assurance level from the JWT `aal` claim; `aal2` means MFA was completed. */
  aal: AuthAssuranceLevel | null;
}

export const LOGIN_PATH = "/login";
export const ADMIN_MFA_PATH = "/admin/mfa";

const matches = (pathname: string, base: string) =>
  pathname === base || pathname.startsWith(`${base}/`);

/**
 * Returns the path to redirect to, or `null` to let the request through.
 * - `/dashboard/*` requires a session.
 * - `/admin/*` requires a session and `aal2`; `/admin/mfa` itself only needs a session.
 */
export function gateRoute(pathname: string, session: SessionInfo): string | null {
  const isDashboard = matches(pathname, "/dashboard");
  const isAdmin = matches(pathname, "/admin");

  if (!isDashboard && !isAdmin) return null;

  if (!session.authenticated) {
    return `${LOGIN_PATH}?next=${encodeURIComponent(pathname)}`;
  }

  if (isAdmin && !matches(pathname, ADMIN_MFA_PATH) && session.aal !== "aal2") {
    return ADMIN_MFA_PATH;
  }

  return null;
}
