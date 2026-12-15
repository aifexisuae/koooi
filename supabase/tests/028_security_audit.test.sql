-- S9-01 security audit: catalogue-wide checks that every current and future
-- object keeps the default-deny model (SEC baseline, testing strategy T-RLS).
-- A new table, function or grant that breaks a rule fails CI until it is
-- reviewed and, where intended, added to an allow-list below.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(14);

-- Objects that belong to extensions (postgis etc.) are out of scope.
create temp table audit_ext_objs as
  select objid from pg_depend where deptype = 'e';

create temp table audit_tables as
  select c.oid, n.nspname, c.relname, c.relrowsecurity, c.relkind
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname in ('public', 'private')
    and c.relkind in ('r', 'p', 'v', 'm', 'f')
    and c.oid not in (select objid from audit_ext_objs)
    and c.relname not in ('spatial_ref_sys');

create temp table audit_functions as
  select p.oid, n.nspname, p.proname, p.prosecdef, p.proconfig,
         coalesce(p.proacl, acldefault('f', p.proowner)) as acl,
         p.oid::regprocedure::text as signature
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private')
    and p.prokind in ('f', 'p')
    and p.oid not in (select objid from audit_ext_objs);

-- 1. Row level security on every table in the API schema.
select is_empty(
  $$ select relname from audit_tables where nspname = 'public' and relkind in ('r', 'p') and not relrowsecurity $$,
  'every public table has row level security enabled');

-- 2. No views or materialized views in the API schema (they bypass RLS by default).
select is_empty(
  $$ select relname from audit_tables where nspname = 'public' and relkind in ('v', 'm') $$,
  'no views in the public schema');

-- 3. Guests may only read an approved set of reference tables.
select set_eq(
  $$ select relname::text from audit_tables
     where nspname = 'public' and has_table_privilege('anon', oid, 'SELECT') $$,
  array['regions', 'region_translations', 'species', 'species_translations', 'species_aliases',
        'species_regions', 'public_places', 'public_place_translations'],
  'guests can read only the approved reference tables');

select is_empty(
  $$ select relname from audit_tables
     where has_table_privilege('anon', oid, 'INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER') $$,
  'guests cannot write to any table');

-- 4. Signed-in users write directly only to their own diary and spots (RLS scoped).
select set_eq(
  $$ select relname::text from audit_tables
     where has_table_privilege('authenticated', oid, 'INSERT,UPDATE,DELETE') $$,
  array['private_spots', 'trips', 'catches'],
  'signed-in users can write directly only to diary and spot tables');

select is_empty(
  $$ select relname from audit_tables
     where has_table_privilege('authenticated', oid, 'DELETE,TRUNCATE,REFERENCES,TRIGGER') $$,
  'signed-in users cannot delete, truncate, reference or trigger any table');

-- 5. Nothing in the private schema is reachable by API roles.
select is_empty(
  $$ select relname from audit_tables where nspname = 'private'
     and (has_table_privilege('anon', oid, 'SELECT,INSERT,UPDATE,DELETE')
       or has_table_privilege('authenticated', oid, 'SELECT,INSERT,UPDATE,DELETE')) $$,
  'private tables are not reachable by API roles');

select is_empty(
  $$ select signature from audit_functions where nspname = 'private'
     and (has_function_privilege('anon', oid, 'EXECUTE')
       or has_function_privilege('authenticated', oid, 'EXECUTE')) $$,
  'private functions are not executable by API roles');

-- 6. No function is executable by PUBLIC (every grant is explicit).
select is_empty(
  $$ select signature from audit_functions f, aclexplode(f.acl) a
     where a.grantee = 0 and a.privilege_type = 'EXECUTE' $$,
  'no function grants EXECUTE to PUBLIC');

-- 7. Every SECURITY DEFINER function pins its search_path.
select is_empty(
  $$ select signature from audit_functions
     where prosecdef
       and not exists (select 1 from unnest(coalesce(proconfig, '{}')) c where c like 'search_path=%') $$,
  'every security definer function sets search_path');

-- 8. Guest-callable functions are an approved list (read-only public data).
select set_eq(
  $$ select distinct proname::text from audit_functions
     where nspname = 'public' and has_function_privilege('anon', oid, 'EXECUTE') $$,
  array['event_results', 'get_advisories', 'get_article', 'get_comments', 'get_config', 'get_feed',
        'get_flags', 'get_shared_catch', 'get_shop', 'get_species', 'list_articles', 'list_clubs',
        'list_events', 'list_offers', 'list_products', 'list_public_places', 'list_regions', 'list_regulations', 'list_shops',
        'list_species', 'locate_district', 'post_photo_readable', 'record_offer_click'],
  'guests can call only the approved public functions');

-- 9. Sequences are not usable by API roles.
select is_empty(
  $$ select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where n.nspname in ('public', 'private') and c.relkind = 'S'
       and (has_sequence_privilege('anon', c.oid, 'USAGE,UPDATE')
         or has_sequence_privilege('authenticated', c.oid, 'USAGE,UPDATE')) $$,
  'sequences are not usable by API roles');

-- 10. Storage buckets are private (media is served through signed URLs).
select is_empty(
  $$ select id from storage.buckets where public $$,
  'no public storage buckets');

-- 11. Tables without a policy stay closed (RLS on with no policy = deny);
--     tables the API roles can reach must have at least one policy.
select is_empty(
  $$ select t.relname from audit_tables t
     where t.nspname = 'public' and t.relkind in ('r', 'p')
       and (has_table_privilege('anon', t.oid, 'SELECT,INSERT,UPDATE,DELETE')
         or has_table_privilege('authenticated', t.oid, 'SELECT,INSERT,UPDATE,DELETE'))
       and not exists (select 1 from pg_policy p where p.polrelid = t.oid) $$,
  'every table reachable by API roles has at least one policy');

select * from finish();
rollback;
