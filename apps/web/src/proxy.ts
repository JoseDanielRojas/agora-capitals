import { createServerClient } from "@supabase/ssr";
import { type NextRequest, NextResponse } from "next/server";
import { gateRoute, type AuthAssuranceLevel } from "@/lib/auth/route-gate";
import { getPublicEnv } from "@/lib/env";
import { buildCsp, createNonce } from "@/lib/security/csp";
import type { Database } from "@/lib/supabase/database.types";

/**
 * Runs before every matched request (Next.js 16 "proxy", formerly middleware):
 * 1. Builds a nonce-based Content-Security-Policy (AC-001.9).
 * 2. Refreshes the Supabase session cookie.
 * 3. Gates /dashboard and /admin (UX only; RLS is the real control).
 */
export async function proxy(request: NextRequest) {
  const env = getPublicEnv();
  const nonce = createNonce();
  const csp = buildCsp({
    nonce,
    supabaseUrl: env.NEXT_PUBLIC_SUPABASE_URL,
    isDev: process.env.NODE_ENV === "development",
  });

  // Next.js reads the nonce from the request CSP header and applies it to its scripts.
  const requestHeaders = new Headers(request.headers);
  requestHeaders.set("x-nonce", nonce);
  requestHeaders.set("Content-Security-Policy", csp);

  const forward = () => NextResponse.next({ request: { headers: requestHeaders } });
  let response = forward();

  const supabase = createServerClient<Database>(
    env.NEXT_PUBLIC_SUPABASE_URL,
    env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll();
        },
        setAll(cookiesToSet) {
          for (const { name, value } of cookiesToSet) request.cookies.set(name, value);
          response = forward();
          for (const { name, value, options } of cookiesToSet) {
            response.cookies.set(name, value, options);
          }
        },
      },
    },
  );

  // getClaims() validates the JWT (signature + expiry) and refreshes it if needed.
  // Do not run other code between creating the client and this call.
  const { data } = await supabase.auth.getClaims();
  const claims = data?.claims;
  const aal =
    claims?.aal === "aal1" || claims?.aal === "aal2" ? (claims.aal as AuthAssuranceLevel) : null;

  const redirectTo = gateRoute(request.nextUrl.pathname, {
    authenticated: Boolean(claims?.sub),
    aal,
  });
  if (redirectTo) {
    const redirect = NextResponse.redirect(new URL(redirectTo, request.url));
    // Keep any refreshed session cookies on the redirect.
    for (const cookie of response.cookies.getAll()) redirect.cookies.set(cookie);
    redirect.headers.set("Content-Security-Policy", csp);
    return redirect;
  }

  response.headers.set("Content-Security-Policy", csp);
  return response;
}

export const config = {
  matcher: [
    // Everything except static assets and image optimization files.
    "/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp|ico|woff2?)$).*)",
  ],
};
