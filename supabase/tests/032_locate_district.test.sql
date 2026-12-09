-- C-01 locate_district: a point in Kochi resolves to Ernakulam in the
-- reader's language, a point abroad resolves to nothing, bad input is
-- refused, guests may call it, and nothing about the call is stored.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(6);

set local role anon;
select is((select code from public.locate_district(9.93, 76.26, 'en')), 'IN-KL-EKM', 'Kochi is in Ernakulam');
select is((select name from public.locate_district(9.93, 76.26, 'en')), 'Ernakulam', 'name in English');
select isnt((select name from public.locate_district(9.93, 76.26, 'ml')), 'Ernakulam', 'name in Malayalam differs');
select is_empty($$ select * from public.locate_district(51.5, -0.12, 'en') $$, 'London has no Kerala district');
select throws_ok($$ select * from public.locate_district(200, 0, 'en') $$, '22023', null, 'invalid latitude refused');
reset role;
select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'locate_district' and p.provolatile = 's'),
  1, 'locate_district is read-only (stable)');

select * from finish();
rollback;
