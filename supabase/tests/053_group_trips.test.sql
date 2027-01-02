-- G1-02 group trips: chosen people only, all from the same group; organiser
-- or admin edits; stale edits refused; diary trips untouched.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(22);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-b200-00000000000a', 'a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b200-00000000000b', 'b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b200-00000000000c', 'c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b200-00000000000d', 'd@example.test', 'authenticated', 'authenticated');
update public.feature_flags set enabled = true where key = 'groups.private';

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-4000-b200-00000000000' || p_who, 'role', 'authenticated')::text, true);
$$;
create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated;
create function pg_temp.r(p_name text) returns uuid language sql as $$ select id from refs where name = p_name $$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.fishing_group_members where name = p_name $$;
grant execute on function pg_temp.r(text) to authenticated;
grant execute on function pg_temp.mid(text) to authenticated;

select pg_temp.act('a');
set local role authenticated;
insert into refs (name, id) values ('g', public.create_fishing_group(gen_random_uuid(), 'Dawn Crew', 'AED', 'Anas'));
select public.add_named_group_member(pg_temp.r('g'), 'Guest');
insert into refs (name, code) select 'code', code from public.create_fishing_group_invite(pg_temp.r('g'));
reset role;
select pg_temp.act('b');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'code'), 'Babu');
reset role;
select pg_temp.act('c');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'code'), 'Carl');
reset role;
select pg_temp.act('d');
set local role authenticated;
insert into refs (name, id) values ('g2', public.create_fishing_group(gen_random_uuid(), 'Other Crew', 'INR', 'Dan'));
reset role;

select pg_temp.act('b');
set local role authenticated;
insert into refs (name, id) values ('t', public.create_group_trip(pg_temp.r('g'), '00000000-0000-4000-b200-0000000000f1',
  ' Fujairah kings ', '2027-02-05 01:00+00', '2027-02-05 09:00+00', 'Asia/Dubai', array[pg_temp.mid('Babu'), pg_temp.mid('Guest')]));
select is(public.create_group_trip(pg_temp.r('g'), '00000000-0000-4000-b200-0000000000f1', 'Again', now(), null, 'Asia/Dubai',
  array[pg_temp.mid('Babu')]), pg_temp.r('t'), 'a retry returns the same trip');
select is(public.get_fishing_group(pg_temp.r('g')) #>> '{trips,0,name}', 'Fujairah kings', 'the group sees the trip');
select is(jsonb_array_length(public.get_fishing_group(pg_temp.r('g')) #> '{trips,0,member_ids}'), 2, 'only chosen people are on it');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Empty', now(), null, 'Asia/Dubai', '{}') $$,
  '22023', null, 'a trip needs people');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Mixed', now(), null, 'Asia/Dubai',
  array[pg_temp.mid('Babu'), pg_temp.mid('Dan')]) $$, 'P0002', null, 'people of another group are refused');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Zone', now(), null, 'Mars/Base',
  array[pg_temp.mid('Babu')]) $$, '22023', null, 'an unknown time zone is refused');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Back', now(), now() - interval '1 hour', 'Asia/Dubai',
  array[pg_temp.mid('Babu')]) $$, '23514', null, 'a trip cannot end before it starts');
select throws_ok($$ select * from public.group_trips $$, '42501', null, 'trips table is closed');
select throws_ok($$ select * from public.group_trip_members $$, '42501', null, 'trip members table is closed');
reset role;

select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select public.update_group_trip(pg_temp.r('t'), 1, 'Mine', now(), null, 'Asia/Dubai', array[pg_temp.mid('Carl')]) $$,
  '42501', null, 'another member cannot change it');
select throws_ok($$ select public.cancel_group_trip(pg_temp.r('t'), 1) $$, '42501', null, 'or cancel it');
reset role;
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.update_group_trip(pg_temp.r('t'), 1, 'Mine', now(), null, 'Asia/Dubai', array[pg_temp.mid('Dan')]) $$,
  'P0002', null, 'an outsider cannot find it');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Spy', now(), null, 'Asia/Dubai', array[pg_temp.mid('Dan')]) $$,
  'P0002', null, 'an outsider cannot plan one');
reset role;

select pg_temp.act('a');
set local role authenticated;
select is(public.update_group_trip(pg_temp.r('t'), 1, 'Fujairah', '2027-02-06 01:00+00', null, 'Asia/Dubai',
  array[pg_temp.mid('Anas'), pg_temp.mid('Guest')]), 2, 'an admin changes it');
select is(public.get_fishing_group(pg_temp.r('g')) #> '{trips,0,member_ids}' ? pg_temp.mid('Babu')::text, false, 'people can come off a trip');
reset role;
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select public.update_group_trip(pg_temp.r('t'), 1, 'Old', now(), null, 'Asia/Dubai', array[pg_temp.mid('Babu')]) $$,
  '40001', null, 'an edit from an old version is refused');
reset role;

-- People who left stay on past trips but cannot be added to new ones.
select pg_temp.act('a');
set local role authenticated;
select public.remove_group_member(pg_temp.r('g'), pg_temp.mid('Guest'));
select is(public.update_group_trip(pg_temp.r('t'), 2, 'Fujairah', '2027-02-06 01:00+00', null, 'Asia/Dubai',
  array[pg_temp.mid('Anas'), pg_temp.mid('Guest')]), 3, 'someone removed stays on the trip they were on');
select throws_ok($$ select public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'New', now(), null, 'Asia/Dubai', array[pg_temp.mid('Guest')]) $$,
  'P0002', null, 'but cannot be added to a new one');
select lives_ok($$ select public.cancel_group_trip(pg_temp.r('t'), 3) $$, 'an admin cancels it');
select throws_ok($$ select public.update_group_trip(pg_temp.r('t'), 4, 'Undo', now(), null, 'Asia/Dubai', array[pg_temp.mid('Anas')]) $$,
  '55000', null, 'a cancelled trip cannot change');
select is_empty($$ select * from public.trips $$, 'no diary trip was written');
reset role;
-- The database itself refuses a mixed group, whatever the function does.
select throws_ok($$ insert into public.group_trip_members (group_id, trip_id, member_id)
  values (pg_temp.r('g'), pg_temp.r('t'), pg_temp.mid('Dan')) $$, '23503', null, 'a foreign key keeps groups apart');

select * from finish();
rollback;
