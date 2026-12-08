-- S6-01 community posts: off by default; authors publish their own catches
-- (public snapshot only) and stories; feeds filter by district, water and
-- species; private profiles stay anonymous; deleted, hidden or flag-off
-- posts vanish; tables and the photo bucket stay closed to clients.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(20);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');
update public.profiles set display_name = 'Anu', visibility = 'public' where id = '00000000-0000-4000-a000-00000000000a';
update public.profiles set display_name = 'Rahul' where id = '00000000-0000-4000-a000-00000000000b';

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

select is((select enabled from public.feature_flags where key = 'community.posts'), false, 'community is off by default');

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
  450, 240, 'canal', 'prawn', 'Secret canal behind the temple', true, 9.585, 76.522); end $do$;
insert into refs select 'catch', id from public.catches;
select throws_ok($$ select public.publish_catch((select id from refs where name = 'catch')) $$, '55000', null,
  'nothing publishes while the flag is off');
reset role;

update public.feature_flags set enabled = true where key = 'community.posts';

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('post', public.publish_catch((select id from refs where name = 'catch'), 'Morning luck', 'en'));
select is(public.publish_catch((select id from refs where name = 'catch')), (select id from refs where name = 'post'),
  'publishing the same catch again returns the same post');
select throws_ok($$ select * from public.posts $$, '42501', null, 'posts table is closed to clients');
select throws_ok($$ insert into public.post_photos (post_id, object_path) values ((select id from refs where name = 'post'), 'x') $$,
  '42501', null, 'photos cannot be written directly');
select throws_ok($$ select public.attach_post_photo((select id from refs where name = 'post'), 'x/y.jpg', 10, 10) $$,
  '42501', null, 'only the server attaches photos');
reset role;

-- Rahul cannot publish Anu's catch; he posts a story.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select throws_ok($$ select public.publish_catch((select id from refs where name = 'catch')) $$, 'P0002', null,
  'cannot publish someone else''s catch');
select throws_ok($$ select public.publish_story('Water is clear today', 'IN-KL') $$, '22023', null,
  'stories need a district, not a state');
insert into refs values ('story', public.publish_story('Water is clear at Vembanad today', 'IN-KL-ALP', 'en', 'backwater'));
select throws_ok($$ select public.delete_post((select id from refs where name = 'post')) $$, 'P0002', null,
  'cannot delete someone else''s post');
reset role;

-- A guest reads the feeds.
select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select count(*)::int from public.get_feed('en')), 2, 'guest sees both posts');
select is((select district_name from public.get_feed('en', 'IN-KL-KTM')), 'Kottayam', 'catch post shows its district');
select is((select count(*)::int from public.get_feed('en', 'IN-KL-ALP')), 1, 'district filter works');
select is((select count(*)::int from public.get_feed('en', null, 'canal')), 1, 'water filter works');
select is((select species_name from public.get_feed('en', null, null, 'pearl-spot')), 'Pearl spot', 'species filter works');
select is((select array_agg(author_name order by author_name) from public.get_feed('en')), array['Anu', null],
  'private profiles stay anonymous');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'get_feed%' and parameter_mode = 'OUT'
     and parameter_name in ('author_id', 'catch_id', 'lat', 'lng', 'spot', 'bait', 'notes', 'caught_at')),
  'the feed carries no author id, catch id, coordinates, spot, bait, notes or time');
select is((select body from public.get_feed('en', 'IN-KL-KTM')), 'Morning luck', 'the caption is public, the diary story is not');
reset role;

-- Hidden, deleted and flag off.
update public.posts set moderation_state = 'hidden' where id = (select id from refs where name = 'story');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.get_feed('en')), 1, 'hidden posts leave the feed');
do $do$ begin perform public.delete_post((select id from refs where name = 'post')); end $do$;
select is((select count(*)::int from public.get_feed('en')), 0, 'deleted posts leave the feed');
reset role;
update public.posts set deleted_at = null, moderation_state = 'visible';
update public.feature_flags set enabled = false where key = 'community.posts';
set local role anon;
select is((select count(*)::int from public.get_feed('en')), 0, 'switching the flag off hides every post');
reset role;

select * from finish();
rollback;
