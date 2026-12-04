-- 001-foundation · T-001.06: profiles are private, and clients cannot change
-- their own role or status (privilege escalation / self-activation).
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-4111-8111-111111111111', 'a@example.test', 'authenticated', 'authenticated'),
  ('22222222-2222-4222-8222-222222222222', 'b@example.test', 'authenticated', 'authenticated'),
  ('99999999-9999-4999-8999-999999999999', 'admin-t@example.test', 'authenticated', 'authenticated');
insert into public.profiles (user_id, role, status) values
  ('11111111-1111-4111-8111-111111111111', 'client', 'pending_payment'),
  ('22222222-2222-4222-8222-222222222222', 'client', 'active'),
  ('99999999-9999-4999-8999-999999999999', 'admin', 'active');

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated","aal":"aal1"}';

select results_eq(
  $$ select user_id from public.profiles $$,
  $$ values ('11111111-1111-4111-8111-111111111111'::uuid) $$,
  'a client sees only their own profile'
);
select is(public.is_active_client(), false, 'pending client is not active');

-- RLS hides the row from the update, so nothing changes.
update public.profiles set status = 'active', role = 'admin' where user_id = '11111111-1111-4111-8111-111111111111';
select results_eq(
  $$ select role::text, status::text from public.profiles $$,
  $$ values ('client', 'pending_payment') $$,
  'a client cannot activate themselves or become admin'
);
select throws_ok(
  $$ insert into public.profiles (user_id, role, status) values (gen_random_uuid(), 'admin', 'active') $$,
  '42501', null,
  'clients cannot insert profiles'
);
select throws_ok(
  $$ delete from public.profiles $$,
  '42501', null,
  'clients cannot delete profiles'
);

set local request.jwt.claims = '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated","aal":"aal1"}';
select is(public.is_active_client(), true, 'active client is active');

-- Admin with aal2 can read and update every profile.
set local request.jwt.claims = '{"sub":"99999999-9999-4999-8999-999999999999","role":"authenticated","aal":"aal2"}';
select is(
  (select count(*) from public.profiles where user_id in (
    '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', '99999999-9999-4999-8999-999999999999')),
  3::bigint,
  'admin with aal2 reads other users'' profiles'
);
update public.profiles set status = 'suspended' where user_id = '22222222-2222-4222-8222-222222222222';
reset role;
select is(
  (select status::text from public.profiles where user_id = '22222222-2222-4222-8222-222222222222'),
  'suspended',
  'admin with aal2 can update a client status'
);

select * from finish();
rollback;
