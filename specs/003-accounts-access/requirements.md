# 003 · Accounts, invites and access — Requirements

- Status: Draft
- Owner: B
- Brief reference: §4.2, §5
- Related decisions: D-15 (invite-only vs open registration)

## Context
Account first, payment after (Alejandro, 2026-11-25). After the call, Alejandro sends an invite link with the diagnostic email prefilled; the account is linked to the diagnostic from the start. The account then lands on a locked dashboard until payment (spec 004).

## User stories
- As Alejandro, I want to send an invite link from the admin panel to a diagnosed prospect, so that only people who went through the diagnostic create accounts.
- As an invited prospect, I want to create a password and verify my email, so that I can see my locked dashboard and pay.
- As a client, I want to log in, recover my password and log out.
- As Alejandro, I want my admin account protected with 2FA.

## Acceptance criteria
- **AC-003.1** WHEN the admin clicks "Enviar enlace de registro" on a diagnostic, the system shall create a single-use invite token (stored hashed) valid for a configurable period (default 7 days) and email the link.
- **AC-003.2** WHEN a person opens a valid invite link, the system shall show the sign-up form with the diagnostic email prefilled and read-only.
- **AC-003.3** WHEN sign-up completes and the email is verified, the system shall link the latest diagnostic for that email to the new user, create a `profiles` row with `status = pending_payment`, `role = client`, and mark the invite used.
- **AC-003.4** WHILE status is `pending_payment`, the user shall see only their diagnostic result and the "Activar acceso" call to action; other dashboard sections render locked.
- **AC-003.5** IF an invite token is invalid, expired or used, THEN the system shall show an error and offer to contact AGORA, without revealing whether the email exists.
- **AC-003.6** IF status is `pending_payment` or `suspended`, THEN requests to any `/dashboard/*` content route other than the diagnostic/activation view shall be denied (redirect) and RLS shall return no client-scoped data beyond their diagnostic, profile and payments.
- **AC-003.7** Users shall log in with email + password and log out from any page.
- **AC-003.8** WHEN a user requests password recovery, the system shall email a reset link that expires (≤ 1 hour) and is single-use; the response shall be identical whether or not the email exists.
- **AC-003.9** Sessions shall expire after a configurable inactivity period (default 30 min client, 15 min admin).
- **AC-003.10** Admin users shall enroll TOTP 2FA on first login and shall be required to pass it (aal2) to access `/admin` and admin RLS policies.
- **AC-003.11** Status transitions shall be: `pending_payment → active` (payment webhook), `active → pending_payment` (refund / expiry), `any → suspended` and `suspended → previous` (admin, audited).
- **AC-003.12** IF open registration is enabled (D-15), THEN a user without a diagnostic shall see a prompt to take it.

## Non-functional requirements
- Use Supabase Auth flows only; no custom password handling.
- Auth emails sent from AGORA domain via Resend SMTP (011).
- Login and recovery endpoints rate-limited.

## Out of scope
Social login. Magic links. Multiple admins management UI (admin role set via SQL/seed).
