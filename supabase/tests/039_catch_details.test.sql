-- Catch details (FR-06): owner-only, behind diary.catch_details, version
-- checked like save_catch, value ranges enforced. Denial cases for another
-- angler and anon.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(16);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert on refs to authenticated, anon;

-- Anu saves a catch; the flag is off.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs select 'catch', id from public.save_catch('33333333-3333-4333-8333-333333333333',
  '2026-12-06T06:30:00+04:00', null, null, 9000, 900, 'sea', 'Squid');
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 1, '4/0', 'jigging') $$,
  '55000', null, 'details refused while the flag is off');
select throws_ok($$ select * from public.list_my_catch_details() $$, '55000', null, 'list refused while the flag is off');
reset role;

update public.feature_flags set enabled = true where key = 'diary.catch_details';

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.save_catch_details((select id from refs where name = 'catch'), 1, ' 4/0 ', 'jigging', 42.5, 26.3,
  'falling', 2, 29.4, 12, 250, 1.2), 2, 'details saved, version bumped');
select is((select row(hook_size, technique, depth_m, tide_state, wave_m)::text from public.catches),
  '(4/0,jigging,42.5,falling,1.2)', 'details stored and trimmed');
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 1, null, 'trolling') $$,
  '40001', null, 'stale version rejected');
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 2, null, 'dynamite') $$,
  '23514', null, 'unknown technique rejected');
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 2, null, null, null, 55) $$,
  '23514', null, 'impossible water temperature rejected');
select lives_ok($$ select * from public.save_catch('33333333-3333-4333-8333-333333333333',
  '2026-12-06T06:30:00+04:00', null, null, 9500, 900, 'sea', 'Squid', null, false, null, null, null, null, 2) $$,
  'main catch fields edited');
select is((select technique from public.catches), 'jigging', 'editing the catch keeps its details');
select is((select row(technique, tide_state, version)::text from public.list_my_catch_details()),
  '(jigging,falling,3)', 'owner lists details with the current version');
select ok((select (public.export_my_data() -> 'catches' -> 0 ->> 'technique') = 'jigging'), 'details are in my data export');
reset role;

-- Rahul cannot read or change Anu's details.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 3, null, 'trolling') $$,
  'P0002', null, 'another angler cannot save details on my catch');
select is((select count(*)::int from public.list_my_catch_details()), 0, 'another angler lists none of my details');
update public.catches set technique = 'trolling';
reset role;
select is((select technique from public.catches), 'jigging', 'another angler cannot update my details directly');

-- Anon.
set local role anon;
select throws_ok($$ select public.save_catch_details((select id from refs where name = 'catch'), 3) $$,
  '42501', null, 'anon cannot save details');
select throws_ok($$ select * from public.list_my_catch_details() $$, '42501', null, 'anon cannot list details');
reset role;

select * from finish();
rollback;
