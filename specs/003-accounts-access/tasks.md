# 003 · Accounts, invites and access — Tasks

- [ ] **T-003.01** Migration `accounts_invites` (invites, profile columns, `link_new_user`, `set_account_status`) + pgTAP — *Done when:* transitions tested.
- [ ] **T-003.02** Server `createInvite(diagnosticId)` + email (stub email until 011) — *Done when:* token hashed, link logged in dev.
- [ ] **T-003.03** `/registro/[token]` page + sign-up + `/auth/callback` linking — *Done when:* AC-003.2/3/5 pass.
- [ ] **T-003.04** Login, logout, password recovery pages (Spanish copy) — *Done when:* AC-003.7/8 pass.
- [ ] **T-003.05** Proxy gating + dashboard layout status check + suspension page — *Done when:* AC-003.4/6 pass.
- [ ] **T-003.06** RLS policies for status-gated tables (`is_active_client`) — *Done when:* pgTAP cross-status tests pass.
- [ ] **T-003.07** Admin MFA enroll/challenge + aal2 enforcement — *Done when:* AC-003.10 passes.
- [ ] **T-003.08** Inactivity timeout (client idle + server check) — *Done when:* AC-003.9 verified.
- [ ] **T-003.09** Rate limits on login/recovery — *Done when:* 429 after threshold.
- [ ] **T-003.10** (If D-15 = open) open sign-up path + "take the diagnostic" prompt — *Done when:* AC-003.12 passes.
