# 004 · Payments and instant unlock — Requirements

- Status: Draft
- Owner: B
- Brief reference: §4.2, §6, §7, §8 (risks)
- Related decisions: D-02 (gateway, price, currency, one-time vs subscription), D-03 (invoicing)

## Context
The client pays inside the locked dashboard; the dashboard unlocks instantly when the gateway's **signed webhook** confirms the charge. Nobody intervenes. The "thank you" page must never grant access.

## User stories
- As a pending client, I want to pay inside my dashboard and get access immediately.
- As AGORA, I want access granted only for real, confirmed payments and revoked on refund or non-renewal.
- As Alejandro, I want to be alerted if a payment notification fails, and to activate manually if needed.

## Acceptance criteria
- **AC-004.1** WHEN a pending client clicks "Activar acceso", the system shall create a checkout with the configured provider including the user's ID as metadata and redirect to it.
- **AC-004.2** WHEN the provider sends a webhook with a valid signature for a successful payment, the system shall record the payment and set the account to `active` within the same request.
- **AC-004.3** WHILE the client is on the dashboard after paying, the UI shall unlock without manual refresh within 5 s of activation.
- **AC-004.4** IF a webhook signature is invalid, THEN the system shall respond 400 and change nothing.
- **AC-004.5** IF a payment is declined/failed, THEN the account shall remain `pending_payment`.
- **AC-004.6** WHEN a refund (or subscription expiry, if subscription) event is received, the system shall set the account back to `pending_payment` (locked) and record the payment status.
- **AC-004.7** Opening the success/"gracias" URL without a confirmed payment shall not change any state; it shows "Procesando tu pago…" and waits for status.
- **AC-004.8** Duplicate webhook deliveries shall be processed at most once (idempotent by provider event ID).
- **AC-004.9** IF processing fails, THEN the handler shall return 5xx so the provider retries; IF an event remains unprocessed for > 10 minutes or a paid checkout has no activation after 10 minutes, THEN the system shall email Alejandro an alert.
- **AC-004.10** WHEN a payment is confirmed, the system shall send the client a payment confirmation email (011).
- **AC-004.11** The application shall never receive or store card data.

## Out of scope
Multiple plans/prices. Coupons. In-app invoices (pending D-03).
