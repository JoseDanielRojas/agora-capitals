# Contributing

Two developers build this MVP in parallel. This document is how we avoid stepping on each other.

## 1. The loop: spec → plan → tasks → code

```
          ┌─────────────┐   PR "spec(NNN)"   ┌──────────────┐   PRs "feat(NNN)"   ┌────────┐
 idea ──► │requirements │ ─► design.md ─►    │  tasks.md    │ ─► one task / PR ─► │ merged │
          └─────────────┘   reviewed by       └──────────────┘    (or small batch)  └────────┘
                            the other dev
```

1. **Spec PR first.** For a new feature (or a material change), open a PR that only adds/edits `specs/NNN-slug/requirements.md`, `design.md`, `tasks.md`. The other developer reviews it. Merge it before writing code — this is the cheapest moment to catch disagreements.
2. **Code PRs implement tasks.** Each PR implements one task or a small, coherent batch from `tasks.md`, names the task IDs in the title, and ticks them off.
3. **Spec drift.** If you discover the design is wrong mid-implementation, change `design.md` in the same PR and call it out at the top of the PR description.
4. **Acceptance.** A feature is done when every acceptance criterion in its `requirements.md` has a passing automated test (unit, pgTAP or Playwright) or a documented manual check, and its status in `specs/README.md` is set to `Done`.

## 2. Branch strategy (trunk-based)

- `main` is always deployable. It is protected: no direct pushes, PR + 1 approval from the other developer + green CI required, linear history.
- Short-lived branches off `main`, merged within ~1–3 days. Rebase on `main` rather than merging `main` into your branch.
- **Squash merge** into `main`. The squash title follows Conventional Commits.
- Branch names:
  - `spec/NNN-slug` — spec-only changes
  - `feat/NNN-short-desc` — feature work (e.g. `feat/002-classifier-config`)
  - `fix/NNN-short-desc` or `fix/short-desc`
  - `chore/short-desc`, `docs/short-desc`
- Every PR to `main` gets a **Vercel preview deployment** backed by a **Supabase preview branch** (or the shared `staging` project), so the reviewer can click through.
- Environments: `local` (Supabase CLI in Docker) → `preview` (per PR) → `staging` (= `main`) → `production` (promoted manually from a tagged `main` commit, `vYYYY.MM.DD`).

## 3. Working in parallel without collisions

- **Ownership by spec.** Each spec in `specs/README.md` has an owner. The owner writes the spec and does most of the code; the other developer reviews. Ownership can move, just update the index.
- **Migrations are the main collision point.** Rules:
  - One migration file per PR, named by `supabase migration new <desc>` (timestamped).
  - Before merging, rebase on `main` and run `pnpm db:reset` to make sure your migration still applies on top of everyone else's.
  - Never edit a migration that is already on `main`; add a new one.
  - Regenerate types (`pnpm db:types`) and commit them in the same PR.
- **Shared contracts first.** When two features meet (e.g. payments flips `profiles.status`, dashboard reads it), the contract (table/column/function/type) lands in a small PR first, then both sides build against it.
- **Stubs over waiting.** If you depend on unfinished work, code against the interface with a fake (e.g. a `FakePaymentProvider`) and keep going.
- Daily async check-in (a short message: yesterday / today / blocked) is enough. Use GitHub Issues linked to spec tasks if you want a board; the spec `tasks.md` stays the source of truth.

### Proposed initial split

| Track | Developer A | Developer B |
| --- | --- | --- |
| Week 1 (together) | `001-foundation`: repo, CI, Supabase schema base, auth wiring | pairs on `001` (RLS helpers, test harness) |
| Funnel & content | `002-diagnostic`, `010-admin-panel`, `009-education-agent` | — |
| Access & dashboard | — | `003-accounts-access`, `004-payments`, `005-dashboard-shell`, `006-market-data` |
| Later | `007-capital-portfolio` (calculations) | `008-departments-3d` |
| Cross-cutting | `011-notifications-email` (A), `012-privacy-ops` (B) | |

Rationale: track A owns everything Alejandro *feeds* (diagnostic, lessons, admin data); track B owns everything the client *experiences* after signup. The only hard contract between them early on is the `diagnostics` table (A) ↔ invite/account linking (B), which is defined in `001-foundation`.

## 4. Pull requests

- Use the PR template. Link the spec and list task IDs.
- Keep PRs small (< ~400 changed lines excluding generated files) — easier review, fewer conflicts.
- CI must pass: lint, typecheck, unit tests, pgTAP, build, secret scan; Playwright on PRs that touch `apps/web`.
- Reviewer checklist: matches the spec? RLS + test for any new table? no secrets / real data? input validated? Spanish UI copy? accessible and mobile-friendly?

## 5. Commits

Conventional Commits with task IDs:

```
feat(diagnostic): persist submissions linked to email [T-002.06]
fix(payments): ignore duplicate webhook events [T-004.07]
spec(007): define rebalance tolerance bands
```

## 6. Secrets and data

- Secrets only in Vercel / Supabase / GitHub Actions secret stores. Locally in `.env.local` (git-ignored). `.env.example` lists names, never values.
- Never paste real diagnostics, emails or financial data into issues, PRs, chats or AI tools. Use the fake seed.
- If a secret leaks: rotate it immediately, then tell the other developer and Alejandro.
