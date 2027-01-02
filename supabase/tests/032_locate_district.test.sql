-- C-01 locate_district: a point in Kochi resolves to Ernakulam in the
-- reader's language, a point abroad resolves to nothing, bad input is
-- refused, guests may call it, and nothing about the call is stored.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(10);

set local role anon;
select is((select code from public.locate_district(9.93, 76.26, 'en')), 'IN-KL-EKM', 'Kochi is in Ernakulam');
select is((select name from public.locate_district(9.93, 76.26, 'en')), 'Ernakulam', 'name in English');
select isnt((select name from public.locate_district(9.93, 76.26, 'ml')), 'Ernakulam', 'name in Malayalam differs');
select is_empty($$ select * from public.locate_district(51.5, -0.12, 'en') $$, 'London has no known district');
select results_eq($$ select code, time_zone from public.locate_district(24.47, 54.32, 'en') $$,
  $$ values ('AE-AZ-AUH'::text, 'Asia/Dubai'::text) $$, 'the Abu Dhabi Corniche is in Abu Dhabi, on UAE time');
-- Emirates: by border on land, by the nearest coast at sea. The same answer
-- for the exact place and for it rounded to 0.1 degree, as the apps send it.
select is_empty($$
  select p.name, p.want, l.code from (values
    ('Dubai Marina', 25.08, 55.14, 'AE-DU-DXB'), ('Hatta, near Oman', 24.80, 56.12, 'AE-DU-DXB'),
    ('Sharjah city', 25.35, 55.39, 'AE-SH-SHJ'), ('Khor Fakkan, east coast', 25.35, 56.35, 'AE-SH-SHJ'),
    ('Ajman city', 25.41, 55.45, 'AE-AJ-AJM'), ('Umm Al Quwain', 25.56, 55.56, 'AE-UQ-UAQ'),
    ('Ras Al Khaimah', 25.79, 55.94, 'AE-RK-RAK'), ('Fujairah', 25.13, 56.33, 'AE-FU-FUJ'),
    ('Al Ain, 140 km from the centre', 24.20, 55.75, 'AE-AZ-AUH'), ('Ruwais', 24.11, 52.73, 'AE-AZ-AUH'),
    ('30 km off Dubai', 25.35, 54.95, 'AE-DU-DXB'), ('20 km off Fujairah', 25.20, 56.55, 'AE-FU-FUJ')
  ) as p(name, lat, lng, want)
  cross join lateral (values (p.lat, p.lng), (round(p.lat, 1), round(p.lng, 1))) as at(lat, lng)
  left join lateral public.locate_district(at.lat::float, at.lng::float, 'en') l on true
  where l.code is distinct from p.want $$, 'each emirate is found on land and at sea');
select is_empty($$
  select l.code from (values (26.18, 56.25), (26.35, 56.15), (24.35, 56.75), (24.25, 55.80), (25.29, 51.53), (26.75, 55.90)) as p(lat, lng)
  cross join lateral public.locate_district(p.lat, p.lng, 'en') l $$,
  'Khasab, the sea off Musandam, Sohar, Buraimi, Doha and Qeshm are not called an emirate');
select throws_ok($$ select * from public.locate_district(200, 0, 'en') $$, '22023', null, 'invalid latitude refused');
select throws_ok($$ select * from private.neighbour_areas $$, '42501', null, 'neighbour outlines are not readable');
reset role;
select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'locate_district' and p.provolatile = 's'),
  1, 'locate_district is read-only (stable)');

select * from finish();
rollback;
