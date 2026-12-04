# Runbook: accounts and environments setup (spec 001)

Steps that need an account owner and cannot be done from code. They complete
**T-001.13** (Vercel + staging Supabase) and **T-001.14** (branch protection).
Accounts must belong to AGORA (docs/security.md, "Accounts owned by AGORA");
developers are collaborators.

Never paste a key into a chat, issue, PR or doc. Copy it straight from the
provider's dashboard into the other provider's secret store.

## 1. Supabase staging project

1. In the AGORA Supabase organization, create a project named `agora-staging`
   (region closest to Costa Rica, e.g. `us-east-1`). Save the database password
   in AGORA's password manager.
2. **Authentication → Providers → Email:** enable *Confirm email* and
   *Secure password change*. Set the minimum password length to 10.
   Turn on *Leaked password protection* if the plan offers it.
3. **Authentication → Multi-Factor:** enable *TOTP* (enroll + verify).
4. **Authentication → URL Configuration:**
   - Site URL: the staging URL Vercel gives you in step 2 (e.g. `https://agora-capitals.vercel.app`).
   - Redirect URLs: add `https://*-<vercel-team-slug>.vercel.app/**` so preview
     deployments can complete sign-in flows.
5. Apply the migrations (never the seed) from a clean checkout of `main`:

   ```bash
   pnpm exec supabase login               # opens the browser
   pnpm exec supabase link --project-ref <project-ref>
   pnpm exec supabase db push             # applies supabase/migrations only
   ```

   Do **not** run `db reset` or load `seed.sql` against staging or production.
6. **Project Settings → API Keys:** you will need the project URL, the
   publishable/anon key and the secret/service-role key for Vercel. Either the
   legacy `anon` JWT or the new `sb_publishable_…` key works for
   `NEXT_PUBLIC_SUPABASE_ANON_KEY`; either `service_role` or `sb_secret_…` works
   for `SUPABASE_SERVICE_ROLE_KEY`.

## 2. Vercel project

1. In the AGORA Vercel team, **Add New → Project** and import
   `agora-capitals` from GitHub (install the Vercel GitHub app on the repo when asked).
2. **Root Directory:** `apps/web`. Framework preset: Next.js. Leave install and
   build commands on their defaults (Vercel detects the pnpm workspace).
3. **Settings → Environment Variables** (all from step 1.6):

   | Name | Environments | Notes |
   | --- | --- | --- |
   | `NEXT_PUBLIC_SUPABASE_URL` | Production, Preview | `https://<ref>.supabase.co` |
   | `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Production, Preview | public by design; RLS protects data |
   | `SUPABASE_SERVICE_ROLE_KEY` | Production, Preview | mark **Sensitive**; bypasses RLS |

   Until a production Supabase project exists (spec 012), both environments
   point at `agora-staging`.
4. Deploy. Open a PR and confirm Vercel comments a preview URL (AC-001.4) and
   that the preview loads the placeholder home.
5. Paste the production URL into Supabase *Site URL* (step 1.4) if it changed.

## 3. Branch protection on `main` (T-001.14)

GitHub only enforces branch protection on **private** repositories for paid
plans (GitHub Pro for a personal account, or Team for an organization). If the
repo stays private on a free plan, upgrade or move it to AGORA's organization
first.

**Settings → Rules → Rulesets → New branch ruleset**, target `main`:

- Restrict deletions; block force pushes.
- Require a pull request before merging, **1 approval**, dismiss stale approvals.
  - While only one developer is on the repo, GitHub will not let you approve
    your own PR. Either set approvals to 0 until the second developer joins, or
    add yourself to the bypass list and remove it later.
- Require status checks to pass, with these checks (names as CI reports them):
  - `Lint, typecheck, unit tests`
  - `Database (migrations, pgTAP, types)`
  - `Build`
  - `Secret scan (gitleaks)`
  - `E2E (Playwright)` (skipped automatically on docs-only PRs; skipped counts as passed)
  - `Vercel` (after step 2)
- Require linear history. Allow **squash merge** only (Settings → General).

Done when: `git push origin main` from a local clone is rejected.

## 4. Optional, later

- Supabase **Branching** (one database per PR) can replace the shared staging
  database for previews; it needs a paid Supabase plan.
- Automate `supabase db push` to staging on merge to `main` with a
  `SUPABASE_ACCESS_TOKEN` GitHub Actions secret (follow-up task).
