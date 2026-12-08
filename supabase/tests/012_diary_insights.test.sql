-- S5-01 diary insights: my_diary_stats breakdowns (species, best weight,
-- zero-catch trips, moon phase, time of day, spot) count only the caller's
-- live rows; another angler's catches and spots never appear.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(14);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

-- Rahul has a busy spot and a catch; none of it may leak into Anu's stats.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin perform * from public.save_private_spot('99999999-9999-4999-8999-999999999999', 'Rahul jetty', 9.95, 76.26, 'sea'); end $do$;
do $do$ begin perform * from public.save_catch('98999999-9999-4999-8999-999999999999', '2026-12-01T12:00:00+05:30', 'asian-seabass', null,
  9000, null, 'sea', null, null, false, null, null, (select id from public.private_spots limit 1)); end $do$;

reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform * from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'Canal', 9.585, 76.522, 'canal'); end $do$;
-- 06:30 IST = dawn, moon phase 7 (waning crescent); 450 g pearl spot at the canal.
do $do$ begin perform * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
  450, 240, 'canal', null, null, false, null, null, (select id from public.private_spots limit 1)); end $do$;
-- Second pearl spot, heavier, same spot, 06:45 IST.
do $do$ begin perform * from public.save_catch('34444444-3333-4333-8333-333333333333', '2026-12-06T06:45:00+05:30', 'pearl-spot', null,
  620, null, 'canal', null, null, true, null, null, (select id from public.private_spots limit 1)); end $do$;
-- 18:00 IST = dusk, moon phase 3 (waxing gibbous); seabass with its own coordinates.
do $do$ begin perform * from public.save_catch('44444444-4444-4444-8444-444444444444', '2026-11-20T18:00:00+05:30', 'asian-seabass', null,
  2800, null, 'backwater', null, null, true, 9.31, 76.38); end $do$;
-- A deleted catch never counts.
do $do$ begin perform * from public.save_catch('45555555-4444-4444-8444-444444444444', '2026-11-21T22:00:00+05:30', 'asian-seabass', null,
  5000, null, 'backwater', null, null, false, null, null); end $do$;
do $do$ begin perform public.delete_catch((select id from public.catches where weight_g = 5000)); end $do$;
-- One blank trip.
do $do$ begin perform * from public.save_trip('22222222-2222-4222-8222-222222222222', '2026-12-02T05:00:00+05:30', '2026-12-02T08:00:00+05:30',
  null, true); end $do$;

select is((select (j ->> 'catches')::int from (select public.my_diary_stats('en') as j) s), 3, 'three live catches');
select is((select (j ->> 'species')::int from (select public.my_diary_stats('en') as j) s), 2, 'two species');
select is((select (j ->> 'heaviest_g')::int from (select public.my_diary_stats('en') as j) s), 2800, 'heaviest is my own, not the other angler''s');
select is((select (j ->> 'zero_catch_trips')::int from (select public.my_diary_stats('en') as j) s), 1, 'one blank trip');
select is((select (x ->> 'count')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_species') x where x ->> 'slug' = 'pearl-spot'), 2,
  'pearl spot counted twice');
select is((select (x ->> 'best_g')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_species') x where x ->> 'slug' = 'pearl-spot'), 620,
  'personal best per species');
select is((select (x ->> 'count')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_moon') x where (x ->> 'phase')::int = 7), 2,
  'two catches in the waning crescent');
select is((select (x ->> 'count')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_moon') x where (x ->> 'phase')::int = 3), 1,
  'one catch in the waxing gibbous');
select is((select (x ->> 'count')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_time') x where x ->> 'band' = 'dawn'), 2, 'two at dawn');
select is((select (x ->> 'count')::int from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_time') x where x ->> 'band' = 'dusk'), 1, 'one at dusk');
select is((select jsonb_array_length(j -> 'by_spot') from (select public.my_diary_stats('en') as j) s), 1, 'only my own spot is listed');
select is((select x ->> 'label' from (select public.my_diary_stats('en') as j) s, jsonb_array_elements(j -> 'by_spot') x), 'Canal', 'spot label');
select is((select (public.my_diary_stats('en', '2026-12-01') ->> 'catches')::int), 2, 'from-date filter');

reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select public.my_diary_stats() $$, '42501', null, 'anon cannot read insights');

select * from finish();
rollback;
