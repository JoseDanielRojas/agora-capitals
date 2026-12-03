## Spec

- Spec: `specs/NNN-slug/`
- Tasks: T-NNN.XX, T-NNN.YY
- Spec changed in this PR? ☐ No ☐ Yes — explain:

## What and why

<!-- One or two paragraphs. -->

## How to verify

<!-- Steps on the preview deployment, or tests that cover it. -->

## Checklist

- [ ] Tasks ticked in `tasks.md`
- [ ] New/changed tables have RLS enabled and a pgTAP cross-tenant test
- [ ] Inputs validated with zod at the boundary
- [ ] No secrets, no real personal data (fixtures use fake data)
- [ ] UI copy in Spanish; works on mobile; keyboard accessible
- [ ] Migration rebased on latest `main` and `pnpm db:reset` passes; types regenerated
- [ ] Admin actions on client data write to `admin_audit_log`
