# 004 · Payments and instant unlock — Tasks

- [ ] **T-004.01** `PaymentProvider` interface + `NormalizedPaymentEvent` types + zod — *Done when:* types compile, documented.
- [ ] **T-004.02** Migration `payments` (+ events, checkout sessions, `apply_payment_event`) + pgTAP — *Done when:* owner/admin RLS tests pass.
- [ ] **T-004.03** `FakePaymentProvider` (dev/test only, hard-disabled in production) — *Done when:* signed fake webhook flows locally.
- [ ] **T-004.04** "Activar acceso" Server Action → checkout redirect — *Done when:* AC-004.1 passes.
- [ ] **T-004.05** Webhook route: verify, idempotent store, apply, error handling — *Done when:* AC-004.2/4/5/6/8 pass.
- [ ] **T-004.06** Realtime/polling unlock + "Procesando" success page — *Done when:* AC-004.3/7 pass.
- [ ] **T-004.07** Watchdog cron + alert email — *Done when:* AC-004.9 passes.
- [ ] **T-004.08** Confirmation email hook (011) — *Done when:* AC-004.10 passes.
- [ ] **T-004.09** Real provider adapter after D-02 + test-mode e2e on staging — *Done when:* test card unlocks; refund locks.
- [ ] **T-004.10** CSP and webhook IP/allowlist notes for chosen provider — *Done when:* documented in `docs/security.md`.
