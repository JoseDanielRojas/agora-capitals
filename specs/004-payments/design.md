# 004 · Payments and instant unlock — Design

See [ADR-0004](../../docs/decisions/0004-payment-adapter.md) for the `PaymentProvider` interface.

## Data (migration `payments`)
- `payments(id uuid pk, user_id uuid references auth.users, provider text, provider_ref text, kind text check (kind in ('one_time','subscription')), amount_minor bigint, currency char(3), status text check (status in ('pending','paid','failed','refunded','expired')), paid_at, updated_at, unique(provider, provider_ref))`. RLS: owner select; admin select.
- `payment_events(id bigserial, provider text, provider_event_id text, type text, payload jsonb, received_at, processed_at, error text, unique(provider, provider_event_id))`. RLS: admin select only.
- `checkout_sessions(id, user_id, provider, provider_session_id, created_at, completed_at)` — used to detect "paid but not activated".
- Functions: `apply_payment_event(...)` (security definer, single transaction: upsert payment, call status transition from 003).

## Webhook `POST /api/webhooks/payments/[provider]`
1. Read raw body; `provider.verifyAndParseWebhook(req)` → `NormalizedPaymentEvent` or 400.
2. Insert into `payment_events` (on conflict do nothing → if exists and processed, return 200).
3. `apply_payment_event` via server-only client. Mark processed. Return 200.
4. On error: store `error`, return 500.

## Unlock UX
Locked dashboard subscribes to Supabase Realtime on own `profiles` row (RLS allows owner) and falls back to polling every 3 s for 60 s on the success page. On `active`, router refresh.

## Monitoring
Vercel Cron every 5 min → `/api/cron/payments-watchdog` (secret-protected): finds stale unprocessed events and completed checkouts without activation > 10 min → email alert (dedup per event).

## Providers
- `FakePaymentProvider`: checkout page inside the app (dev/test only, disabled in production) that posts a signed fake webhook — enables e2e tests.
- Real provider adapter implemented after D-02. Candidates: Tilopay, ONVO Pay, Stripe (entity permitting), MoR.

## Config
`PAYMENT_PROVIDER`, `PAYMENT_PRICE_ID`/amount, `PAYMENT_WEBHOOK_SECRET` (secret store), `PAYMENT_KIND`.

## Test plan
| AC | Test |
| --- | --- |
| 004.1–004.3 | Playwright with fake provider: pay → unlock without reload |
| 004.4 | Integration: tampered signature → 400, no rows |
| 004.5–004.6 | Integration: failed and refund events → status |
| 004.7 | Playwright: open success URL directly → still locked |
| 004.8 | Integration: same event twice → one payment row, one transition |
| 004.9 | Unit: watchdog query + alert dedup |
