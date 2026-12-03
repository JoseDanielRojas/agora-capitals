# 011 · Transactional emails — Design

- `apps/web/src/server/email/` — `sendEmail(template, to, props)` wrapper over Resend SDK; templates in React Email (`emails/*.tsx`) sharing AGORA styles.
- Outbox table `email_outbox(id, template, to_email, props jsonb, status, attempts, last_error, created_at, sent_at)` with RLS admin-select only; app inserts then attempts send; Vercel Cron retries pending every 5 min (max 5 attempts, exponential backoff). Props for admin notifications are restricted by a zod schema that has no financial fields (enforced in types and tests).
- Supabase Auth: custom SMTP = Resend; templates for confirm signup / reset password uploaded via config (Spanish).
- Local: Supabase CLI Inbucket; app emails routed to the same SMTP in dev via `EMAIL_TRANSPORT=smtp-local`.

## Test plan
| AC | Test |
| --- | --- |
| 011.2 | Unit: admin template props schema rejects extra fields; snapshot |
| 011.4 | Unit: outbox retry logic |
| 011.1, 011.5 | Playwright reads Inbucket in e2e |
| 011.3 | Manual: mail-tester score ≥ 9 on staging domain |
