# 002 · Public diagnostic — Design

## Overview
`packages/diagnostic` holds the question schema, answer validation, formulas and classifier (pure TS). `apps/web/(public)/diagnostico` renders a multi-step form from the schema and submits via a Server Action.

## `packages/diagnostic`
```
src/schema/questions.v1.ts     transcription of Alejandro's file: steps, questions, conditions, validations
src/schema/types.ts            Question, Condition, Answers types
src/validate.ts                buildAnswersSchema(questions) -> zod schema (respects conditionals)
src/formulas.ts                computeMetrics(answers, formulasVersion) -> { coverageMonths, monthlySurplusMinor, currency }
src/rules/schema.ts            zod schema for RulesConfig
src/rules/classify.ts          classify(metrics, answers, config) -> { result, reasons }
src/fixtures/personas.ts       3 test personas (fake) with expected results
```

### Rules config shape
```json
{
  "version": "2026-12-dev-placeholder",
  "formulasVersion": "provisional-1",
  "strategy": "first-match",
  "rules": [
    { "id": "R1-no-coverage", "result": "not_ready",
      "when": { "any": [ { "metric": "coverageMonths", "op": "<", "value": 3 },
                         { "answer": "has_high_interest_debt", "op": "==", "value": true } ] } },
    { "id": "R2-ready", "result": "ready",
      "when": { "all": [ { "metric": "coverageMonths", "op": ">=", "value": 6 },
                         { "metric": "monthlySurplusMinor", "op": ">", "value": 0 } ] } }
  ],
  "default": { "id": "R0-default", "result": "preparing" }
}
```
Values above are **placeholders**, not business rules. `reasons` = `[{ ruleId, conditions: [{ field, op, expected, actual, passed }] }]`.

## Data
Uses `diagnostics` from 001 plus migration `diagnostic_rules`:
- `classification_rules(version text pk, config jsonb not null, formulas_version text, active boolean, approved_by text, created_at)`; partial unique index on `active where active`.
- Add to `diagnostics`: `questions_version text`, `rules_version text references classification_rules`, `result_reasons jsonb`.
- RLS: `classification_rules` select admin only; no client access.

## Server Action `submitDiagnostic(formData)`
1. Verify bot token (Turnstile) and rate limit.
2. Parse with `buildAnswersSchema(questions.v1)`; reject on failure with field errors.
3. Load active rules (cached per request); `computeMetrics`; `classify`.
4. Insert into `diagnostics` with server-only client.
5. Enqueue admin email (011) — failure must not fail the submission (log + retry).
6. Return `{ result, firstName, calcomUrl? }`. Store only a signed, short-lived result token in the URL (`/diagnostico/resultado?t=…`) — never IDs or figures in query params.

## UI
- `/diagnostico`: intro + consent → steps with progress bar → review → submit. One question group per screen on mobile. Large tap targets. `localStorage` key `agora.diagnostico.v1` (schema version in key so a new schema discards old progress).
- `/diagnostico/resultado`: three variants. Cal.com URL: `${CALCOM_URL}?name=${encodeURIComponent(name)}&email=${encodeURIComponent(email)}`.
- States: offline/submit error with retry; validation inline.

## Edge cases
- Expenses = 0 → coverage undefined: formula returns `null`, rule config must handle (`op: "is_null"`). Clarify with D-01.
- Conditional question hidden after being answered → value dropped before submit.
- Duplicate double-tap submit → idempotency key generated client-side per attempt.

## Test plan
| AC | Test |
| --- | --- |
| 002.1, 002.3–002.5 | Playwright mobile viewport (Pixel 5 profile) + axe |
| 002.2 | Unit: schema snapshot vs. source file checklist |
| 002.6 | Playwright submit → DB row assertions (service client in test) |
| 002.7 | Unit: formulas table-driven tests |
| 002.8–002.9 | Unit: personas fixtures; activating a new config changes outcome |
| 002.10–002.11 | Playwright per persona |
| 002.12 | Unit: email payload contains no financial fields |
| 002.14 | Integration: rate limit returns 429 |
