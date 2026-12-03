# Product brief (summary)

Source: [AGORA Capitals · MVP: diagnóstico + dashboard](source/mvp-brief-2026-11-25.pdf), Alejandro Gomez, 2026-11-25, status *draft*. The PDF is authoritative for product intent; this page is an English summary for developers. Where they differ, ask Alejandro and update both.

## One app, two halves

- **`/diagnostico`** (public): a questionnaire that classifies a prospect as **No listo**, **Preparación** or **Listo**.
- **`/dashboard`** (private, paid): what the client sees after paying, starting with their own diagnostic.
- **`/admin`** (Alejandro only): diagnostics, payments, access, client data, official market data, lessons.

Both halves share one database, so diagnostic answers appear in the dashboard once the person pays.

## Users

| Who | Does |
| --- | --- |
| Prospect | Answers the diagnostic; if Preparación/Listo, books a call |
| Client | Creates an account from Alejandro's invite link, pays inside the dashboard, uses it |
| Alejandro (admin) | Reviews diagnostics and payments, manages access, loads data and lessons |

## Funnel

1. Prospect answers the diagnostic (progress saved in the browser; mobile-first).
2. Answers are stored in the app DB, linked to their email. Result computed by configurable rules, with the reason stored.
3. **No listo** → closing message, end. **Preparación / Listo** → "Agendar llamada" (Cal.com, name and email prefilled).
4. Alejandro gets an email (name + result, **no financial data**).
5. After the call, Alejandro sends an **invite link** (email prefilled). The person creates a password, verifies email.
6. They land on a **locked dashboard** showing their diagnostic result and "Activar acceso".
7. They pay inside the dashboard. The **signed gateway webhook** unlocks access instantly. Refund / non-renewal locks it again.

## Scope

**In:** diagnostic with automatic result; booking button; accounts (create password, login, recover, logout); dashboard: Mi diagnóstico, Inicio, Macro, Mercados (free TradingView widgets + official data), Mi capital, Portafolio, Departamentos (3D office, education agent live, others "Próximamente"), Comunidad (link to Bell & Desk), Agente educativo with lesson library; admin panel; transactional emails (verification, payment confirmation, recovery, admin alert).

**Out:** prototype trading tools (calculator, pre-trade review, journal); AI agents other than education; paid market data; bank/broker/exchange connections (Mi capital is manual); native mobile app (web must be responsive); Alejandro's private agents; multiple plans (one product).

## Reference material

- **HTML dashboard prototype**: main reference for client screens, copy and calculations. Not production code.
- **Finished diagnostic** (file delivered by Alejandro): questions, conditionals, validations, consent text. Reused as-is.
- **AGORA identity manual**: colors and typography (dark theme).

## Acceptance (MVP is done when…)

Alejandro runs the full journey with 3 test personas and every item in §7 of the PDF passes. Each item is mapped to a spec in [`specs/README.md`](../specs/README.md#acceptance-criteria-traceability).
