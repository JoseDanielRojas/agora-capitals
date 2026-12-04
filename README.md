# AGORA Capitals

Web platform for AGORA Capitals: a public **financial readiness diagnostic** (`/diagnostico`) that qualifies prospects, and a private, paid **client dashboard** (`/dashboard`) with the client's diagnostic, capital, portfolio, market data, a 3D "office" of agents, the community link and an education agent. An **admin panel** (`/admin`) lets Alejandro manage diagnostics, payments, client data, official market data and lessons.

> Status: **foundation in progress**. The monorepo, base schema, RLS tests and CI come from spec [`001-foundation`](specs/001-foundation/). Feature screens follow in specs 002+.

## Where to start

| You want to… | Read |
| --- | --- |
| Understand the product | [`docs/product-brief.md`](docs/product-brief.md) (summary of the [original brief PDF](docs/source/mvp-brief-2026-11-25.pdf)) |
| Understand the system | [`docs/architecture.md`](docs/architecture.md) |
| Know why we picked each tool | [`docs/stack.md`](docs/stack.md) and [`docs/decisions/`](docs/decisions/) |
| Know the non-negotiable rules | [`specs/constitution.md`](specs/constitution.md) and [`docs/security.md`](docs/security.md) |
| Pick up work | [`specs/README.md`](specs/README.md) (feature index and status) |
| Open a branch or a PR | [`CONTRIBUTING.md`](CONTRIBUTING.md) |
| See what is still undecided | [`docs/open-decisions.md`](docs/open-decisions.md) |
| Work with Claude Code / AI agents | [`CLAUDE.md`](CLAUDE.md) |

## Stack at a glance

- **App:** Next.js (App Router, TypeScript, React Server Components) deployed on **Vercel**.
- **Data & auth:** **Supabase** — managed PostgreSQL, Supabase Auth (email + password, TOTP 2FA), Row Level Security, Postgres full-text search and `pgvector`.
- **UI:** Tailwind CSS + shadcn/ui, themed to the AGORA identity manual (dark).
- **Payments:** provider-agnostic adapter; gateway still to be chosen (see [ADR-0004](docs/decisions/0004-payment-adapter.md)).
- **Email:** Resend (transactional) with React Email templates.
- **3D office:** Three.js via React Three Fiber, lazy-loaded with a list fallback.
- **Education agent:** level (a) Postgres full-text search; level (b) RAG with an LLM, behind a feature flag and a monthly spend cap.
- **Tooling:** pnpm workspaces + Turborepo, Vitest, Playwright, pgTAP (RLS tests), ESLint, Prettier, GitHub Actions.

## Repository layout

```
apps/
  web/                 Next.js app: /diagnostico, /dashboard, /admin, /api
packages/
  diagnostic/          Pure TS: question schema, metric formulas, rule-based classifier
  finance/             Pure TS: Mi capital & Portafolio calculations (allocation, rebalance, stress test)
  config/              Shared tsconfig / eslint / prettier presets
supabase/
  migrations/          SQL migrations (schema, RLS policies, functions)
  seed.sql             Fake data only — never real diagnostics
  tests/               pgTAP tests, including cross-tenant access tests
docs/                  Architecture, stack, security, ADRs, product brief
specs/                 Spec-driven development: constitution + one folder per feature
```

## Local development

Prerequisites: Node 22 LTS (`.nvmrc`), pnpm 10 (`corepack enable`), Docker running.
The Supabase CLI is a dev dependency, so use it through `pnpm exec supabase`.

```bash
pnpm install
pnpm exec supabase start                 # local Postgres + Auth + Studio (Docker)
cp apps/web/.env.example apps/web/.env.local
pnpm exec supabase status -o env         # copy API_URL, ANON_KEY, SERVICE_ROLE_KEY into .env.local
pnpm db:reset                            # apply migrations + fake seed data
pnpm dev                                 # http://localhost:3000
```

Checks (run before declaring a task done):

```bash
pnpm lint          # eslint + prettier
pnpm typecheck
pnpm test          # unit tests (Vitest)
pnpm test:db       # RLS / pgTAP tests (needs supabase running)
pnpm test:e2e      # Playwright (first time: pnpm --filter @agora/web exec playwright install chromium)
pnpm db:types      # after any migration; commit the regenerated types
```

Local URLs: Studio http://127.0.0.1:54323 · emails (Mailpit) http://127.0.0.1:54324.

Fake seed accounts (local only), password `agora-local-only-123`:
`admin@example.test` (admin; enrol TOTP to reach `/admin`), `cliente.activo@example.test` (active),
`cliente.pendiente@example.test` (pending payment).

If `supabase start` cannot pull images from `ghcr.io` on your network, run it with
`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io` (CI does this).

Account and environment setup (Supabase staging, Vercel, branch protection):
[`docs/runbooks/accounts-setup.md`](docs/runbooks/accounts-setup.md).

## Team

Two developers work in parallel, coordinated through specs. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the branch strategy and the proposed ownership split.

Product owner: Alejandro Gomez (AGORA Capitals). Service accounts (domain, hosting, database, email, repository) belong to AGORA, with Alejandro as owner and developers as collaborators.
