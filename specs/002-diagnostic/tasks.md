# 002 · Public diagnostic — Tasks

- [ ] **T-002.01** Get Alejandro's diagnostic file; transcribe into `questions.v1.ts` (questions, conditionals, validations, consent text v1) — *Done when:* Alejandro confirms the transcription checklist.
- [ ] **T-002.02** `buildAnswersSchema` with conditional handling + tests — *Done when:* hidden questions are excluded and required ones enforced.
- [ ] **T-002.03** (P) `RulesConfig` zod schema + `classify` (first-match, any/all, ops, reasons) + tests — *Done when:* 100% branch coverage on classify.
- [ ] **T-002.04** `computeMetrics` (provisional formulas, versioned) + tests — *Done when:* table-driven tests pass incl. zero-expenses case.
- [ ] **T-002.05** Personas fixtures (fake) + placeholder rules config — *Done when:* each persona yields its expected result.
- [ ] **T-002.06** Migration `diagnostic_rules` + seed placeholder config (dev only) + pgTAP — *Done when:* clients cannot select rules; admin can.
- [ ] **T-002.07** Multi-step form UI from schema, mobile-first, localStorage progress — *Done when:* AC-002.1/3/4/5 Playwright tests pass.
- [ ] **T-002.08** `submitDiagnostic` Server Action (validate, compute, classify, insert, idempotency) — *Done when:* AC-002.6/13 tests pass.
- [ ] **T-002.09** Result screen variants + Cal.com prefill (config) + signed result token — *Done when:* AC-002.10/11 pass.
- [ ] **T-002.10** Turnstile + rate limiting — *Done when:* AC-002.14 test passes.
- [ ] **T-002.11** Hook admin notification (depends on 011 interface; stub until then) — *Done when:* AC-002.12 unit test passes.
- [ ] **T-002.12** Replace placeholder with approved rules & formulas when D-01 lands — *Done when:* Alejandro signs off the 3 personas.
