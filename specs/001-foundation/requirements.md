# 001 · Foundation — Requirements

- Status: Draft
- Owner: A + B (pair)
- Brief reference: §1, §5, §6, §7 (repo, secrets)

## Context
Everything else builds on a working monorepo, a Supabase schema with RLS helpers, auth wiring, CI and the AGORA visual theme. Doing this together in week 1 gives both developers the same mental model.

## User stories
- As a developer, I want one command to run the whole app locally with fake data, so that I can work without touching shared environments.
- As a developer, I want CI to block unsafe or broken changes, so that `main` is always deployable.
- As a reviewer, I want a preview URL per PR, so that I can verify behaviour without checking out the branch.

## Acceptance criteria
- **AC-001.1** The repository shall contain `apps/web` (Next.js, TS strict), `packages/diagnostic`, `packages/finance`, `packages/config`, and `supabase/` managed by pnpm workspaces + Turborepo.
- **AC-001.2** WHEN a developer runs `pnpm install && supabase start && pnpm db:reset && pnpm dev`, the app shall start at `localhost:3000` with fake seed data (including one admin, one active client, one pending client).
- **AC-001.3** WHEN a PR is opened, CI shall run lint, typecheck, unit tests, pgTAP tests, build and secret scan, and the PR shall not be mergeable unless all pass.
- **AC-001.4** WHEN a PR is opened, a Vercel preview deployment shall be created.
- **AC-001.5** IF a commit contains a secret pattern, THEN CI (gitleaks) shall fail. `.env*` files other than `.env.example` shall be git-ignored.
- **AC-001.6** The base schema shall enable RLS on every table in `public`, and a pgTAP test shall assert that no `public` table has RLS disabled.
- **AC-001.7** The app shall provide Supabase clients for: browser (anon), server components/actions (user session via cookies), and server-only admin (service role, `import "server-only"`).
- **AC-001.8** The app shall apply the AGORA dark theme (colors, typography from the identity manual) via Tailwind tokens and render a styled placeholder home.
- **AC-001.9** Security headers (HSTS, CSP baseline, frame-ancestors, referrer policy) shall be set for all routes.

## Non-functional requirements
- Node LTS, pnpm pinned via `packageManager`. Latest stable Next.js (16.x) pinned.
- Lighthouse performance ≥ 90 on the placeholder home (mobile).

## Out of scope
Feature screens. Production Supabase project (staging only in this spec).

## Open questions
- Identity manual files (fonts, hex values) — need from Alejandro.
