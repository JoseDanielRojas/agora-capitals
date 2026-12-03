# 011 · Transactional emails — Requirements

- Status: Draft
- Owner: A
- Brief reference: §3, §4.1 (7), §6
- Related decisions: D-05 (domain and sender)

## Acceptance criteria
- **AC-011.1** The system shall send, in Spanish, branded emails for: email verification, invite to register, password recovery, payment confirmation, admin notification of a new diagnostic, admin alerts (payment webhook failures).
- **AC-011.2** The admin new-diagnostic email shall contain only name, result, date and a link to the admin detail — **no financial data, answers or WhatsApp**.
- **AC-011.3** Emails shall be sent from the AGORA domain with SPF, DKIM and DMARC configured.
- **AC-011.4** IF sending fails, THEN the system shall retry with backoff and log the failure without PII; a failure shall never break the user's action (e.g. diagnostic submission).
- **AC-011.5** Supabase Auth emails (verification, recovery) shall use the same SMTP/domain and branded templates.
- **AC-011.6** In local development, emails shall go to the local inbox (Inbucket/Mailpit), never to real addresses.
