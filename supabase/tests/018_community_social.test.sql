-- S6-02/S6-03 social layer: comments, likes and follows on public posts;
-- blocks work both ways on feed, comments and actions; three reports hide
-- an item; tables stay closed and no user ids are exposed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(25);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'meera@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000d', 'joseph@example.test', 'authenticated', 'authenticated');
update public.profiles set display_name = 'Anu', visibility = 'public' where id = '00000000-0000-4000-a000-00000000000a';
update public.feature_flags set enabled = true where key = 'community.posts';

create function pg_temp.as_user(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

-- Anu posts a story; Rahul comments, likes and follows.
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('post', public.publish_story('Big tide tonight at Fort Kochi', 'IN-KL-EKM', 'en', 'sea'));
reset role;

select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
insert into refs values ('comment', public.add_comment((select id from refs where name = 'post'), 'Thanks, heading there'));
select lives_ok($$ select public.set_reaction((select id from refs where name = 'post'), true) $$, 'members like a post');
select lives_ok($$ select public.set_reaction((select id from refs where name = 'post'), true) $$, 'liking twice is harmless');
select lives_ok($$ select public.follow_author((select id from refs where name = 'post'), true) $$, 'members follow an author through a post');
select is((select likes from public.get_feed('en')), 1, 'the feed counts likes');
select is((select comments from public.get_feed('en')), 1, 'the feed counts comments');
select is((select liked from public.get_feed('en')), true, 'the feed shows my like');
select is((select following from public.get_feed('en')), true, 'the feed shows that I follow the author');
select is((select count(*)::int from public.get_feed('en', p_following => true)), 1, 'following filter keeps followed authors');
select is((select id from public.get_feed('en', p_post_id => (select id from refs where name = 'post'))),
  (select id from refs where name = 'post'), 'the feed returns a single post by id');
select throws_ok($$ select * from public.post_comments $$, '42501', null, 'comments table is closed');
select throws_ok($$ select * from public.follows $$, '42501', null, 'follows table is closed');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'get_comments%' and parameter_mode = 'OUT' and parameter_name in ('author_id', 'user_id')),
  'comments carry no author id');
reset role;

-- Guests read comments but cannot act.
select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select body from public.get_comments((select id from refs where name = 'post'))), 'Thanks, heading there', 'guests read comments');
select throws_ok($$ select public.add_comment((select id from refs where name = 'post'), 'hi') $$, '42501', null, 'guests cannot comment');
reset role;

-- Anu blocks Rahul through his comment: both sides lose each other.
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select lives_ok($$ select public.block_author('comment', (select id from refs where name = 'comment')) $$, 'block an author through a comment');
select is((select count(*)::int from public.get_comments((select id from refs where name = 'post'))), 0, 'blocker no longer sees the blocked member''s comments');
select is((select count(*)::int from public.my_blocks()), 1, 'blocker sees their block list');
select is((select display_name from public.my_blocks()), null, 'private profiles stay anonymous in the block list');
reset role;

select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.get_feed('en')), 0, 'the blocked member no longer sees the blocker''s posts');
select throws_ok($$ select public.add_comment((select id from refs where name = 'post'), 'hello?') $$, '42501', null,
  'the blocked member cannot comment on the blocker''s posts');
select throws_ok($$ select public.set_reaction((select id from refs where name = 'post'), true) $$, '42501', null,
  'the blocked member cannot like the blocker''s posts');
reset role;
select is((select count(*)::int from public.follows), 0, 'blocking ends follows both ways');

-- Three reports from different people hide a post.
select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'spam'); end $do$;
reset role;
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'spam');
              perform public.report_content('post', (select id from refs where name = 'post'), 'spam'); end $do$;
select is((select count(*)::int from public.get_feed('en')), 1, 'one person reporting twice counts once');
reset role;
select pg_temp.as_user('00000000-0000-4000-a000-00000000000d');
set local role authenticated;
do $do$ begin perform public.report_content('post', (select id from refs where name = 'post'), 'abuse', 'Rude'); end $do$;
select is((select count(*)::int from public.get_feed('en')), 0, 'three reports hide the post until review');
reset role;
select is((select count(*)::int from public.reports where state = 'open'), 3, 'reports are kept for moderators');

select * from finish();
rollback;
