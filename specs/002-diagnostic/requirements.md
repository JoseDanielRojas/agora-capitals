# 002 · Public diagnostic — Requirements

- Status: Draft
- Owner: A
- Brief reference: §2, §4.1
- Related decisions: D-01 (rules & formulas, blocking for final values), D-04 (Cal.com link), D-10 (consent text)

## Context
The diagnostic qualifies prospects into **No listo**, **Preparación** or **Listo**. Questions, conditional logic, validations and consent come from the finished diagnostic Alejandro delivers and are reused as-is. Results are stored in our DB (not only Google Sheets), linked to the email for later account linking.

## User stories
- As a prospect, I want to answer the diagnostic comfortably on my phone and not lose progress if I leave, so that I can finish it.
- As a prospect who is Preparación or Listo, I want to book a call with Alejandro in one tap with my details prefilled.
- As a No listo prospect, I want a clear, respectful closing message.
- As Alejandro, I want each result to record which rule produced it, so that I can explain and audit it.
- As AGORA, I want to change thresholds without reprogramming.

## Acceptance criteria
- **AC-002.1** The diagnostic at `/diagnostico` shall be usable on a 360 px-wide screen with touch input and pass axe accessibility checks.
- **AC-002.2** The form shall render questions, conditional questions, validations and consent text from a versioned question schema matching Alejandro's file.
- **AC-002.3** WHILE the prospect is answering, the system shall save progress in `localStorage`; WHEN they return on the same device, the system shall restore it.
- **AC-002.4** WHEN the diagnostic is submitted successfully, the system shall clear saved progress.
- **AC-002.5** IF consent is not given, THEN the system shall not allow submission.
- **AC-002.6** WHEN submitted, the server shall re-validate all answers with the same schema and store: name, email (normalized lowercase), WhatsApp, answers, computed metrics, result, result reasons, rules version, question-schema version, consent version and timestamp.
- **AC-002.7** The system shall compute **coverage months** = savings ÷ mandatory expenses and **monthly surplus** using the active formulas version (provisional until D-01).
- **AC-002.8** The classifier shall produce exactly one result from the active rules config and store the matched rule ID(s) and evaluated values as `result_reasons`. Given the three approved test personas, it shall produce their expected results.
- **AC-002.9** Rule thresholds shall be changeable by activating a new `classification_rules` version without code changes.
- **AC-002.10** WHEN the result is No listo, the result screen shall show the closing message and no booking button or dashboard link.
- **AC-002.11** WHEN the result is Preparación or Listo, the result screen shall show "Agendar llamada" linking to the configured Cal.com URL with name and email prefilled.
- **AC-002.12** WHEN a diagnostic is stored, the system shall trigger the admin notification (spec 011) with name and result only.
- **AC-002.13** IF the same email submits again, THEN the system shall store a new diagnostic row (history kept) and the latest one is considered current.
- **AC-002.14** The endpoint shall be protected by bot challenge and rate limiting (per IP and per email).

## Non-functional requirements
- LCP < 2.5 s on 4G. No heavy libraries on this route.
- Anonymous users have no direct DB access; all writes via Server Action using the server-only client.
- Never log answers or financial figures.

## Out of scope
Google Sheets sync (DB is source of truth; CSV export from admin replaces it — see 010). Editing a submitted diagnostic.

## Open questions
- D-01 rules and official formulas. Placeholder config for dev must be labelled `version: "dev-placeholder"` and never activated in production.
- Currency of amounts entered (CRC, USD, both?) — affects metric computation.
