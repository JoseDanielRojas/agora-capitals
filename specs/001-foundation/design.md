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
supabase/config.jsonc   local auth: email confirmations on, MFA TOTP enabled (CLI v3 uses JSONC, not TOML)
```

## Base schema (migration `init_core`)
- Enums: `user_role (client, admin)`, `account_status (pending_payment, active, suspended)`, `diagnostic_result (not_ready, preparing, ready)`.
- `profiles` (see architecture §3), trigger to keep `updated_at`.
- `diagnostics` table shape (owned by 002, defined here as the shared contract with 003). Columns `questions_version`, `rules_version` and `result_reasons` are **not** created here: 002's `diagnostic_rules` migration adds them (with the FK to `classification_rules`).
- `admin_audit_log` (append-only: revoke update/delete from all roles).
- Functions (security definer, `set search_path = ''`):
  - `is_admin() returns boolean` — `role='admin'` for `auth.uid()` **and** `auth.jwt()->>'aal' = 'aal2'`.
  - `is_active_client() returns boolean` — `status='active'` for `auth.uid()`.
- Policies: `profiles` select own or admin; update admin only. `diagnostics` select where `user_id = auth.uid()` or admin; no insert/update for anon/authenticated (server inserts with service role). `admin_audit_log` select admin only.
- Revoke all on `public` tables from `anon` by default. Also revoke Supabase's default privileges (tables, sequences, functions) from `anon`/`authenticated` so every new object is denied until a migration grants it explicitly.
- `profiles` update grant to `authenticated` is column-scoped (`role`, `status`, `activated_at`); RLS restricts it to admins.
- `admin_audit_log`: `actor_id`/`target_user_id` have no FK so entries survive account deletion; a trigger blocks UPDATE/DELETE/TRUNCATE even for the table owner; the service role may insert.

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
Until the identity manual arrives, token values are placeholders and fonts are system stacks (no web-font download). Tailwind v4 CSS variables from identity manual: `--color-bg`, `--color-surface`, `--color-primary`, `--color-accent`, `--color-text`, `--font-sans`, `--font-display`. shadcn/ui generated with these tokens. Dark only.

## Security headers
`next.config.ts` `headers()`: HSTS, `X-Content-Type-Options`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`.

`Content-Security-Policy` is set in `proxy.ts` instead (a nonce must be generated per request, which static `headers()` cannot do), built by `src/lib/security/csp.ts`: default-src 'self'; script-src 'self' 'nonce-…' 'strict-dynamic'; style-src 'self' 'unsafe-inline' (UI primitives use inline style attributes); connect-src Supabase https + wss; frame-src TradingView, Cal.com (payment gateway added when chosen); frame-ancestors 'none'. The root layout reads request headers so every page renders dynamically and carries the nonce.

## Test plan
| AC | Test |
| --- | --- |
| 001.2 | CI e2e smoke: home renders |
| 001.3–001.5 | CI config itself; deliberately failing sample on a throwaway branch |
| 001.6 | pgTAP: query `pg_tables` where `rowsecurity = false` in `public` → 0 rows |
| 001.7 | ESLint rule test + unit import test |
| 001.9 | Playwright asserts headers |

## Implementation notes (PR for T-001.01–T-001.12)
- Divergences from the original design are folded into the sections above: `config.jsonc`, CSP in `proxy.ts`, `diagnostics` columns deferred to 002, default-privilege revokes, placeholder theme.
- CI pulls Supabase images from Docker Hub (`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`) and also checks that `database.types.ts` matches the migrations.
- The ESLint `no-restricted-imports` rule applies to `src/components/**`, `src/lib/supabase/browser.ts` and `*.client.tsx`; every `src/server/**` module also imports `server-only`, which fails the build if it reaches a client bundle.
- Gating logic lives in the pure `src/lib/auth/route-gate.ts` (unit tested); `/admin/mfa` needs a session but not `aal2`.
