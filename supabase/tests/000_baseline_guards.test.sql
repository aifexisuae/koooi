-- Baseline guards that every future migration must keep passing.
-- They check database-wide properties, so new tables and functions are covered
-- automatically. Table-specific access tests live in their own files.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(5);

select is_empty(
  $$ select c.relname
       from pg_class c
       join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relkind in ('r', 'p')
        and not c.relrowsecurity $$,
  'every table in public has row level security enabled'
);

select is_empty(
  $$ select c.relname
       from pg_class c
       join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public'
        and c.relkind = 'v'
        and not coalesce('security_invoker=true' = any (c.reloptions), false) $$,
  'every view in public runs with the caller''s permissions (security_invoker)'
);

select is_empty(
  $$ select n.nspname || '.' || p.proname
       from pg_proc p
       join pg_namespace n on n.oid = p.pronamespace
      where n.nspname in ('public', 'private')
        and p.prosecdef
        and not exists (
          select 1 from unnest(coalesce(p.proconfig, '{}')) cfg
           where cfg like 'search_path=%') $$,
  'every security definer function pins its search_path'
);

select is_empty(
  $$ select table_name || ':' || privilege_type
       from information_schema.role_table_grants
      where table_schema = 'public'
        and grantee = 'anon'
        and privilege_type in ('INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER') $$,
  'anon has no write privileges on any public table'
);

select is_empty(
  $$ select table_name || ':' || privilege_type
       from information_schema.role_table_grants
      where table_schema = 'public'
        and grantee = 'PUBLIC' $$,
  'no public table grants privileges to PUBLIC'
);

select * from finish();
rollback;
