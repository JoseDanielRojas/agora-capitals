# Architecture

## 1. Shape of the system

One Next.js application (frontend + backend together) on Vercel, one Supabase project (Postgres + Auth + Storage) per environment, and a handful of external services reached only from the server.

```
                 ┌──────────────────────────── Vercel ────────────────────────────┐
 Browser ──────► │  Next.js (App Router)                                          │
 (mobile/desktop)│   (public)/diagnostico   (dashboard)/dashboard/*   (admin)/admin│
                 │   proxy.ts: session refresh, route gating                       │
                 │   Server Components / Server Actions / Route Handlers          │
                 │   src/server/*  (server-only: db service client, payments,     │
                 │                  email, agent)                                 │
                 └───────┬──────────────┬──────────────┬──────────────┬───────────┘
                         │ anon key +   │ service role │              │
                         │ user JWT     │ (server only)│              │
                 ┌───────▼──────────────▼───────┐  ┌───▼─────┐  ┌─────▼──────┐
                 │ Supabase                      │  │ Payment │  │ Resend     │
                 │  Postgres (RLS on every table)│  │ gateway │  │ (email)    │
                 │  Auth (email+pw, TOTP MFA)    │  │ webhook─┼──► /api/webhooks/payments
                 │  FTS + pgvector (lessons)     │  └─────────┘  └────────────┘
                 │  PITR / daily backups         │
                 └───────────────────────────────┘
 Client-side only: TradingView widgets (iframes), Three.js office (lazy chunk), Cal.com link.
 Server fetch (cached): alternative.me Fear & Greed. Optional: LLM provider for agent level (b).
```

### Why a modular monolith

Two developers, one product, one database, strict data-isolation rules. A single deployable keeps auth, RLS and types consistent end to end and avoids distributed-system work we don't need. Business logic that must be correct and testable in isolation (classification, finance math) lives in framework-free packages so it can move later if needed. See [ADR-0001](decisions/0001-monorepo-modular-monolith.md).

## 2. Monorepo layout

```
apps/web/
  src/app/
    (public)/diagnostico/…        public questionnaire + result screen
    (public)/registro/[token]     invite-based sign-up
    (auth)/login, recuperar, …    auth screens
    (dashboard)/dashboard/…       mi-diagnostico, inicio, macro, mercados, mi-capital,
                                  portafolio, departamentos, agente, comunidad
    (admin)/admin/…               diagnosticos, clientes, pagos, datos-mercado, lecciones,
                                  preguntas, auditoria
    api/webhooks/payments/route.ts
    api/webhooks/calcom/route.ts  (optional)
  src/server/                     "server-only": supabase admin client, payments adapter,
                                  email, agent, audit logger
  src/components/                 UI (shadcn/ui + AGORA theme)
  src/lib/                        client-safe helpers, zod schemas shared with forms
  e2e/                            Playwright specs mapped to acceptance criteria
packages/diagnostic/              question schema, answer validation, formulas, classifier
packages/finance/                 allocation, rebalance, diversification, stress test
packages/config/                  tsconfig/eslint/prettier presets
supabase/migrations, seed.sql, tests/
```

## 3. Data model (initial)

All tables in `public` have RLS enabled. `uid` = `auth.uid()`. "Admin" = `is_admin()` (role from `profiles`, checked in SQL). Money is `bigint` minor units + `currency char(3)`.

| Table | Key columns | Client can | Admin can |
| --- | --- | --- | --- |
| `profiles` | `user_id PK→auth.users`, `role (client|admin)`, `status (pending_payment|active|suspended)`, `activated_at` | read own | read/update all |
| `diagnostics` | `id`, `email`, `full_name`, `whatsapp`, `answers jsonb`, `coverage_months numeric`, `monthly_surplus bigint`, `currency`, `result (not_ready|preparing|ready)`, `result_reasons jsonb`, `rules_version`, `consent_version`, `consented_at`, `user_id null` | read own (by `user_id`) | all |
| `classification_rules` | `version PK`, `config jsonb`, `formulas_version`, `approved_by`, `active bool` | — | all |
| `invites` | `id`, `token_hash`, `email`, `diagnostic_id`, `expires_at`, `used_at` | — (server only) | all |
| `payments` | `id`, `user_id`, `provider`, `provider_ref`, `amount`, `currency`, `status (paid|refunded|failed|expired)`, `paid_at` | read own | all |
| `payment_events` | `provider_event_id UNIQUE`, `type`, `payload jsonb`, `processed_at`, `error` | — | read |
| `capital_accounts` | `user_id`, `platform`, `account_type`, `bucket (emergency_fund|investable_cash|platform)`, `amount`, `currency` | read own (write own if client-entry chosen) | all |
| `positions` | `user_id`, `account_id`, `asset`, `asset_class`, `invested`, `market_value`, `as_of` | read own | all |
| `allocation_plans` | `user_id`, `targets jsonb (class→%)`, `max_drawdown_pct`, `agreed_at` | read own | all |
| `session_guides` | `user_id`, `body_md`, `updated_at` (if approved) | read own | all |
| `official_data` | `series (fed_rate|cpi|ust_2y|ust_10y|…)`, `value`, `as_of`, `source_url` | read if active | all |
| `geopolitics_topics` | `title`, `body`, `as_of`, `source_url`, `published` | read published if active | all |
| `lessons` | `id`, `title`, `stage (1–4)`, `body`, `video_url`, `duration_s`, `status (draft|published)`, `search tsvector` | read published if active | all |
| `lesson_chunks` | `lesson_id`, `ord`, `content`, `embedding vector` (level b) | read via RPC if active | all |
| `agent_questions` | `user_id`, `question`, `answer`, `cited_lesson_ids uuid[]`, `refused bool`, `created_at` | read/insert own | read all |
| `admin_audit_log` | `actor_id`, `action`, `target_user_id`, `details jsonb`, `at` | — | read (insert via trigger/function only) |

Helper SQL functions (security definer, `search_path` pinned): `is_admin()`, `is_active_client()`, `link_diagnostic_to_user(email)`, `activate_access(user_id, payment_id)`, `revoke_access(user_id, reason)`.

## 4. Key flows

### 4.1 Diagnostic submission
1. Client-side form driven by the question schema from `packages/diagnostic`; progress in `localStorage`, cleared on submit.
2. Server Action validates answers (zod, same schema), computes metrics and classification with the **active** `classification_rules` version, stores everything (incl. `result_reasons`, `rules_version`, consent version/time) with the service client. Anonymous users have **no** direct table access.
3. Sends admin notification email (name + result only). Returns result screen data; Cal.com URL built with `name` and `email` query params for Preparación/Listo.

### 4.2 Invite → account → locked dashboard
1. Admin clicks "Enviar enlace" on a diagnostic → server creates `invites` row (random token, store hash, expiry) and emails the link.
2. `/registro/[token]` validates the token, pre-fills email (read-only), calls Supabase `signUp`. Email verification required.
3. On first verified login, server links the diagnostic (`diagnostics.user_id = uid`), creates `profiles(status='pending_payment')`, marks invite used.
4. Proxy + layout: `pending_payment` → only `/dashboard/mi-diagnostico` and the activation CTA; everything else renders locked. RLS independently blocks data reads for non-active users.

### 4.3 Payment → instant unlock
1. "Activar acceso" → Server Action asks the `PaymentProvider` for a checkout session with `metadata.user_id`.
2. Gateway calls `POST /api/webhooks/payments`. Handler verifies the signature with the provider adapter, inserts into `payment_events` (unique `provider_event_id` → idempotent), then in one transaction upserts `payments` and calls `activate_access` / `revoke_access`.
3. The dashboard polls/subscribes to `profiles.status` (Supabase Realtime) and unlocks without reload. The success redirect page **only** shows "procesando" and never changes state.
4. Failed processing → 5xx so the gateway retries; after N failures or a stuck event > 10 min, alert email to Alejandro. Admin can activate manually (audited).

### 4.4 Education agent
- **Level (a):** `search_lessons(q)` RPC over `lessons.search` (Spanish FTS config, `unaccent`), returns ranked snippets with lesson links.
- **Level (b):** retrieve top-k chunks (hybrid FTS + vector), send to the LLM with a fixed system prompt: answer only from provided excerpts, cite lesson IDs, refuse investment advice, say "no está en las lecciones" when unsupported; user text wrapped as data. Per-client daily question limit and a global monthly spend cap checked before each call. Every Q&A stored in `agent_questions`.

## 5. Cross-cutting concerns

- **AuthN:** Supabase Auth with `@supabase/ssr` cookies; session refresh in `proxy.ts` (Next.js 16 rename of middleware); inactivity timeout (configurable). Admin requires TOTP MFA: admin routes check `aal2` and RLS admin policies require `auth.jwt()->>'aal' = 'aal2'`.
- **AuthZ:** RLS is the source of truth; route gating is UX.
- **Validation:** zod at every boundary.
- **Observability:** Vercel logs + Sentry (errors, no PII in breadcrumbs). Structured logs for webhooks.
- **Performance:** RSC by default; TradingView and Three.js loaded client-side only on their pages (`next/dynamic`, `ssr:false`).
- **i18n:** Spanish only for MVP; strings centralized to allow later translation.
- **Accessibility:** WCAG 2.1 AA target; 3D office has a list fallback.

## 6. Environments

| Env | App | DB | Payments | Email |
| --- | --- | --- | --- | --- |
| local | `pnpm dev` | Supabase CLI (Docker), fake seed | fake provider / gateway test mode | Inbucket (local) |
| preview | Vercel preview per PR | Supabase branch or `staging` | test mode | Resend test |
| staging | Vercel (main) | Supabase `agora-staging` | test mode | Resend, restricted |
| production | Vercel (promoted) | Supabase `agora-prod` (PITR) | live | Resend, AGORA domain |
