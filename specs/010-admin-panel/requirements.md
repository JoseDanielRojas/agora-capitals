# 010 · Admin panel — Requirements

- Status: Draft
- Owner: A
- Brief reference: §4.4, §5

## Context
`/admin`, Alejandro only (2FA). Manage diagnostics, invites, payments and access, client data, official market data, lessons, and see agent questions.

## Acceptance criteria
- **AC-010.1** The admin shall see a list of diagnostics filterable by result and date range, with search by name/email, paginated.
- **AC-010.2** The diagnostic detail shall show answers, metrics, result and **why** (rules version + matched rule conditions with actual values).
- **AC-010.3** From a diagnostic, the admin shall send the registration invite (003) and see invite status (sent/used/expired).
- **AC-010.4** The admin shall see clients with account status, activation date and payments; filter "cuenta creada sin pago" for follow-up.
- **AC-010.5** The admin shall suspend/reactivate a client and manually link an account to a diagnostic, with a required reason; each action is written to the audit log.
- **AC-010.6** The admin shall create/edit capital accounts, positions and allocation plan for a client (007), audited.
- **AC-010.7** The admin shall create, edit, preview and publish/unpublish lessons (title, stage, text, video link, duration).
- **AC-010.8** The admin shall add official data values (series, value, date, source) and geopolitics topics / "Lo que miro yo" notes.
- **AC-010.9** The admin shall browse agent questions (filter by refused / no-answer) to improve lessons.
- **AC-010.10** The admin shall export diagnostics to CSV (filtered set), and the export shall be audit-logged.
- **AC-010.11** The admin shall view the audit log.
- **AC-010.12** (If D-08) The admin shall write the "Guía de mi sesión" per client.
- **AC-010.13** All admin routes and data shall require role admin + aal2 (enforced by RLS).

## Non-functional
Desktop-first but usable on tablet. Tables with server-side pagination.
