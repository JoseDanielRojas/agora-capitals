# 001 · Foundation — Design

## Overview
Scaffold the monorepo, wire Supabase (local + staging), base schema and RLS helpers, CI, Vercel, theme.

## Workspace
```
package.json            scripts: dev, build, lint, typecheck, test, test:db, test:e2e, db:reset, db:types
pnpm-workspace.yaml     apps/*, packages/*
turbo.json
apps/web                next, react, @supabase/ssr, @supabase/supabase-js, zod, tailwindcss, shadcn/ui
packages/config         tsconfig.base.json, eslint preset (incl. no-restricted-imports: server-only paths from client), prettier
packages/diagnostic     (empty, vitest configured)
packages/finance        (empty, vitest configured)
supabase/config.toml    local auth: email confirmations on, MFA TOTP enabled
```

## Base schema (migration `init_core`)
- Enums: `user_role (client, admin)`, `account_status (pending_payment, active, suspended)`, `diagnostic_result (not_ready, preparing, ready)`.
- `profiles` (see architecture §3), trigger to keep `updated_at`.
- `diagnostics` table shape (owned by 002, defined here as the shared contract with 003).
- `admin_audit_log` (append-only: revoke update/delete from all roles).
- Functions (security definer, `set search_path = ''`):
  - `is_admin() returns boolean` — `role='admin'` for `auth.uid()` **and** `auth.jwt()->>'aal' = 'aal2'`.
  - `is_active_client() returns boolean` — `status='active'` for `auth.uid()`.
- Policies: `profiles` select own or admin; update admin only. `diagnostics` select where `user_id = auth.uid()` or admin; no insert/update for anon/authenticated (server inserts with service role). `admin_audit_log` select admin only.
- Revoke all on `public` tables from `anon` by default.

## Supabase clients (`apps/web/src/lib/supabase/`)
- `browser.ts` — `createBrowserClient(url, anonKey)`.
- `server.ts` — `createServerClient` with Next cookies.
- `apps/web/src/server/supabase-admin.ts` — service role, `import "server-only"`.
- `proxy.ts` — refreshes session; gates `/dashboard/*` (requires session) and `/admin/*` (requires session + aal2, redirects to MFA challenge).

## CI (`.github/workflows/ci.yml`)
Jobs: `lint-typecheck-unit` (pnpm, turbo cache), `db` (supabase start; `supabase db reset`; `supabase test db`), `build`, `secrets` (gitleaks), `e2e` (Playwright against `next start` + local Supabase; only when `apps/web/**` changed).

## Seed (`supabase/seed.sql`)
Fake users created via `auth.users` inserts for local only: `admin@example.test` (MFA enrolled in tests via helper), `cliente.activo@example.test`, `cliente.pendiente@example.test`; three fake diagnostics, one per result. Use obviously fake names/phones (`+506 0000-0000`).

## Theme
Tailwind v4 CSS variables from identity manual: `--color-bg`, `--color-surface`, `--color-primary`, `--color-accent`, `--color-text`, `--font-sans`, `--font-display`. shadcn/ui generated with these tokens. Dark only.

## Security headers
`next.config.ts` `headers()`: HSTS, `Content-Security-Policy` (default-src 'self'; frame-src TradingView, Cal.com, gateway; script-src with nonce), `X-Content-Type-Options`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`.

## Test plan
| AC | Test |
| --- | --- |
| 001.2 | CI e2e smoke: home renders |
| 001.3–001.5 | CI config itself; deliberately failing sample on a throwaway branch |
| 001.6 | pgTAP: query `pg_tables` where `rowsecurity = false` in `public` → 0 rows |
| 001.7 | ESLint rule test + unit import test |
| 001.9 | Playwright asserts headers |
