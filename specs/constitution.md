# Constitution

The principles every spec, design and line of code in this repository must respect. Changing this file requires a PR approved by both developers (and Alejandro for product principles).

Version 1.0 · 2026-12-03

## I. Product principles

1. **The client's data is theirs.** A client sees only their own data; only the admin sees everything. No exceptions for convenience.
2. **Nothing fake is shown as real.** Sample or unsourced data is labelled or removed. Every official datum has a date and a source.
3. **We educate; we don't advise.** No feature (including the agent) tells a client what to buy, sell, how much or when, or opines on their portfolio. Rebalancing shows drift and amounts to restore the plan, never specific trades.
4. **The business owns the business rules.** Classification thresholds, formulas, prices and texts come from AGORA and are configuration, not code guesses.
5. **Mobile first.** Every client-facing screen works on a phone. The diagnostic is designed for phones.
6. **Spanish for users, English for builders.** UI copy is Spanish (es-CR); code, docs and specs are English.

## II. Security principles (non-negotiable, from brief §5)

7. Authentication via a proven provider (Supabase Auth). No hand-rolled password or crypto code.
8. HTTPS everywhere; data encrypted at rest.
9. **Authorization in the database.** RLS on every table, default deny, with automated cross-tenant tests. UI gating is never the only control.
10. Secrets live only in platform secret managers. Never in code, the repo, docs, issues or chats.
11. Admin access requires 2FA.
12. Automated backups, with a restore tested before launch.
13. Development and test use invented data only.
14. Collect only data the diagnostic and dashboard use.
15. Access is granted only by a server-verified payment event, never by client-side signals.
16. Every admin action affecting a client's data or access is audit-logged.

## III. Engineering principles

17. **Spec before code.** No feature code without merged requirements, design and tasks.
18. **Specs are the source of truth.** Divergence is fixed in the spec first or in the same PR.
19. **Pure core, thin edges.** Business logic in framework-free packages with unit tests; I/O at the edges.
20. **Validate at every boundary** (zod) and fail closed.
21. **Every acceptance criterion has a test** (unit, pgTAP or Playwright) or a documented manual check.
22. **Small PRs, trunk-based, always deployable `main`.**
23. **Money as integers** (minor units + currency). Time as UTC `timestamptz`.
24. **Accessible by default** (WCAG 2.1 AA target), with fallbacks for heavy features (3D → list).
25. **Performance budget:** heavy client libraries (Three.js, TradingView) load only on the pages that use them. Target LCP < 2.5 s on 4G for `/diagnostico`.
26. **Prefer boring, documented tools** already in `docs/stack.md`; new dependencies are justified in the PR.
