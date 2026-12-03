# 010 · Admin panel — Design

## Routes
```
app/(admin)/admin/
  layout.tsx                 requires is_admin (aal2) — server check + RLS
  page.tsx                   overview: counts by result this week, pending payments, alerts
  diagnosticos/              list + [id] detail (reasons view, invite action)
  clientes/                  list + [userId] (status, payments, capital editor, plan, session guide)
  pagos/                     list
  datos-mercado/             official data, geopolitics, notes
  lecciones/                 list + editor (markdown with preview) + publish
  preguntas/                 agent questions
  auditoria/                 audit log
```

## Implementation notes
- Data via user-session Supabase client; admin RLS policies (aal2) grant access — **no service role** for admin reads, so RLS remains the guard.
- Mutations as Server Actions with zod; sensitive ones call security-definer SQL functions that write `admin_audit_log` atomically (`set_account_status`, `admin_link_diagnostic`, `admin_upsert_capital`…).
- CSV export: Route Handler streams CSV (formula-injection safe: prefix `=+-@` cells with `'`), logs export with filter params.
- Tables: TanStack Table + server pagination.
- Reasons view renders `result_reasons` as a readable checklist ("Meses de cobertura 2.1 < 3 ✔").

## Test plan
| AC | Test |
| --- | --- |
| 010.1–010.4 | Playwright with seeded data |
| 010.5, 010.6, 010.10 | Playwright + DB assert audit rows |
| 010.7 | Playwright: publish → appears in client library (with 009) |
| 010.13 | pgTAP: aal1 admin and clients get nothing |
