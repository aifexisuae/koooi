-- Diary totals follow the caller's time zone; without one they stay on
-- India time as before. A trip under way is not yet one without a catch.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(9);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated');
select set_config('request.jwt.claims',
  json_build_object('sub', '00000000-0000-4000-a000-00000000000a', 'role', 'authenticated', 'aal', 'aal1')::text, true);
create function pg_temp.band(p_stats jsonb, p_band text) returns int language sql as $$
  select coalesce((select (x ->> 'count')::int from jsonb_array_elements(p_stats -> 'by_time') x where x ->> 'band' = p_band), 0);
$$;
grant execute on function pg_temp.band(jsonb, text) to authenticated;
set local role authenticated;

-- 07:00 in Dubai is 08:30 in India; 23:30 on 30 Nov in Dubai is already December there.
do $do$ begin
  perform * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T07:00:00+04:00');
  perform * from public.save_catch('34444444-3333-4333-8333-333333333333', '2026-11-30T23:30:00+04:00');
  perform * from public.save_trip('22222222-2222-4222-8222-222222222222', now() - interval '1 hour');
end $do$;

select is(pg_temp.band(public.my_diary_stats('en', null, 'Asia/Dubai'), 'dawn'), 1, '7 am in the UAE is dawn in the UAE');
select is(pg_temp.band(public.my_diary_stats('en', null, 'Asia/Dubai'), 'day'), 0, 'and not day');
select is(pg_temp.band(public.my_diary_stats('en'), 'dawn'), 0, 'without a zone: India time, as before');
select is(pg_temp.band(public.my_diary_stats('en'), 'day'), 1, 'where it is 8:30');
select is((select array_agg(x ->> 'month') from jsonb_array_elements(public.my_diary_stats('en', null, 'Asia/Dubai') -> 'by_month') x),
  array['2026-11', '2026-12'], 'months follow the zone too');
select is((select array_agg(x ->> 'month') from jsonb_array_elements(public.my_diary_stats('en') -> 'by_month') x),
  array['2026-12'], 'and stay on India time without one');
select throws_ok($$ select public.my_diary_stats('en', null, 'Mars/Olympus') $$, '22023', null, 'an unknown zone is an error');
select is((public.my_diary_stats('en') ->> 'zero_catch_trips')::int, 0, 'a trip under way is not one without a catch');
do $do$ begin perform * from public.save_trip('22222222-2222-4222-8222-222222222222', now() - interval '1 hour', now()); end $do$;
select is((public.my_diary_stats('en') ->> 'zero_catch_trips')::int, 1, 'it is once it has ended');

select * from finish();
rollback;
