# 005 · Dashboard shell — Design

## Routes
```
app/(dashboard)/dashboard/
  layout.tsx            loads profile (status) + nav; locked vs full
  page.tsx              redirect → mi-diagnostico
  mi-diagnostico/page.tsx
  inicio/ macro/ mercados/ mi-capital/ portafolio/ departamentos/ agente/   (006–009)
```
Locked items render `<NavItem locked>`; their routes also guard server-side (redirect to mi-diagnostico) in addition to RLS.

## Mi diagnóstico
Server component: select latest `diagnostics` where `user_id = auth.uid()` (RLS). Render summary using question labels from `packages/diagnostic` schema version stored on the row (so old diagnostics render with their own labels). Money formatting with `Intl.NumberFormat('es-CR', { currency })`.

## Guía de mi sesión (flag `FEATURE_SESSION_GUIDE`)
Table `session_guides(user_id pk, body_md text, updated_at, updated_by)`; RLS owner select, admin all. Render sanitized markdown (no raw HTML).

## Comunidad
`NEXT_PUBLIC_COMMUNITY_URL`; `target="_blank" rel="noopener noreferrer"`.

## Test plan
| AC | Test |
| --- | --- |
| 005.1 | Playwright with seeded active client |
| 005.2 | Playwright with pending client; locked routes redirect |
| 005.4 | Playwright mobile + desktop screenshots (visual check) |
| 005.5 | Playwright link attrs |
| 005.6 | pgTAP session_guides RLS + Playwright with flag |
