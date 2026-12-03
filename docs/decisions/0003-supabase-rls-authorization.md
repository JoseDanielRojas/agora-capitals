# ADR-0003: Supabase with RLS as the authorization layer

- Status: Accepted
- Date: 2026-12-03

## Context
Non-negotiable: "access rules in the database, not only in the screen: a client cannot read another's data even by manipulating the URL or API." Also: proven auth provider, admin 2FA, backups.

## Decision
Supabase (Postgres + Auth). Every table has RLS enabled with default deny. Client-facing queries use the user's JWT (anon key), so RLS always applies. The `service_role` key is used only in server-only modules for narrowly scoped operations (diagnostic insert, webhook processing, invites) and those code paths are reviewed and tested. Admin policies require MFA (`aal2`). Cross-tenant pgTAP tests run in CI.

We do **not** use an ORM that connects as a privileged DB user for request handling, to avoid silently bypassing RLS.

## Consequences
- Authorization is testable in SQL and enforced even if UI code has a bug.
- Developers must be comfortable writing SQL policies and functions.
- Vendor coupling is moderate: it's Postgres underneath; Auth is the stickiest part.
