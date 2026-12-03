# Technology stack and rationale

The brief (§6) suggests Next.js + Vercel + Supabase and lets the developers change it with justification. We keep it, because it fits the constraints better than the alternatives we considered. Versions: use the latest stable release at scaffold time (Next.js 16.x as of Dec 2026) and pin them in `package.json`.

| Layer | Choice | Why | Alternatives considered |
| --- | --- | --- | --- |
| Language | TypeScript (strict) everywhere | One language front to back; shared zod schemas and DB types | — |
| Web framework | **Next.js (App Router)** | SSR/RSC for fast mobile loads, Server Actions + Route Handlers for the backend (webhooks), huge ecosystem, first-class on Vercel | Remix/React Router 7 (fine, smaller ecosystem for our needs); SvelteKit (team familiarity) |
| Hosting | **Vercel** | Zero-ops, preview deploy per PR (great for 2-person review), env-scoped secrets, edge network | Netlify, Fly.io, Render |
| Database | **Supabase Postgres** | Managed Postgres with RLS as the authorization layer the brief requires, PITR backups, Realtime for instant unlock, FTS + `pgvector` for lessons in the same DB | Neon + separate auth (more glue); Firebase (no SQL/RLS, weaker relational model) |
| Auth | **Supabase Auth** | Proven provider (constitution: no hand-rolled auth), email verification, password recovery, TOTP MFA for admin, JWT readable by RLS | Clerk (great DX, but RLS integration is extra work and adds a vendor), Auth.js (more to build: MFA, flows) |
| DB access | `@supabase/ssr` + `supabase-js` with generated types; SQL migrations via Supabase CLI | RLS applies automatically with the user's JWT; migrations are plain SQL we review | Drizzle/Prisma (good, but bypass RLS unless carefully configured — risky for this project) |
| Validation | zod | Same schema in forms and server | valibot |
| UI | Tailwind CSS + shadcn/ui + Radix | Accessible primitives, own the code, easy to theme to the AGORA identity (dark) | MUI, Chakra |
| Charts | Recharts (or visx) | Donuts/bars for Mi capital & Portafolio; prototype parity | ECharts |
| Market widgets | TradingView free embeds | Required by brief; brand visible | Paid data APIs (out of scope) |
| 3D | Three.js via `@react-three/fiber` + `drei`, dynamic import | Prototype uses Three.js; R3F fits React; lazy chunk keeps the app fast | Raw Three.js in a client component (acceptable fallback) |
| Email | **Resend** + React Email | Simple API, domain auth (SPF/DKIM/DMARC), templates as React | Postmark (also excellent), AWS SES (cheaper, more setup) |
| Payments | **Adapter** (`PaymentProvider` interface) | Gateway not chosen yet; must work with AGORA's legal structure in Costa Rica and clients' cards | Candidates to evaluate: Tilopay, ONVO Pay (Costa Rica based), Stripe (only if AGORA has an entity in a supported country), a merchant-of-record (Paddle / Lemon Squeezy) |
| Scheduling | Cal.com link with prefill params | Alejandro already uses it | Calendly |
| AI (level b) | LLM API (Anthropic Claude recommended) + embeddings in `pgvector` | Strong instruction-following for "answer only from lessons, cite, refuse advice"; cost capped | Level (a) needs no AI at all |
| Monorepo | pnpm workspaces + Turborepo | Fast installs, task caching, clean package boundaries | Nx (heavier) |
| Testing | Vitest (unit), Playwright (e2e), pgTAP via `supabase test db` (RLS) | Covers logic, journeys and the most critical risk: cross-tenant reads | Jest, Cypress |
| CI | GitHub Actions | Lint, typecheck, unit, pgTAP, build, e2e, secret scan (gitleaks) | — |
| Errors | Sentry (PII scrubbing on) | Webhook and payment failures must be visible | Vercel logs only |

## Cost table (deliverable before development starts)

The brief requires a table per service with plan, estimated monthly cost for **50** and **500** clients, and the impact if the service goes down or raises prices. Prices are **not** filled in here because they must be verified on the vendors' current pricing pages at the time of writing. Template:

| Service | Plan | 50 clients / mo | 500 clients / mo | If it goes down | If price rises / exit plan |
| --- | --- | --- | --- | --- | --- |
| Vercel | | | | Site down; Vercel status | Next.js is portable (Netlify, self-host) |
| Supabase | | | | App down; PITR restore | Plain Postgres; `pg_dump` portable; auth export |
| Resend | | | | Emails delayed (queue + retry) | Swap provider behind `src/server/email` |
| Payment gateway | | % + fixed per tx | | Can't activate; manual activation in admin | Adapter allows switching |
| Domain + DNS | | | | | |
| Sentry | | | | Lose error visibility only | |
| LLM API (level b) | usage | cap: | cap: | Agent falls back to level (a) search | Swap model/provider behind `src/server/agent` |
| Cal.com | existing | | | Booking link fails; show WhatsApp fallback | Calendly |
| TradingView | free | 0 | 0 | Widgets blank; page still loads | Review ToS for paid product |
