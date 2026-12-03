# 003 · Accounts, invites and access — Design

## Data (migration `accounts_invites`)
- `invites(id uuid pk, token_hash text unique, email citext, diagnostic_id uuid references diagnostics, expires_at timestamptz, used_at timestamptz, created_by uuid, created_at)`. RLS: admin select only; inserts/updates via server-only client.
- `profiles.previous_status account_status null` (to restore after suspension), `profiles.status_changed_at`.
- SQL functions (security definer):
  - `link_new_user(p_user uuid, p_email citext, p_invite uuid)` — sets `diagnostics.user_id` on latest diagnostic for email, inserts profile, marks invite used. Called from server after verification.
  - `set_account_status(p_user uuid, p_status account_status, p_reason text)` — validates transitions, writes `admin_audit_log` when actor is admin.

## Flows
### Invite
Admin action (010) → server generates 32-byte random token → stores SHA-256 hash → email link `/registro/{token}`.

### Sign-up
`/registro/[token]` (server): hash token, look up valid invite → render form (email read-only). Submit → `supabase.auth.signUp({ email, password, options: { emailRedirectTo: /auth/callback?invite=<id> } })`. Callback route exchanges code, then server calls `link_new_user`. Password rules: min 10 chars, checked against leaked passwords (Supabase setting).

### Gating
- `proxy.ts`: no session → `/login?next=…`. For `/admin/*`: check AAL via `supabase.auth.mfa.getAuthenticatorAssuranceLevel()`; if `aal1` → `/admin/mfa`.
- Dashboard layout (server component) loads `profiles.status`; `pending_payment` → locked layout (005); `suspended` → suspension notice page.
- RLS: client-data tables (capital, positions, plans, lessons, official data, agent questions) require `is_active_client()` for select; `diagnostics`, `profiles`, `payments` readable by owner regardless of status.

### MFA
`/admin/mfa`: enroll (QR) if no factor, else challenge. Admin RLS uses `is_admin()` which requires `aal2`.

### Session inactivity
Supabase JWT expiry short (e.g. 15 min) + client idle timer that signs out after configured inactivity; server checks `last_activity` cookie in proxy.

## Test plan
| AC | Test |
| --- | --- |
| 003.1–003.3 | Playwright: admin sends invite (Inbucket captures email) → sign-up → verify → profile row `pending_payment` |
| 003.5 | Playwright: expired/used token messages |
| 003.6 | Playwright + pgTAP: pending user can read own diagnostic but not lessons/capital |
| 003.8 | Playwright: reset link works once; expired link rejected |
| 003.10 | Playwright: admin without aal2 redirected; pgTAP: aal1 JWT gets no admin rows |
| 003.11 | pgTAP: invalid transitions raise |
