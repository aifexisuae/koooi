-- Trip tracker flags: off until the owner turns them on, readable before
-- sign-in, and not writable by clients.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(6);

set local role anon;
select is((select enabled from public.get_flags() where key = 'trip.tracker'), false, 'trip tracker is off by default and visible to guests');
select is((select enabled from public.get_flags() where key = 'trip.video'), false, 'trip video is off by default and visible to guests');
select throws_ok($$ update public.feature_flags set enabled = true where key = 'trip.tracker' $$, '42501', null, 'guests cannot turn the trip tracker on');
reset role;

set local role authenticated;
select throws_ok($$ update public.feature_flags set enabled = true where key = 'trip.tracker' $$, '42501', null, 'signed-in users cannot turn the trip tracker on');
select throws_ok($$ update public.feature_flags set enabled = true where key = 'trip.video' $$, '42501', null, 'signed-in users cannot turn the trip video on');
select throws_ok($$ insert into public.feature_flags (key, enabled, description) values ('trip.other', true, 'x') $$, '42501', null, 'signed-in users cannot add flags');
reset role;

select * from finish();
rollback;
