-- 001-foundation · T-001.06: a client can read only their own diagnostics;
-- an admin needs MFA (aal2) to read everyone's; nobody but the server writes.
begin;
create extension if not exists pgtap with schema extensions;
select plan(11);

-- Fixtures (fake). Created as the migration owner, before switching roles.
insert into auth.users (id, email, aud, role) values
  ('11111111-1111-4111-8111-111111111111', 'a@example.test', 'authenticated', 'authenticated'),
  ('22222222-2222-4222-8222-222222222222', 'b@example.test', 'authenticated', 'authenticated'),
  ('99999999-9999-4999-8999-999999999999', 'admin-t@example.test', 'authenticated', 'authenticated');

insert into public.profiles (user_id, role, status) values
  ('11111111-1111-4111-8111-111111111111', 'client', 'active'),
  ('22222222-2222-4222-8222-222222222222', 'client', 'pending_payment'),
  ('99999999-9999-4999-8999-999999999999', 'admin', 'active');

-- Remove seed rows so counts are exact.
delete from public.diagnostics;
insert into public.diagnostics (email, full_name, whatsapp, answers, currency, result, consent_version, consented_at, user_id) values
  ('a@example.test', 'Cliente A', '+506 0000-0000', '{}', 'CRC', 'ready', 't', now(), '11111111-1111-4111-8111-111111111111'),
  ('b@example.test', 'Cliente B', '+506 0000-0000', '{}', 'CRC', 'preparing', 't', now(), '22222222-2222-4222-8222-222222222222'),
  ('x@example.test', 'Prospecto', '+506 0000-0000', '{}', 'CRC', 'not_ready', 't', now(), null);

-- Client A
set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated","aal":"aal1"}';

select results_eq(
  $$ select email::text from public.diagnostics $$,
  $$ values ('a@example.test') $$,
  'client A sees only their own diagnostic'
);
select is_empty(
  $$ select 1 from public.diagnostics where user_id = '22222222-2222-4222-8222-222222222222' $$,
  'client A cannot read client B''s diagnostic even when filtering for it'
);
select throws_ok(
  $$ insert into public.diagnostics (email, full_name, whatsapp, answers, currency, result, consent_version, consented_at)
     values ('a@example.test', 'X', '+506 0000-0000', '{}', 'CRC', 'ready', 't', now()) $$,
  '42501', null,
  'clients cannot insert diagnostics'
);
select throws_ok(
  $$ update public.diagnostics set result = 'ready' $$,
  '42501', null,
  'clients cannot update diagnostics'
);
select throws_ok(
  $$ delete from public.diagnostics $$,
  '42501', null,
  'clients cannot delete diagnostics'
);

-- Client B
set local request.jwt.claims = '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated","aal":"aal1"}';
select results_eq(
  $$ select email::text from public.diagnostics $$,
  $$ values ('b@example.test') $$,
  'client B (pending payment) sees only their own diagnostic'
);

-- Admin without MFA (aal1) is treated as a regular user with no diagnostics.
set local request.jwt.claims = '{"sub":"99999999-9999-4999-8999-999999999999","role":"authenticated","aal":"aal1"}';
select is(public.is_admin(), false, 'admin role without aal2 is not admin');
select is_empty($$ select 1 from public.diagnostics $$, 'admin with aal1 reads no diagnostics');

-- Admin with MFA (aal2) sees all.
set local request.jwt.claims = '{"sub":"99999999-9999-4999-8999-999999999999","role":"authenticated","aal":"aal2"}';
select is(public.is_admin(), true, 'admin role with aal2 is admin');
select is((select count(*) from public.diagnostics), 3::bigint, 'admin with aal2 reads all diagnostics');

-- Anonymous visitors have no table access at all.
reset request.jwt.claims;
set local role anon;
select throws_ok(
  $$ select 1 from public.diagnostics $$,
  '42501', null,
  'anon cannot read diagnostics'
);

select * from finish();
rollback;
