# 012 · Privacy, audit, backups and launch hardening — Requirements

- Status: Draft
- Owner: B
- Brief reference: §5, §7, §8
- Related decisions: D-09 (retention), D-10 (legal texts)

## Acceptance criteria
- **AC-012.1** An automated cross-tenant test suite (pgTAP + API-level Playwright) shall prove that a client cannot read or modify another client's data through any table, RPC or route, including by changing IDs in URLs or calling the API directly.
- **AC-012.2** Every admin action that changes a client's access or data, and every export, shall create an immutable audit log entry (actor, action, target, details, time).
- **AC-012.3** Production shall have automated daily backups and point-in-time recovery enabled.
- **AC-012.4** Before launch, a backup shall be restored into a scratch project and verified (row counts, sample login), documented in `docs/runbooks/restore.md` with date and result.
- **AC-012.5** A retention job shall delete or anonymize diagnostics of people who never created an account after the configured period (D-09), and log counts (no PII).
- **AC-012.6** The handover shall include: repository under AGORA's GitHub org, `docs/runbooks/deploy.md` (install & deploy), and the completed services & cost table in `docs/stack.md`.
- **AC-012.7** The admin shall be able to export all data for one person (JSON) and delete/anonymize a person on request, audited.
- **AC-012.8** Privacy notice, terms, refund policy and consent text shall be published with versions; the consent version shall be stored with each diagnostic.
- **AC-012.9** Error tracking shall be configured with PII scrubbing; logs shall contain no financial data.
- **AC-012.10** A pre-launch security checklist (headers, RLS, secrets rotation, MFA, rate limits, dependency audit) shall be completed and signed off.

## Out of scope
Formal penetration test (recommended post-MVP).
