-- S8-02..04 rehearsal event, end to end: an organiser drafts an event,
-- publishes it once the club is verified (ml + en titles), anglers
-- register and submit their own diary catches, integrity flags are set
-- (outside the window, logged after the end, same photo), organisers
-- review with reasons (never their own entry), results are published as a
-- snapshot after entries close, and public results show no private names,
-- spots, coordinates or bait.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(33);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'owner@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'organiser@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000a1', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000b1', 'rahul@example.test', 'authenticated', 'authenticated');
update public.profiles set display_name = 'Owner' where id = '00000000-0000-4000-a000-00000000000a';
update public.profiles set display_name = 'Organiser' where id = '00000000-0000-4000-a000-00000000000c';
update public.profiles set display_name = 'Anu', visibility = 'public' where id = '00000000-0000-4000-a000-0000000000a1';
update public.profiles set display_name = 'Rahul' where id = '00000000-0000-4000-a000-0000000000b1';

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated, anon;

-- A club with an owner and an organiser.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('club', public.apply_club('Vembanad Anglers', 'IN-KL-KTM'));
update refs set code = public.create_club_invite(id) where name = 'club';
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
do $do$ begin perform public.accept_club_invite((select code from refs where name = 'club')); end $do$;
reset role;

-- Draft, then publish.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('event', public.save_event((select id from refs where name = 'club'), null,
  '{"en": {"title": "Monsoon Karimeen Cup", "rules": "Photograph every fish on the measuring board."}}',
  'IN-KL-KTM', now() - interval '1 hour', now() + interval '1 hour', '{}', '{pearl-spot}', 'heaviest', 3, false,
  'Kochi Tackle House'));
select throws_ok($$ select public.set_event_state((select id from refs where name = 'event'), 'published') $$, '42501', null,
  'an unverified club cannot publish');
reset role;
update public.clubs set state = 'verified' where id = (select id from refs where name = 'club');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select throws_ok($$ select public.set_event_state((select id from refs where name = 'event'), 'published') $$, '23514', null,
  'publishing needs Malayalam and English titles');
do $do$ begin perform public.save_event((select id from refs where name = 'club'), (select id from refs where name = 'event'),
  '{"en": {"title": "Monsoon Karimeen Cup", "rules": "Photograph every fish on the measuring board."},
    "ml": {"title": "മൺസൂൺ കരിമീൻ കപ്പ്"}}',
  'IN-KL-KTM', now() - interval '1 hour', now() + interval '1 hour', '{}', '{pearl-spot}', 'heaviest', 3, false,
  'Kochi Tackle House'); end $do$;
select lives_ok($$ select public.set_event_state((select id from refs where name = 'event'), 'published') $$,
  'the organiser publishes the event');
select is((select sponsor_name from public.club_events((select id from refs where name = 'club'))), 'Kochi Tackle House',
  'the sponsor label is kept');
select throws_ok($$ select * from public.events $$, '42501', null, 'events table is closed');
select throws_ok($$ select * from public.event_entries $$, '42501', null, 'event entries table is closed');
select throws_ok($$ select * from public.event_results $$, '42501', null, 'event results table is closed');
reset role;

set local role anon;
select is((select count(*)::int from public.list_events('en')), 0, 'no public events while the flag is off');
reset role;
update public.feature_flags set enabled = true where key = 'clubs.events';
set local role anon;
select is((select title from public.list_events('ml')), 'മൺസൂൺ കരിമീൻ കപ്പ്', 'the event is listed in Malayalam');
select is((select title from public.list_events('hi')), 'Monsoon Karimeen Cup', 'missing languages fall back to English');
reset role;

-- Anu registers and enters a pearl spot.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000001', now() - interval '30 minutes', 'pearl-spot', null,
    2000, 300, 'backwater', 'prawn', 'Secret spot by the temple', false, 9.585, 76.522);
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000002', now() - interval '20 minutes', 'asian-seabass', null,
    3000, 600, 'backwater', null, null, false, null, null);
end $do$;
insert into refs (name, id) select 'a1', id from public.catches where client_uuid = 'a1a1a1a1-0000-4000-8000-000000000001';
insert into refs (name, id) select 'a2', id from public.catches where client_uuid = 'a1a1a1a1-0000-4000-8000-000000000002';
do $do$ begin perform * from public.register_catch_photo((select id from refs where name = 'a1'),
  'a1a1a1a1-0000-4000-8000-0000000000f1', 'image/jpeg', 1000, repeat('ab', 32)); end $do$;
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')) $$,
  '42501', null, 'anglers register before entering');
do $do$ begin perform public.register_event((select id from refs where name = 'event')); end $do$;
insert into refs (name, id) values ('ea', public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')));
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a2')) $$,
  '23514', null, 'only eligible species can enter');
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')) $$,
  '23505', null, 'a catch enters only once');
reset role;

-- Rahul enters a catch from before the start and one with Anu's photo.
select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')) $$,
  '42501', null, 'nobody can enter before registering');
do $do$ begin
  perform public.register_event((select id from refs where name = 'event'));
  perform * from public.save_catch('b1b1b1b1-0000-4000-8000-000000000001', now() - interval '2 hours', 'pearl-spot', null,
    1500, 250, 'canal', null, null, false, null, null);
  perform * from public.save_catch('b1b1b1b1-0000-4000-8000-000000000002', now() - interval '10 minutes', 'pearl-spot', null,
    1800, 280, 'canal', null, null, false, null, null);
end $do$;
insert into refs (name, id) select 'b1', id from public.catches where client_uuid = 'b1b1b1b1-0000-4000-8000-000000000001';
insert into refs (name, id) select 'b2', id from public.catches where client_uuid = 'b1b1b1b1-0000-4000-8000-000000000002';
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')) $$,
  'P0002', null, 'nobody can enter another angler''s catch');
do $do$ begin perform * from public.register_catch_photo((select id from refs where name = 'b2'),
  'b1b1b1b1-0000-4000-8000-0000000000f1', 'image/jpeg', 1000, repeat('ab', 32)); end $do$;
insert into refs (name, id) values ('eb1', public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'b1')));
insert into refs (name, id) values ('eb2', public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'b2')));
reset role;

-- The organiser enters too, logging the catch after the end.
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
do $do$ begin
  perform public.register_event((select id from refs where name = 'event'));
  perform * from public.save_catch('c1c1c1c1-0000-4000-8000-000000000001', now() - interval '15 minutes', 'pearl-spot', null,
    2500, 320, 'river', null, null, false, null, null);
end $do$;
insert into refs (name, id) select 'g1', id from public.catches where client_uuid = 'c1c1c1c1-0000-4000-8000-000000000001';
reset role;
update public.catches set created_at = now() + interval '2 hours' where id = (select id from refs where name = 'g1');
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
insert into refs (name, id) values ('eg', public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'g1')));
reset role;

select is((select array[flag_outside, flag_late_log, flag_duplicate] from public.event_entries where id = (select id from refs where name = 'eb1')),
  array[true, false, false], 'a catch from before the start is flagged outside the window');
select is((select flag_duplicate from public.event_entries where id = (select id from refs where name = 'eb2')), true,
  'a reused photo is flagged');
select is((select flag_duplicate from public.event_entries where id = (select id from refs where name = 'ea')), true,
  'the first entry with that photo is flagged too');
select is((select array[flag_outside, flag_late_log] from public.event_entries where id = (select id from refs where name = 'eg')),
  array[false, true], 'a catch logged after the end is flagged');

-- Review.
select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
select throws_ok($$ select * from public.event_review_queue((select id from refs where name = 'event')) $$, '42501', null,
  'entrants cannot open the review queue');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select throws_ok($$ select public.review_entry((select id from refs where name = 'eg'), 'accepted', null) $$, '42501', null,
  'organisers never review their own entry');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.event_review_queue((select id from refs where name = 'event'))), 4,
  'the organiser sees all four entries');
select throws_ok($$ select public.review_entry((select id from refs where name = 'eb1'), 'rejected', '') $$, '22023', null,
  'rejecting needs a reason');
do $do$ begin
  perform public.review_entry((select id from refs where name = 'eb1'), 'rejected', 'Caught before the start');
  perform public.review_entry((select id from refs where name = 'ea'), 'accepted', null);
  perform public.review_entry((select id from refs where name = 'eb2'), 'accepted', 'Photo shared by the boat, checked');
  perform public.review_entry((select id from refs where name = 'eg'), 'accepted', 'Logged late, weigh slip checked');
end $do$;
select is((select score from public.event_ranking_preview((select id from refs where name = 'event')) where rank = 1), 2500::numeric,
  'the preview ranks the heaviest fish first');
select throws_ok($$ select public.publish_results((select id from refs where name = 'event')) $$, '55000', null,
  'results wait until entries close');
reset role;

-- Time passes: the event ended two days ago.
update public.events set starts_at = starts_at - interval '2 days', ends_at = ends_at - interval '2 days'
 where id = (select id from refs where name = 'event');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.publish_results((select id from refs where name = 'event')), 3, 'results are published for three anglers');
select throws_ok($$ select public.set_event_state((select id from refs where name = 'event'), 'cancelled') $$, '55000', null,
  'events with results cannot be cancelled');
reset role;

set local role anon;
select is((select array_agg(score order by rank) from public.event_results((select id from refs where name = 'event'))),
  array[2500, 2000, 1800]::numeric[], 'results rank by heaviest accepted fish');
select is((select array_agg(coalesce(display_name, '-') order by rank) from public.event_results((select id from refs where name = 'event'))),
  array['-', 'Anu', '-'], 'private profiles show no name in public results');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
select is((select review_reason from public.my_entries((select id from refs where name = 'event'), 'en') where review_state = 'rejected'),
  'Caught before the start', 'anglers see why an entry was rejected');
select throws_ok($$ select public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'b2')) $$,
  'P0002', null, 'entries close once results are out');
reset role;

-- No spot, coordinates or bait in any shared view.
select ok(pg_get_function_result('public.event_review_queue(uuid)'::regprocedure) !~ '\m(lat|lng|private_point|spot_id|bait|story)\M',
  'the review queue has no location or bait');
select ok(pg_get_function_result('public.event_results(uuid)'::regprocedure) !~ '\m(lat|lng|private_point|spot_id|bait|story|user_id)\M',
  'public results have no location, bait or user ids');

select * from finish();
rollback;
