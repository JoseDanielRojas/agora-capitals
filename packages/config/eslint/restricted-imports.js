/**
 * Import restrictions that keep server-only code out of the browser bundle.
 *
 * Code under `apps/web/src/server/**` may hold the Supabase service_role key,
 * payment secrets, etc. It must never be imported from a Client Component.
 * Next.js already fails the build if a "server-only" module reaches the client;
 * this lint rule catches it earlier, in the editor and in CI.
 */

/** Patterns that resolve to server-only modules. */
export const serverOnlyPatterns = ["@/server", "@/server/*", "**/server/*", "**/server"];

export const serverOnlyMessage =
  "Server-only module: do not import src/server/** from client code ('use client' files, src/components/**, src/lib/supabase/browser.ts).";

/** `no-restricted-imports` options for client-side files. */
export const clientRestrictedImports = {
  patterns: [{ group: serverOnlyPatterns, message: serverOnlyMessage }],
};
