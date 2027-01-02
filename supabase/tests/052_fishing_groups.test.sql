-- G1-01 private groups: invite only, closed tables, codes stored as hashes,
-- friends added by name who claim their place, a group always keeps an admin,
-- and outsiders, leavers and removed members get nothing.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(50);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-b100-00000000000a', 'a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b100-00000000000b', 'b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b100-00000000000c', 'c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-b100-00000000000d', 'd@example.test', 'authenticated', 'authenticated');

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-4000-b100-00000000000' || p_who, 'role', 'authenticated')::text, true);
$$;
create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update, delete on refs to authenticated, anon;
create function pg_temp.r(p_name text) returns uuid language sql as $$ select id from refs where name = p_name $$;
create function pg_temp.c(p_name text) returns text language sql as $$ select code from refs where name = p_name $$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.fishing_group_members where group_id = (select id from refs where name = 'g') and name = p_name $$;
grant execute on function pg_temp.r(text) to authenticated, anon;
grant execute on function pg_temp.c(text) to authenticated, anon;
grant execute on function pg_temp.mid(text) to authenticated, anon;

-- Off by default.
select is((select enabled from public.feature_flags where key = 'groups.private'), false, 'groups are off by default');
select pg_temp.act('a');
set local role authenticated;
select throws_ok($$ select public.create_fishing_group(gen_random_uuid(), 'Dawn Crew', 'AED', 'Anas') $$, '55000', null,
  'no group while the flag is off');
reset role;
update public.feature_flags set enabled = true where key = 'groups.private';

select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select public.create_fishing_group(gen_random_uuid(), 'Dawn Crew', 'AED', 'Anas') $$, '42501', null, 'guests cannot create');
select throws_ok($$ select * from public.my_fishing_groups() $$, '42501', null, 'guests cannot list');
reset role;

select pg_temp.act('a');
set local role authenticated;
insert into refs (name, id) values ('g', public.create_fishing_group('00000000-0000-4000-b100-0000000000f1', ' Dawn Crew ', 'aed', 'Anas', 'Fridays'));
select is(public.create_fishing_group('00000000-0000-4000-b100-0000000000f1', 'Dawn Crew', 'AED', 'Anas'), pg_temp.r('g'),
  'a retry returns the same group');
select results_eq($$ select name, currency, state, role, members from public.my_fishing_groups() $$,
  $$ values ('Dawn Crew', 'AED', 'active', 'admin', 1) $$, 'the creator is its admin');
select throws_ok($$ select public.create_fishing_group(gen_random_uuid(), 'X', 'AED', 'Anas') $$, '23514', null, 'too short a name');
select throws_ok($$ select public.create_fishing_group(gen_random_uuid(), 'Crew', 'dirham', 'Anas') $$, '23514', null, 'currency needs a code');
select throws_ok($$ select public.create_fishing_group(gen_random_uuid(), 'Crew', 'AED', ' ') $$, '22023', null, 'my name is needed');
select throws_ok($$ select * from public.fishing_groups $$, '42501', null, 'groups table is closed');
select throws_ok($$ select * from public.fishing_group_members $$, '42501', null, 'members table is closed');
select throws_ok($$ select * from public.fishing_group_invites $$, '42501', null, 'invites table is closed');
select ok(public.add_named_group_member(pg_temp.r('g'), 'Babu') is not null, 'a friend is added by name');
select throws_ok($$ select public.add_named_group_member(pg_temp.r('g'), 'babu') $$, '23505', null, 'names stay distinct');
insert into refs (name, code) select 'open', code from public.create_fishing_group_invite(pg_temp.r('g'));
insert into refs (name, code) select 'babu', code from public.create_fishing_group_invite(pg_temp.r('g'), pg_temp.mid('Babu'));
reset role;
select is((select count(*)::int from public.fishing_group_invites where octet_length(code_hash) = 32
             and code_hash <> convert_to(pg_temp.c('open'), 'utf8')), 2, 'only a hash of each code is stored');

-- An outsider learns nothing and changes nothing.
select pg_temp.act('d');
set local role authenticated;
select is_empty($$ select * from public.my_fishing_groups() $$, 'an outsider lists nothing');
select throws_ok($$ select public.get_fishing_group(pg_temp.r('g')) $$, 'P0002', 'group not found', 'an outsider cannot read it');
select throws_ok($$ select public.get_fishing_group(gen_random_uuid()) $$, 'P0002', 'group not found', 'the same answer as a missing group');
select throws_ok($$ select public.update_fishing_group(pg_temp.r('g'), 'Mine', 'AED') $$, 'P0002', null, 'an outsider cannot rename it');
select throws_ok($$ select public.add_named_group_member(pg_temp.r('g'), 'Spy') $$, 'P0002', null, 'an outsider cannot add people');
select throws_ok($$ select * from public.create_fishing_group_invite(pg_temp.r('g')) $$, 'P0002', null, 'an outsider cannot invite');
select throws_ok($$ select public.remove_group_member(pg_temp.r('g'), pg_temp.mid('Babu')) $$, 'P0002', null, 'an outsider cannot remove people');
select throws_ok($$ select public.leave_fishing_group(pg_temp.r('g')) $$, 'P0002', null, 'an outsider has nothing to leave');
select throws_ok($$ select public.join_fishing_group('AAAAAAAAAA', 'Dan') $$, 'P0002', 'invite not valid', 'a guessed code fails');
reset role;

-- B claims Babu's place; C joins with the general code.
select pg_temp.act('b');
set local role authenticated;
select results_eq($$ select group_name, members, place_name, already_member from public.preview_fishing_group_invite(lower(pg_temp.c('babu'))) $$,
  $$ values ('Dawn Crew', 2, 'Babu', false) $$, 'the preview names the group and the place');
select is(public.join_fishing_group(pg_temp.c('babu'), 'Babu K'), pg_temp.r('g'), 'B claims the place');
reset role;
select is((select count(*)::int from public.fishing_group_members where group_id = pg_temp.r('g')), 2, 'claiming adds no second person');
select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select public.join_fishing_group(pg_temp.c('babu'), 'Carl') $$, 'P0002', null, 'a personal code works once');
select is(public.join_fishing_group(pg_temp.c('open'), 'Carl'), pg_temp.r('g'), 'C joins with the general code');
select is(public.join_fishing_group(pg_temp.c('open'), 'Carl'), pg_temp.r('g'), 'joining again changes nothing');
-- C is a plain member.
select throws_ok($$ select public.update_fishing_group(pg_temp.r('g'), 'Mine', 'AED') $$, '42501', null, 'a member cannot rename the group');
select throws_ok($$ select public.remove_group_member(pg_temp.r('g'), pg_temp.mid('Babu K')) $$, '42501', null, 'a member cannot remove people');
select throws_ok($$ select public.set_group_member_role(pg_temp.r('g'), pg_temp.mid('Carl'), 'admin') $$, '42501', null, 'a member cannot promote themselves');
select throws_ok($$ select public.rename_group_member(pg_temp.r('g'), pg_temp.mid('Babu K'), 'Silly') $$, '42501', null, 'a member cannot rename others');
select lives_ok($$ select public.rename_group_member(pg_temp.r('g'), pg_temp.mid('Carl'), 'Carlo') $$, 'a member renames themselves');
insert into refs (name, code) select 'from-c', code from public.create_fishing_group_invite(pg_temp.r('g'));
reset role;

-- Removal: no access, own codes revoked, general codes do not bring them back.
select pg_temp.act('a');
set local role authenticated;
select throws_ok($$ select public.set_group_member_role(pg_temp.r('g'), pg_temp.mid('Anas'), 'member') $$, '23514', null, 'the last admin stays admin');
select throws_ok($$ select public.remove_group_member(pg_temp.r('g'), pg_temp.mid('Anas')) $$, '22023', null, 'admins leave, they do not remove themselves');
select lives_ok($$ select public.remove_group_member(pg_temp.r('g'), pg_temp.mid('Carlo')) $$, 'an admin removes C');
reset role;
select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select public.get_fishing_group(pg_temp.r('g')) $$, 'P0002', null, 'a removed member cannot read the group');
select throws_ok($$ select public.join_fishing_group(pg_temp.c('open'), 'Carl') $$, '42501', null, 'a general code does not bring them back');
reset role;
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.join_fishing_group(pg_temp.c('from-c'), 'Dan') $$, 'P0002', null, 'their codes stopped working');
reset role;
select pg_temp.act('a');
set local role authenticated;
insert into refs (name, code) select 'carl', code from public.create_fishing_group_invite(pg_temp.r('g'), pg_temp.mid('Carlo'));
reset role;
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.join_fishing_group(pg_temp.c('carl'), 'Dan') $$, 'P0002', null, 'somebody else cannot use C''s personal code');
reset role;
select pg_temp.act('c');
set local role authenticated;
select is(public.join_fishing_group(pg_temp.c('carl'), 'Carl'), pg_temp.r('g'), 'C returns with a personal code');
reset role;

-- Expired codes.
update public.fishing_group_invites set expires_at = now() where code_hash = private.code_hash(pg_temp.c('open'));
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select * from public.preview_fishing_group_invite(pg_temp.c('open')) $$, 'P0002', null, 'an expired code is dead');
reset role;

-- Archive, then leaving: the longest standing member takes over (joined
-- times are all equal inside one test transaction, so set B's earlier).
update public.fishing_group_members set joined_at = now() - interval '1 day' where id = pg_temp.mid('Babu K');
select pg_temp.act('a');
set local role authenticated;
select lives_ok($$ select public.set_fishing_group_archived(pg_temp.r('g'), true) $$, 'an admin archives the group');
select throws_ok($$ select public.add_named_group_member(pg_temp.r('g'), 'Late') $$, '55000', null, 'an archived group cannot change');
select is(public.get_fishing_group(pg_temp.r('g')) ->> 'state', 'archived', 'but it can be read');
select public.set_fishing_group_archived(pg_temp.r('g'), false);
select public.leave_fishing_group(pg_temp.r('g'));
reset role;
select is((select name from public.fishing_group_members where group_id = pg_temp.r('g') and role = 'admin'), 'Babu K',
  'the longest standing member becomes admin');
select pg_temp.act('b');
set local role authenticated;
select public.leave_fishing_group(pg_temp.r('g'));
reset role;
select pg_temp.act('c');
set local role authenticated;
select public.leave_fishing_group(pg_temp.r('g'));
reset role;
select is((select state from public.fishing_groups where id = pg_temp.r('g')), 'archived', 'an empty group is archived');
select is((select count(*)::int from public.fishing_group_members where group_id = pg_temp.r('g') and state = 'left'), 3, 'its history stays');

select * from finish();
rollback;
