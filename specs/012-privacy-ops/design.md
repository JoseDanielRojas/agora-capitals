# 012 · Privacy & ops — Design

- **Cross-tenant suite:** pgTAP helper `tests.authenticate_as(user_id, aal)` sets `request.jwt.claims`; for each table, assert client A sees 0 rows of client B and cannot insert/update for B. Playwright API tests call Route Handlers/Server Actions with A's cookies and B's IDs → 403/404.
- **Audit:** `admin_audit_log` insert only via security-definer functions/triggers; `revoke update, delete` from everyone; nightly check that count never decreases.
- **Backups:** Supabase Pro (or higher) with PITR on production; restore drill runbook.
- **Retention:** Vercel Cron daily → SQL function `apply_retention(days int)`: for `diagnostics` where `user_id is null and created_at < now() - days` → anonymize (null name/email/whatsapp, keep aggregates) or delete per D-09.
- **Data subject requests:** admin actions `export_person(email)` → JSON; `erase_person(email)` → anonymize diagnostics, delete auth user, keep payments as required by accounting (D-03), audited.
- **Runbooks:** `docs/runbooks/{deploy,restore,incident,secret-rotation}.md`.
- **Legal pages:** `/legal/privacidad`, `/legal/terminos`, `/legal/reembolsos`, with version constants referenced by consent.
