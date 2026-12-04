-- 001-foundation · AC-001.6: every table in `public` has RLS enabled, and the
-- anon role has no table privileges (default deny).
begin;
create extension if not exists pgtap with schema extensions;
select plan(3);

select is_empty(
  $$ select tablename from pg_tables where schemaname = 'public' and rowsecurity = false $$,
  'every public table has row level security enabled'
);

select is_empty(
  $$ select table_name || ':' || privilege_type
     from information_schema.role_table_grants
     where grantee = 'anon' and table_schema = 'public' $$,
  'anon has no privileges on any public table'
);

select is_empty(
  $$ select p.proname
     from pg_proc p
     join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public'
       and p.prosecdef
       and not exists (
         select 1 from unnest(coalesce(p.proconfig, '{}')) c where c like 'search_path=%'
       ) $$,
  'every security definer function in public pins its search_path'
);

select * from finish();
rollback;
