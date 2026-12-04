-- 001-foundation · T-001.06: the admin audit log is append-only and admin-read-only.
begin;
create extension if not exists pgtap with schema extensions;
select plan(7);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-4111-8111-111111111111', 'a@example.test', 'authenticated', 'authenticated'),
  ('99999999-9999-4999-8999-999999999999', 'admin-t@example.test', 'authenticated', 'authenticated');
insert into public.profiles (user_id, role, status) values
  ('11111111-1111-4111-8111-111111111111', 'client', 'active'),
  ('99999999-9999-4999-8999-999999999999', 'admin', 'active');

-- The server (service role) can append.
set local role service_role;
select lives_ok(
  $$ insert into public.admin_audit_log (actor_id, action, target_user_id)
     values ('99999999-9999-4999-8999-999999999999', 'test.action', '11111111-1111-4111-8111-111111111111') $$,
  'service role can append to the audit log'
);
select throws_ok(
  $$ update public.admin_audit_log set action = 'tampered' $$,
  '42501', null,
  'service role cannot update audit entries'
);
select throws_ok(
  $$ delete from public.admin_audit_log $$,
  '42501', null,
  'service role cannot delete audit entries'
);

-- Even the table owner is blocked by the trigger.
reset role;
select throws_ok(
  $$ update public.admin_audit_log set action = 'tampered' $$,
  '42501', 'admin_audit_log is append-only',
  'the owner cannot update audit entries either'
);

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated","aal":"aal1"}';
select is_empty($$ select 1 from public.admin_audit_log $$, 'clients cannot read the audit log');
select throws_ok(
  $$ insert into public.admin_audit_log (action) values ('forged') $$,
  '42501', null,
  'clients cannot write to the audit log'
);

set local request.jwt.claims = '{"sub":"99999999-9999-4999-8999-999999999999","role":"authenticated","aal":"aal2"}';
select is((select count(*) from public.admin_audit_log), 1::bigint, 'admin with aal2 reads the audit log');

select * from finish();
rollback;
