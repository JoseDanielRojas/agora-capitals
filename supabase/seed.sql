-- 001-foundation · T-001.07 · LOCAL FAKE DATA ONLY.
--
-- Runs after migrations on `supabase db reset` (local only; never on staging or
-- production). Every name, email and phone below is invented
-- (constitution §II.13). Emails use the reserved `.test` TLD.
--
-- Local sign-in (all users): password `agora-local-only-123`
--   admin@example.test            role admin (enrol TOTP at /admin/mfa to get aal2)
--   cliente.activo@example.test   client, status active
--   cliente.pendiente@example.test client, status pending_payment

-- ---------------------------------------------------------------------------
-- Auth users (+ email identities so password sign-in works)
-- ---------------------------------------------------------------------------
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000',
  u.id,
  'authenticated',
  'authenticated',
  u.email,
  extensions.crypt('agora-local-only-123', extensions.gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{}'::jsonb,
  now(),
  now(),
  '', '', '', ''
from (values
  ('a0000000-0000-4000-8000-000000000001'::uuid, 'admin@example.test'),
  ('c0000000-0000-4000-8000-000000000001'::uuid, 'cliente.activo@example.test'),
  ('c0000000-0000-4000-8000-000000000002'::uuid, 'cliente.pendiente@example.test')
) as u (id, email);

insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
select
  gen_random_uuid(),
  u.id,
  u.id::text,
  'email',
  jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  now(),
  now(),
  now()
from auth.users u
where u.email like '%@example.test';

-- ---------------------------------------------------------------------------
-- Profiles
-- ---------------------------------------------------------------------------
insert into public.profiles (user_id, role, status, activated_at) values
  ('a0000000-0000-4000-8000-000000000001', 'admin',  'active',          now()),
  ('c0000000-0000-4000-8000-000000000001', 'client', 'active',          now()),
  ('c0000000-0000-4000-8000-000000000002', 'client', 'pending_payment', null);

-- ---------------------------------------------------------------------------
-- Diagnostics: one per result. Amounts in CRC minor units (céntimos).
-- `answers` is a stand-in until the question schema lands in spec 002.
-- ---------------------------------------------------------------------------
insert into public.diagnostics (
  id, email, full_name, whatsapp, answers, coverage_months, monthly_surplus,
  currency, result, consent_version, consented_at, user_id
) values
  (
    'd0000000-0000-4000-8000-000000000001',
    'cliente.activo@example.test', 'Ana Prueba Ficticia', '+506 0000-0001',
    '{"placeholder": true}', 8.00, 25000000,
    'CRC', 'ready', 'dev-placeholder', now(),
    'c0000000-0000-4000-8000-000000000001'
  ),
  (
    'd0000000-0000-4000-8000-000000000002',
    'cliente.pendiente@example.test', 'Bruno Ejemplo Inventado', '+506 0000-0002',
    '{"placeholder": true}', 4.50, 5000000,
    'CRC', 'preparing', 'dev-placeholder', now(),
    'c0000000-0000-4000-8000-000000000002'
  ),
  (
    'd0000000-0000-4000-8000-000000000003',
    'prospecto@example.test', 'Carla Demo Simulada', '+506 0000-0003',
    '{"placeholder": true}', 1.00, -2000000,
    'CRC', 'not_ready', 'dev-placeholder', now(),
    null
  );
