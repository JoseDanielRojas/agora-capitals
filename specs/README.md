# Specs

Spec-driven development: every feature is specified, designed and broken into tasks **before** code. Rules: [`constitution.md`](constitution.md). Workflow: [`../CONTRIBUTING.md`](../CONTRIBUTING.md).

## Folder structure

```
specs/
  constitution.md
  000-template/            copy this to start a new feature
  NNN-slug/
    requirements.md        WHAT and WHY: user stories, acceptance criteria (EARS), out of scope, open questions
    design.md              HOW: data model, RLS, APIs, UI, edge cases, test plan
    tasks.md               ordered, small tasks with IDs (T-NNN.XX) and "done when"
```

**Acceptance criteria format (EARS):**
- *Ubiquitous:* The system shall …
- *Event:* WHEN <trigger>, the system shall …
- *State:* WHILE <state>, the system shall …
- *Unwanted:* IF <condition>, THEN the system shall …

Each criterion has an ID (`AC-NNN.X`) so tests can reference it (`test('AC-004.3 …')`).

## Feature index

Status: `Draft` → `Ready` (spec merged, reviewed) → `In progress` → `Done`.

| Spec | Feature | Owner | Depends on | Blocked by decision | Status |
| --- | --- | --- | --- | --- | --- |
| [001](001-foundation/) | Foundation: monorepo, CI, Supabase, auth wiring, base schema, theme | A + B | — | — | In progress |
| [002](002-diagnostic/) | Public diagnostic `/diagnostico` | A | 001 | D-01 (final rules), D-04 | Draft |
| [003](003-accounts-access/) | Accounts, invites, access states, admin 2FA | B | 001, 002 (diagnostics table) | D-15 | Draft |
| [004](004-payments/) | Payments and instant unlock | B | 003 | D-02, D-03 | Draft |
| [005](005-dashboard-shell/) | Dashboard shell, Mi diagnóstico, Comunidad, locked state | B | 003 | D-08, D-11 | Draft |
| [006](006-market-data/) | Inicio, Macro, Mercados | B | 005, 010 (official data) | D-13, D-16, D-17 | Draft |
| [007](007-capital-portfolio/) | Mi capital and Portafolio | A | 005 | **D-12** | Draft |
| [008](008-departments-3d/) | Departamentos (3D office) | B | 005 | D-14 | Draft |
| [009](009-education-agent/) | Agente educativo + lesson library | A | 005, 010 (lessons admin) | D-06, D-07 | Draft |
| [010](010-admin-panel/) | Admin panel `/admin` | A | 001, 003 | — | Draft |
| [011](011-notifications-email/) | Transactional emails | A | 001 | D-05 | Draft |
| [012](012-privacy-ops/) | Privacy, audit, backups, retention, launch hardening | B | all | D-09, D-10 | Draft |

Suggested order: **001 → (002 ∥ 003) → (004 ∥ 010 ∥ 011) → 005 → (006 ∥ 009 ∥ 007) → 008 → 012**.

## Acceptance criteria traceability

Brief §7 → specs:

| Brief §7 criterion | Spec AC |
| --- | --- |
| Prospect finishes diagnostic on phone; answers in DB | AC-002.1, AC-002.6 |
| 3 test cases produce expected results; admin sees why | AC-002.8, AC-010.2 |
| No listo has no booking; others see Cal.com prefilled | AC-002.10, AC-002.11 |
| Admin email without financial data | AC-011.2 |
| Invite → locked dashboard → test payment → instant unlock; declined no access; refund revokes; thank-you page does nothing | AC-003.2–3.4, AC-004.1–4.6 |
| Client sees own diagnostic, community, agent | AC-005.1, AC-005.5, AC-009.1 |
| Unactivated/suspended can't open /dashboard | AC-003.6, AC-005.2 |
| Client can't see others' data via URL or API | AC-001.6, AC-012.1 |
| Password recovery works; link expires | AC-003.8 |
| Admin publishes lesson; appears in its stage | AC-010.7, AC-009.2 |
| Agent cites lesson; refuses "what stock do I buy"; says when not in lessons | AC-009.4–9.6 |
| Admin logs in with 2FA | AC-003.10 |
| No keys in repo | AC-001.5 |
| Backup restored successfully | AC-012.4 |
| Repo under AGORA, install/deploy doc, services & cost table | AC-012.6 |
| Mi capital & Portafolio show real data; calculations match prototype | AC-007.1–7.5 |
| TradingView widgets load with brand; no sample data shown as real | AC-006.1–6.4 |
| 3D office loads desktop & mobile; list fallback; agents don't error | AC-008.1–8.4 |
