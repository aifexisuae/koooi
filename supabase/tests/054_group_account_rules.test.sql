-- G1-03 account deletion, export, block, report and moderation for groups.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(26);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-b300-00000000000a', 'a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b300-00000000000b', 'b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b300-00000000000c', 'c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b300-0000000000e1', 'mod@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-b300-0000000000e1', 'moderator', 'test moderator');
update public.feature_flags set enabled = true where key = 'groups.private';

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object(
    'sub', '00000000-0000-4000-b300-' || lpad(p_who, 12, '0'), 'role', 'authenticated', 'aal', 'aal2')::text, true);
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
insert into refs (name, id) values ('g', public.create_fishing_group(gen_random_uuid(), 'Dawn Crew', 'AED', 'Anas', 'Friday boat'));
insert into refs (name, code) select 'a-code', code from public.create_fishing_group_invite(pg_temp.r('g'));
reset role;
select pg_temp.act('b');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'a-code'), 'Babu');
insert into refs (name, id) values ('t', public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Kings', now(), null, 'Asia/Dubai',
  array[pg_temp.mid('Anas'), pg_temp.mid('Babu')]));
reset role;

-- Export: my own part only.
select pg_temp.act('a');
set local role authenticated;
select is(public.export_my_data() #>> '{fishing_groups,0,group}', 'Dawn Crew', 'the export has my group');
select is(public.export_my_data() #>> '{fishing_groups,0,trips,0,name}', 'Kings', 'and my trip');
select is((public.export_my_data() -> 'fishing_groups')::text like '%Babu%', false, 'without other people''s names');
select is(public.export_my_data() ? 'gear', true, 'the older parts are still there');
reset role;

-- Blocking stops joining through each other's codes, both ways.
select pg_temp.act('c');
set local role authenticated;
insert into refs (name, id) values ('g2', public.create_fishing_group(gen_random_uuid(), 'Night Crew', 'AED', 'Carl'));
insert into refs (name, code) select 'c-code', code from public.create_fishing_group_invite(pg_temp.r('g2'));
select throws_ok($$ select public.block_group_member(pg_temp.r('g'), pg_temp.mid('Anas')) $$, 'P0002', null, 'outsiders cannot block through a group');
select throws_ok($$ select public.report_fishing_group(pg_temp.r('g'), 'abuse') $$, 'P0002', null, 'outsiders cannot report a group');
reset role;
select pg_temp.act('b');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'c-code'), 'Babu B');
select throws_ok($$ select public.block_group_member(pg_temp.r('g2'), pg_temp.mid('Babu B')) $$, '22023', null, 'nobody blocks themselves');
reset role;
select pg_temp.act('c');
set local role authenticated;
select lives_ok($$ select public.block_group_member(pg_temp.r('g2'), pg_temp.mid('Babu B')) $$, 'C blocks B');
reset role;
select pg_temp.act('b');
set local role authenticated;
select is((select count(*)::int from public.my_fishing_groups()), 2, 'shared groups stay as they are');
select public.leave_fishing_group(pg_temp.r('g2'));
select throws_ok($$ select public.join_fishing_group((select code from refs where name = 'c-code'), 'Babu') $$, 'P0002', 'invite not valid',
  'B cannot come back through C''s code, and is not told why');

-- Report and moderation.
select lives_ok($$ select public.report_fishing_group(pg_temp.r('g'), 'abuse', 'Rude name') $$, 'a member reports the group');
select throws_ok($$ select public.report_fishing_group(pg_temp.r('g'), 'boring') $$, '23514', null, 'with a known reason');
reset role;
select pg_temp.act('e1');
set local role authenticated;
select results_eq($$ select target_kind, body, open_reports from public.admin_moderation_queue('review reports') $$,
  $$ values ('group'::text, E'Dawn Crew\nFriday boat\nKings', 1) $$, 'moderators see the reported group''s text, not its members');
select lives_ok($$ select public.admin_moderate('group', pg_temp.r('g'), 'remove', 'abusive name') $$, 'a moderator removes it');
reset role;
select is((select count(*)::int from public.notifications), 0, 'no post-removal message is sent for a group');
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select public.get_fishing_group(pg_temp.r('g')) $$, 'P0002', null, 'a removed group is closed');
select results_eq($$ select name, state from public.my_fishing_groups() $$, $$ values ('', 'removed') $$, 'members see that it was removed');
reset role;
select pg_temp.act('e1');
set local role authenticated;
select public.admin_moderate('group', pg_temp.r('g'), 'restore', 'name was fixed');
reset role;

-- Account deletion: the admin's account goes, the group still adds up.
delete from auth.users where id = '00000000-0000-4000-b300-00000000000a';
select results_eq($$ select kind, name, role, state from public.fishing_group_members where group_id = pg_temp.r('g') order by kind $$,
  $$ values ('account', 'Babu', 'admin', 'active'), ('former', null, 'member', 'left') $$, 'a former member without a name; B takes over');
select is((select count(*)::int from public.group_trip_members where trip_id = pg_temp.r('t')), 2, 'the trip still has two people');
select is((select count(*)::int from public.fishing_group_invites where group_id = pg_temp.r('g')), 0, 'the deleted person''s codes are gone');
select is((select created_by from public.fishing_groups where id = pg_temp.r('g')), null, 'the group no longer points at them');
select pg_temp.act('e1');
set local role authenticated;
select lives_ok($$ select public.admin_moderate('group', pg_temp.r('g'), 'remove', 'still moderated') $$, 'a group without its creator can be moderated');
select public.admin_moderate('group', pg_temp.r('g'), 'restore', 'put it back');
select throws_ok($$ select public.admin_moderate('group', gen_random_uuid(), 'remove', 'missing group') $$, 'P0002', null, 'a missing group is refused');
reset role;
-- The last account: nothing personal is left behind.
delete from auth.users where id = '00000000-0000-4000-b300-00000000000b';
select is_empty($$ select 1 from public.fishing_groups where id = pg_temp.r('g') $$, 'the group goes with its last account');
select is_empty($$ select 1 from public.group_trips where id = pg_temp.r('t') $$, 'and so do its trips');
select is((select count(*)::int from public.fishing_group_members where group_id = pg_temp.r('g2')), 2, 'other groups are untouched');

select * from finish();
rollback;
