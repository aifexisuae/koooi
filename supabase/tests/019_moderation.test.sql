-- S6-04 moderation: reported or hidden items reach a moderator queue
-- (moderator role + MFA + reason); remove and restore close reports and
-- are audited; the author sees removals and appeals once; a different
-- moderator decides the appeal; tables stay closed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(22);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'meera@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000d', 'joseph@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000e1', 'mod1@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000e2', 'mod2@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000e1', 'moderator', 'test moderator one'),
  ('00000000-0000-4000-a000-0000000000e2', 'moderator', 'test moderator two');
update public.feature_flags set enabled = true where key = 'community.posts';

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

-- Anu posts; three members report it, which hides it.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('post', public.publish_story('Selling cheap nets, message me', 'IN-KL-EKM', 'en', 'sea'));
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'spam'); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'spam'); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000d');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'abuse'); end $do$;
reset role;

-- Anglers and moderators without MFA cannot see the queue.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_moderation_queue() $$, '42501', null, 'anglers cannot open the moderation queue');
select throws_ok($$ select * from public.moderation_actions $$, '42501', null, 'moderation actions table is closed');
select throws_ok($$ select * from public.appeals $$, '42501', null, 'appeals table is closed');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000e1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_moderation_queue() $$, '42501', null, 'moderators need MFA');
reset role;

-- Moderator one sees the hidden post with its reasons and removes it.
select pg_temp.claims('00000000-0000-4000-a000-0000000000e1', 'aal2');
set local role authenticated;
select is((select open_reports from public.admin_moderation_queue() where target_id = (select id from refs where name = 'post')),
  3, 'the queue counts open reports');
select is((select moderation_state from public.admin_moderation_queue() where target_id = (select id from refs where name = 'post')),
  'hidden', 'the queue shows the item is hidden');
select is((select reasons from public.admin_moderation_queue() where target_id = (select id from refs where name = 'post')),
  array['abuse', 'spam'], 'the queue lists report reasons');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'admin_moderation_queue%' and parameter_mode = 'OUT'
     and parameter_name in ('reporter_id', 'author_id', 'user_id')),
  'the queue exposes no user ids');
select throws_ok($$ select public.admin_moderate('post', (select id from refs where name = 'post'), 'remove', 'spam') $$,
  '22023', null, 'a decision needs a reason');
insert into refs values ('removal', public.admin_moderate('post', (select id from refs where name = 'post'), 'remove', 'Selling is not allowed in the feed'));
select is((select count(*)::int from public.admin_moderation_queue() where target_id = (select id from refs where name = 'post')),
  0, 'a decided item leaves the queue');
reset role;
select is((select moderation_state from public.posts where id = (select id from refs where name = 'post')), 'removed', 'the post is removed');
select is((select count(*)::int from public.reports where target_id = (select id from refs where name = 'post') and state = 'actioned'),
  3, 'its reports close as actioned');
select is((select count(*)::int from private.audit_log where action = 'moderation.remove'), 1, 'the removal is audited');

-- Anu sees the removal and appeals once.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select reason from public.my_moderation_notices()), 'Selling is not allowed in the feed', 'the author sees the removal reason');
select is((select can_appeal from public.my_moderation_notices()), true, 'the author can appeal');
select lives_ok($$ select public.appeal_moderation((select id from refs where name = 'removal'), 'I was giving them away, not selling.') $$,
  'the author appeals');
select throws_ok($$ select public.appeal_moderation((select id from refs where name = 'removal'), 'Please look again at this one.') $$,
  'P0002', null, 'only one appeal per removal');
reset role;

-- Others cannot appeal Anu's removal.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.my_moderation_notices()), 0, 'members see only their own removals');
reset role;

-- The remover cannot decide the appeal; a second moderator overturns it.
select pg_temp.claims('00000000-0000-4000-a000-0000000000e1', 'aal2');
set local role authenticated;
select is((select can_decide from public.admin_appeal_queue()), false, 'the queue marks the remover as unable to decide');
select throws_ok($$ select public.admin_decide_appeal((select appeal_id from public.admin_appeal_queue()), 'uphold', 'I stand by it') $$,
  '42501', null, 'the remover cannot decide the appeal');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000e2', 'aal2');
set local role authenticated;
select lives_ok($$ select public.admin_decide_appeal((select appeal_id from public.admin_appeal_queue()), 'overturn', 'Free giveaway is fine') $$,
  'a second moderator overturns the removal');
reset role;
select is((select moderation_state from public.posts where id = (select id from refs where name = 'post')), 'visible',
  'overturning restores the post');

select * from finish();
rollback;
