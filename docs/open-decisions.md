# Open decisions

Owned by Alejandro / AGORA unless noted. Specs reference these by ID. When one is decided, record the answer and date here and update the affected spec.

| ID | Decision | Blocks | Status | Notes / interim approach |
| --- | --- | --- | --- | --- |
| D-01 | Classification rules (No listo / Preparación / Listo) and official coverage & surplus formulas | 002 (final rules) | **Blocking** | Build the engine with config; use a clearly labelled placeholder rule set for dev/test only |
| D-02 | Payment gateway, price, currency, one-time vs subscription | 004 (live provider) | Open | Build `PaymentProvider` + fake provider; subscription and one-time both modelled |
| D-03 | Invoicing for online charges (with accountant) | 004 (receipts) | Open | — |
| D-04 | Cal.com: confirm tool and final link | 002 (result screen) | Open | Link is config (`NEXT_PUBLIC_CALCOM_URL`) |
| D-05 | Domain and sender address | 011, deploy | Open | Use staging domain until decided |
| D-06 | Education agent: level (a) or (b) at launch; monthly cap | 009 (level b) | Open | Build (a) first; (b) behind a feature flag |
| D-07 | Transcription tool and first lessons | 009 content | Open | Seed with fake lessons |
| D-08 | "Guía de mi sesión" in dashboard: yes/no | 005, 010 | Open | Spec'd as optional, behind a flag |
| D-09 | Retention period for non-buyers' data | 012 | Open | Retention job reads days from config |
| D-10 | Legal texts reviewed by a lawyer (privacy, terms, refunds, consent) | Launch | Open | Placeholder texts with version numbers |
| D-11 | Bell & Desk integration beyond a link | 005 (later) | Open | MVP: external link |
| D-12 | Mi capital & Portafolio: who enters data (client forms vs admin), update frequency | 007 | **Blocking for 007 screens** | Build calculations + admin entry first (admin path is needed either way) |
| D-13 | Market climate: real source or remove | 006 | Open | Hide behind a flag; never show sample values as real |
| D-14 | Inactive agents: "Próximamente" vs link to their page | 008 | Open | Brief lists both; make it per-agent config |
| D-15 | Open registration vs invite-only | 003 | Proposed: invite-only | If open, users without a diagnostic see a prompt to take it |
| D-16 | VIX symbol that loads in free widget (CAPITALCOM:VIX, CBOE:VIX, PEPPERSTONE:VIX) | 006 | Dev task | Test with prototype test page; config value |
| D-17 | TradingView ToS for a paid product | 006, launch | Dev to verify | — |
