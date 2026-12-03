# Security and privacy

This MVP stores personal financial data (income, debts, savings) and a WhatsApp number. Each client sees only their own data; only the admin sees everything. These controls are mandatory from the first commit (brief §5).

## Controls

| Requirement (brief §5) | How we implement it | Verified by |
| --- | --- | --- |
| Proven auth provider | Supabase Auth; no custom password storage | Code review |
| HTTPS everywhere | Vercel TLS; HSTS header; secure, httpOnly, SameSite cookies | Header test in e2e |
| Encryption at rest | Supabase (AES-256 at rest) and Vercel; backups encrypted | Vendor docs recorded in `docs/stack.md` |
| Access rules in the DB | RLS on every table; default deny; anon role has no table grants; writes for sensitive tables only via security-definer functions or server service client | pgTAP cross-tenant tests in CI |
| Secrets in a secret manager | Vercel env vars, Supabase secrets, GitHub Actions secrets; gitleaks in CI + pre-commit | CI secret scan |
| Admin 2FA | TOTP MFA enforced; admin RLS policies require `aal2` | e2e + pgTAP |
| Automated backups + tested restore | Supabase daily backups + PITR on prod; restore drill to a scratch project before launch, documented in `docs/runbooks/restore.md` | Restore drill record |
| Fake data in development | `supabase/seed.sql` generated with fake data; no prod dumps in local/staging | Review |
| Data minimization | Only fields used by diagnostic/dashboard; no platform usernames/passwords ever | Schema review |
| Accounts owned by AGORA | Domain, Vercel team, Supabase org, Resend, GitHub org under AGORA; Alejandro owner, devs collaborators | Handover checklist |

## Additional controls we add

- **Payment integrity:** access changes only via verified webhook signatures; idempotent event storage; the success page never mutates state.
- **Admin audit log:** suspend/reactivate, edits to a client's data, manual linking, exports → `admin_audit_log` (append-only, no update/delete grants).
- **Rate limiting:** diagnostic submit, login, password reset and agent questions (Vercel/Upstash or DB-based counters).
- **Bot protection** on the public diagnostic (Cloudflare Turnstile or hCaptcha) to keep junk out of the DB.
- **Security headers:** CSP (allow-list TradingView, Cal.com, payment gateway), `X-Frame-Options`/`frame-ancestors`, `Referrer-Policy`.
- **Prompt-injection hygiene** for the agent: system rules fixed server-side; user text and lesson excerpts passed as delimited data; output checked for refusal categories.
- **No PII in logs** or error trackers; admin notification email carries name + result only.
- **Session expiry** on inactivity; admin sessions shorter.
- **Dependency hygiene:** Dependabot/Renovate, `pnpm audit` in CI.

## Privacy and law (Costa Rica, Ley 8968)

Before launch a lawyer must review (tracked in `docs/open-decisions.md`):
- privacy notice and consent text (we store `consent_version` + `consented_at` with each diagnostic);
- whether the database must be registered with PRODHAB;
- retention for non-buyers (we implement a configurable retention job that deletes or anonymizes after N days);
- how a client requests access to or deletion of their data (admin "export my data" and "delete" actions, audited).
