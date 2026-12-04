# 001 · Foundation — Tasks

- [x] **T-001.01** Init pnpm workspace + Turborepo + `packages/config` presets — *Done when:* `pnpm lint` and `pnpm typecheck` run on an empty workspace.
- [x] **T-001.02** Scaffold `apps/web` (Next.js 16, TS strict, App Router, Tailwind, shadcn/ui) — *Done when:* `pnpm dev` shows placeholder page.
- [x] **T-001.03** (P) Scaffold `packages/diagnostic` and `packages/finance` with Vitest — *Done when:* a sample test passes in `pnpm test`.
- [x] **T-001.04** `supabase init`; local config with email confirmations and TOTP MFA — *Done when:* `supabase start` works.
- [x] **T-001.05** Migration `init_core`: enums, `profiles`, `diagnostics`, `admin_audit_log`, `is_admin()`, `is_active_client()`, policies, revokes — *Done when:* `pnpm db:reset` succeeds.
- [x] **T-001.06** pgTAP harness + RLS-enabled-everywhere test + cross-tenant test for `diagnostics` — *Done when:* `pnpm test:db` passes.
- [x] **T-001.07** Fake `seed.sql` (admin, active client, pending client, 3 diagnostics) — *Done when:* data visible in Studio after reset.
- [x] **T-001.08** Supabase clients (browser/server/admin) + `proxy.ts` session refresh and route gating skeleton — *Done when:* unauthenticated `/dashboard` redirects to `/login`.
- [x] **T-001.09** `db:types` script and generated types committed — *Done when:* types import in `apps/web`.
- [ ] **T-001.10** AGORA theme tokens + base layout + fonts — *Done when:* placeholder matches identity manual colors.
  - Tokens, base layout and styled placeholder home are in place with **placeholder** colors and system fonts. Blocked on the identity manual (hex values, font files) from Alejandro; swapping values in `apps/web/src/app/globals.css` completes it.
- [x] **T-001.11** Security headers — *Done when:* Playwright header test passes.
- [x] **T-001.12** GitHub Actions CI (lint, typecheck, unit, db, build, gitleaks, e2e) — *Done when:* green on a PR.
- [ ] **T-001.13** *(account owner, see `docs/runbooks/accounts-setup.md` §1–2)* Vercel project + staging Supabase project (owned by AGORA), env vars set in Vercel — *Done when:* PR preview URL works against staging.
- [ ] **T-001.14** *(account owner, see `docs/runbooks/accounts-setup.md` §3)* Branch protection on `main` (PR, 1 approval, CI required, linear history) — *Done when:* direct push is rejected.
- [ ] **T-001.15** `.env.example` + README local setup verified on a clean clone by the other developer — *Done when:* second dev runs the app in < 15 min.
