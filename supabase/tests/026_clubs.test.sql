-- S8-01 clubs: members apply (pending), admins verify with MFA and a
-- reason (audited); owners invite organisers with single-use codes; club
-- A's people cannot read or change club B; a club always keeps an owner;
-- anglers join verified clubs only while clubs.events is on.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(27);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'organiser-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000d', 'angler@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000f1', 'admin@example.test', 'authenticated', 'authenticated');
update public.profiles set display_name = 'Owner A' where id = '00000000-0000-4000-a000-00000000000a';
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000f1', 'admin', 'test admin');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated, anon;

select is((select enabled from public.feature_flags where key = 'clubs.events'), false, 'clubs are off by default');

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('a', public.apply_club('Vembanad Anglers', 'IN-KL-KTM', 'Weekend backwater club',
  'secretary on WhatsApp', 'Registered society'));
select is((select state from public.my_clubs()), 'pending', 'a new club is pending');
select is((select role from public.my_clubs()), 'owner', 'the applicant is its owner');
select throws_ok($$ select public.apply_club('Nowhere Club', 'IN-KL') $$, '22023', null, 'clubs need a district');
select throws_ok($$ select * from public.clubs $$, '42501', null, 'clubs table is closed');
select throws_ok($$ select * from public.club_members $$, '42501', null, 'club members table is closed');
select throws_ok($$ select * from public.club_invites $$, '42501', null, 'club invites table is closed');
update refs set code = public.create_club_invite(id) where name = 'a';
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
insert into refs (name, id) values ('b', public.apply_club('Periyar River Casters', 'IN-KL-EKM'));
select throws_ok($$ select * from public.club_details((select id from refs where name = 'a')) $$, '42501', null,
  'another club''s owner cannot read it');
select throws_ok($$ select public.update_club((select id from refs where name = 'a'), 'Taken over', 'IN-KL-KTM', null, null) $$,
  '42501', null, 'another club''s owner cannot edit it');
select throws_ok($$ select * from public.club_member_list((select id from refs where name = 'a')) $$, '42501', null,
  'another club''s owner cannot list its members');
select throws_ok($$ select public.create_club_invite((select id from refs where name = 'a')) $$, '42501', null,
  'another club''s owner cannot invite organisers');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select is(public.accept_club_invite(lower((select code from refs where name = 'a'))), (select id from refs where name = 'a'),
  'the invite code joins the club (case-insensitive)');
select is((select role from public.my_clubs()), 'organiser', 'joined as organiser');
select is((select count(*)::int from public.club_member_list((select id from refs where name = 'a'))), 2,
  'organisers see the member list');
select throws_ok($$ select public.create_club_invite((select id from refs where name = 'a')) $$, '42501', null,
  'organisers cannot invite organisers');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000d');
set local role authenticated;
select throws_ok($$ select public.accept_club_invite((select code from refs where name = 'a')) $$, 'P0002', null,
  'an invite code works only once');
select throws_ok($$ select public.join_club('no-such-club') $$, 'P0002', null,
  'unknown clubs cannot be joined');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select throws_ok($$ select public.set_club_member((select id from refs where name = 'a'),
  '00000000-0000-4000-a000-00000000000a', null) $$, '23514', null, 'the last owner cannot leave');
reset role;

-- Admin verification needs MFA and a reason, and is audited.
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_club_queue() $$, '42501', null, 'verification needs MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_club_queue() $$, '42501', null, 'club owners cannot open the queue');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.admin_club_queue()), 2, 'admin sees both pending clubs');
do $do$ begin perform public.admin_set_club_state((select id from refs where name = 'a'), 'verified', 'society papers checked'); end $do$;
reset role;
select is((select count(*)::int from private.audit_log where action = 'club.verified'), 1, 'verification is audited');

-- Directory and joining: verified clubs only, flag on.
set local role anon;
select is((select count(*)::int from public.list_clubs('en')), 0, 'directory is empty while the flag is off');
reset role;
update public.feature_flags set enabled = true where key = 'clubs.events';
set local role anon;
select is((select name from public.list_clubs('en')), 'Vembanad Anglers', 'only the verified club is listed');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000d');
set local role authenticated;
select is(public.join_club((select c.slug from public.list_clubs('en') c)), (select id from refs where name = 'a'),
  'an angler joins a verified club');
select throws_ok($$ select * from public.club_member_list((select id from refs where name = 'a')) $$, '42501', null,
  'plain members cannot list members');
reset role;

-- Renaming a verified club sends it back to review.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.update_club((select id from refs where name = 'a'), 'Vembanad Angling Society', 'IN-KL-KTM', null, null); end $do$;
select is((select state from public.my_clubs()), 'pending', 'a renamed club goes back to review');
reset role;

select * from finish();
rollback;
