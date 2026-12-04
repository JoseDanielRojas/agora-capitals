-- 001-foundation · T-001.05 · init_core
--
-- Base schema shared by every feature: enums, profiles, the diagnostics contract
-- (owned by 002, consumed by 003), the append-only admin audit log, the RLS
-- helper functions and the default-deny privilege setup.
--
-- Security model (constitution §II.9, docs/security.md):
--   * RLS is enabled on every table in `public`; no policy = no access.
--   * `anon` gets no table privileges at all. Public flows (the diagnostic)
--     write through the server with the service role.
--   * Admin rights require role = 'admin' AND an MFA-verified session (aal2).

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
create extension if not exists citext with schema extensions;

-- ---------------------------------------------------------------------------
-- Default deny: objects created from now on in `public` are not reachable by
-- anon/authenticated until a migration grants it explicitly.
-- (Supabase grants everything to anon/authenticated by default.)
-- ---------------------------------------------------------------------------
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
create type public.user_role as enum ('client', 'admin');
create type public.account_status as enum ('pending_payment', 'active', 'suspended');
create type public.diagnostic_result as enum ('not_ready', 'preparing', 'ready');

-- ---------------------------------------------------------------------------
-- updated_at trigger
-- ---------------------------------------------------------------------------
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles: one row per account, created by the server when an invited user
-- verifies their email (spec 003). Role and status are changed only by admins
-- or by security-definer functions (payments, spec 004).
-- ---------------------------------------------------------------------------
create table public.profiles (
  user_id      uuid primary key references auth.users (id) on delete cascade,
  role         public.user_role not null default 'client',
  status       public.account_status not null default 'pending_payment',
  activated_at timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is 'One row per account. Role/status changes only via admin or security-definer functions.';

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- diagnostics: shared contract between 002 (writes submissions) and 003
-- (links a submission to the account via user_id). Spec 002 adds
-- questions_version, rules_version and result_reasons in its own migration.
-- Money: integer minor units + ISO 4217 currency.
-- ---------------------------------------------------------------------------
create table public.diagnostics (
  id               uuid primary key default gen_random_uuid(),
  email            extensions.citext not null,
  full_name        text not null check (length(full_name) between 1 and 200),
  whatsapp         text not null check (length(whatsapp) between 4 and 32),
  answers          jsonb not null,
  coverage_months  numeric(8, 2),
  monthly_surplus  bigint,
  currency         char(3) not null check (currency ~ '^[A-Z]{3}$'),
  result           public.diagnostic_result not null,
  consent_version  text not null,
  consented_at     timestamptz not null,
  user_id          uuid references auth.users (id) on delete set null,
  created_at       timestamptz not null default now()
);

comment on table public.diagnostics is 'Public diagnostic submissions. Inserted by the server (service role) only.';
comment on column public.diagnostics.monthly_surplus is 'Integer minor units of `currency`.';

create index diagnostics_email_idx on public.diagnostics (email);
create index diagnostics_user_id_idx on public.diagnostics (user_id) where user_id is not null;

-- ---------------------------------------------------------------------------
-- admin_audit_log: append-only record of admin actions on client data/access.
-- actor_id/target_user_id intentionally have no FK so records survive account
-- deletion.
-- ---------------------------------------------------------------------------
create table public.admin_audit_log (
  id             bigint generated always as identity primary key,
  actor_id       uuid,
  action         text not null check (length(action) between 1 and 100),
  target_user_id uuid,
  details        jsonb not null default '{}'::jsonb,
  at             timestamptz not null default now()
);

comment on table public.admin_audit_log is 'Append-only. No role may update or delete rows.';

create index admin_audit_log_target_idx on public.admin_audit_log (target_user_id, at desc);

create function public.prevent_audit_log_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'admin_audit_log is append-only'
    using errcode = 'insufficient_privilege';
end;
$$;

-- Blocks UPDATE/DELETE even for the table owner, on top of the revoked grants.
create trigger admin_audit_log_append_only
  before update or delete on public.admin_audit_log
  for each row execute function public.prevent_audit_log_mutation();

create trigger admin_audit_log_no_truncate
  before truncate on public.admin_audit_log
  for each statement execute function public.prevent_audit_log_mutation();

-- ---------------------------------------------------------------------------
-- RLS helper functions. SECURITY DEFINER (owner bypasses RLS on profiles, so
-- no policy recursion) with an empty search_path to prevent hijacking.
-- ---------------------------------------------------------------------------
create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    coalesce((select auth.jwt() ->> 'aal'), '') = 'aal2'
    and exists (
      select 1
      from public.profiles p
      where p.user_id = (select auth.uid())
        and p.role = 'admin'
    );
$$;

comment on function public.is_admin() is 'True only for role=admin with an MFA-verified (aal2) session.';

create function public.is_active_client()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = (select auth.uid())
      and p.status = 'active'
  );
$$;

comment on function public.is_active_client() is 'True when the caller''s account status is active (paid).';

revoke execute on function public.is_admin() from public, anon;
revoke execute on function public.is_active_client() from public, anon;
grant execute on function public.is_admin() to authenticated, service_role;
grant execute on function public.is_active_client() to authenticated, service_role;

-- Trigger functions are never called directly.
revoke execute on function public.set_updated_at() from public, anon, authenticated;
revoke execute on function public.prevent_audit_log_mutation() from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.diagnostics enable row level security;
alter table public.admin_audit_log enable row level security;

-- profiles: read own or admin; update admin only; no insert/delete from clients.
create policy profiles_select_own_or_admin on public.profiles
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

create policy profiles_update_admin on public.profiles
  for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

-- diagnostics: read own (linked by user_id) or admin. Writes via service role only.
create policy diagnostics_select_own_or_admin on public.diagnostics
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

-- admin_audit_log: admin read only. Inserts via service role / definer functions.
create policy admin_audit_log_select_admin on public.admin_audit_log
  for select to authenticated
  using ((select public.is_admin()));

-- ---------------------------------------------------------------------------
-- Grants (explicit; everything else is denied)
-- ---------------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;

grant select on public.profiles to authenticated;
grant update (role, status, activated_at) on public.profiles to authenticated;
grant select on public.diagnostics to authenticated;
grant select on public.admin_audit_log to authenticated;

-- The service role bypasses RLS but not grants: it may append to the audit log,
-- never rewrite it.
revoke update, delete, truncate on public.admin_audit_log from service_role;
