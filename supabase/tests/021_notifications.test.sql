-- S6-06 notifications: comments, likes (folded) and follows notify the
-- post author; never yourself; opted-out categories are not written;
-- moderation removals notify the author; members read and mark only their
-- own inbox; tables stay closed and carry no actor ids.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(17);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'meera@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000e1', 'mod1@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000e1', 'moderator', 'test moderator one');
update public.feature_flags set enabled = true where key = 'community.posts';

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

-- Anu posts and comments on her own post: no notification to herself.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('post', public.publish_story('Prawns are biting at Vypin', 'IN-KL-EKM', 'en', 'backwater'));
do $do$ begin perform public.add_comment((select id from refs where name = 'post'), 'Come early'); end $do$;
select is(public.unread_notifications(), 0, 'no notification for your own comment');
reset role;

-- Rahul and Meera like; Rahul comments and follows.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin
  perform public.set_reaction((select id from refs where name = 'post'), true);
  perform public.add_comment((select id from refs where name = 'post'), 'Thanks!');
  perform public.follow_author((select id from refs where name = 'post'), true);
end $do$;
select is(public.unread_notifications(), 0, 'actors get no notification');
select throws_ok($$ select * from public.notifications $$, '42501', null, 'notifications table is closed');
select throws_ok($$ select * from public.notification_prefs $$, '42501', null, 'preferences table is closed');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
do $do$ begin perform public.set_reaction((select id from refs where name = 'post'), true); end $do$;
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.unread_notifications(), 3, 'comment, follow and one folded like');
select is((select count from public.my_notifications() where kind = 'like'), 2, 'two likes fold into one notification');
select is((select post_id from public.my_notifications() where kind = 'comment'), (select id from refs where name = 'post'),
  'the comment notification points at the post');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'my_notifications%' and parameter_mode = 'OUT'
     and parameter_name in ('actor_id', 'user_id', 'author_id')),
  'notifications carry no user ids');
select is(public.mark_notifications_read(array[(select id from public.my_notifications() where kind = 'follow')]), 1,
  'mark one as read');
select is(public.unread_notifications(), 2, 'one fewer unread');
select is(public.mark_notifications_read(), 2, 'mark all as read');

-- Opting out of social stops new social notifications.
select lives_ok($$ select public.set_notification_pref('social', false) $$, 'opt out of social');
select is((select enabled from public.my_notification_prefs() where category = 'social'), false, 'the switch is saved');
select throws_ok($$ select public.set_notification_pref('marketing', false) $$, '22023', null, 'unknown categories are refused');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin perform public.add_comment((select id from refs where name = 'post'), 'One more thing'); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.unread_notifications(), 0, 'opted-out categories are not written');
reset role;

-- A moderator removal still reaches the author (moderation is on).
select pg_temp.claims('00000000-0000-4000-a000-0000000000e1', 'aal2');
set local role authenticated;
do $do$ begin perform public.admin_moderate('post', (select id from refs where name = 'post'), 'remove', 'Test removal reason'); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select kind from public.my_notifications() where read = false), 'removed', 'the author hears about the removal');
reset role;

-- Rahul sees none of Anu's notifications.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.my_notifications()), 0, 'members see only their own inbox');
reset role;

select * from finish();
rollback;
