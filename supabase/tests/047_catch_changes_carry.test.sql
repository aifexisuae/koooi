-- Catch edits and deletions reach the community post and open event entries
-- made from the catch; other catches' copies, withdrawn and rejected entries
-- and published results are left alone.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(26);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'owner@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000a1', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000b1', 'rahul@example.test', 'authenticated', 'authenticated');
update public.feature_flags set enabled = true where key in ('community.posts', 'clubs.events');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;
create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert on refs to authenticated, anon;
create function pg_temp.ref(p text) returns uuid language sql as $$ select id from refs where name = p $$;
grant execute on function pg_temp.ref(text) to authenticated, anon;

-- An event for pearl spot in the backwaters, heaviest fish wins.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('club', public.apply_club('Vembanad Anglers', 'IN-KL-KTM'));
reset role;
update public.clubs set state = 'verified' where id = pg_temp.ref('club');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('event', public.save_event(pg_temp.ref('club'), null,
  '{"en": {"title": "Karimeen Cup"}, "ml": {"title": "കരിമീൻ കപ്പ്"}}', 'IN-KL-KTM',
  now() - interval '3 hours', now() + interval '1 hour', '{backwater}', '{pearl-spot}', 'heaviest', 5, false, null));
do $do$ begin perform public.set_event_state(pg_temp.ref('event'), 'published'); end $do$;
reset role;

-- Anu: four entries, one also posted. Rahul: one entry, also posted.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin
  perform public.register_event(pg_temp.ref('event'));
  for i in 1..4 loop
    perform * from public.save_catch(('a1a1a1a1-0000-4000-8000-00000000000' || i)::uuid, now() - interval '30 minutes',
      'pearl-spot', null, 1000 + i, 300, 'backwater', 'prawn', null, false, 9.585, 76.522);
  end loop;
end $do$;
insert into refs select 'c' || right(client_uuid::text, 1), id from public.catches;
insert into refs select 'e' || n, public.submit_entry(pg_temp.ref('event'), pg_temp.ref('c' || n)) from generate_series(1, 4) n;
insert into refs values ('post', public.publish_catch(pg_temp.ref('c1'), 'Morning luck', 'en'));
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
do $do$ begin
  perform public.register_event(pg_temp.ref('event'));
  perform * from public.save_catch('b1b1b1b1-0000-4000-8000-000000000001', now() - interval '20 minutes',
    'pearl-spot', null, 700, 250, 'backwater', null, null, false, 9.585, 76.522);
end $do$;
insert into refs select 'cb', id from public.catches;
insert into refs values ('eb', public.submit_entry(pg_temp.ref('event'), pg_temp.ref('cb')));
insert into refs values ('postb', public.publish_catch(pg_temp.ref('cb'), null, 'en'));
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin
  perform public.review_entry(pg_temp.ref('e1'), 'accepted', 'Weigh slip checked');
  perform public.review_entry(pg_temp.ref('e2'), 'accepted', null);
  perform public.review_entry(pg_temp.ref('e3'), 'rejected', 'The photo is not clear');
end $do$;
reset role;

-- A change nobody else sees changes nothing.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000001', now() - interval '30 minutes',
  'pearl-spot', null, 1001, 300, 'backwater', 'squid', 'New note', false, 9.585, 76.522); end $do$;
reset role;
select is((select review_state || coalesce(edited_at::text, '') from public.event_entries where id = pg_temp.ref('e1')), 'accepted',
  'changing the bait or note leaves the review alone');

-- An edit to the weight, released and place.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000001', now() - interval '30 minutes',
  'pearl-spot', null, 1500, 310, 'backwater', 'squid', 'New note', true, 9.4981, 76.3388); end $do$;
select is((select array[weight_g, length_mm] from public.get_feed('en') where id = pg_temp.ref('post')), array[1500, 310],
  'the post shows the corrected size');
select is((select released from public.get_feed('en') where id = pg_temp.ref('post')), true, 'the post shows it was released');
select is((select district_code from public.get_feed('en') where id = pg_temp.ref('post')), 'IN-KL-ALP',
  'the post follows the catch to its new district');
select is((select body from public.get_feed('en') where id = pg_temp.ref('post')), 'Morning luck', 'the caption stays');
select is((select review_state from public.my_entries(pg_temp.ref('event'), 'en') where id = pg_temp.ref('e1')), 'pending',
  'an accepted entry goes back to the organiser');
reset role;
select is((select weight_g from public.get_feed('en') where id = pg_temp.ref('postb')), 700, 'other posts are untouched');
select is((select edited_at from public.event_entries where id = pg_temp.ref('eb')), null, 'other entries are untouched');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select weight_g from public.event_review_queue(pg_temp.ref('event')) where id = pg_temp.ref('e1')), 1500,
  'the organiser sees the corrected weight');
select isnt((select edited_at from public.event_review_queue(pg_temp.ref('event')) where id = pg_temp.ref('e1')), null,
  'the organiser sees that it was edited');
reset role;

-- A time moved out of the event is flagged; a rejected entry stays rejected.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000001', now() - interval '5 hours',
    'pearl-spot', null, 1500, 310, 'backwater', null, null, true, 9.4981, 76.3388);
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000003', now() - interval '30 minutes',
    'pearl-spot', null, 9000, 300, 'backwater', null, null, false, 9.585, 76.522);
  -- No weight any more, and another water.
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000004', now() - interval '30 minutes',
    'pearl-spot', null, null, 300, 'backwater', null, null, false, 9.585, 76.522);
end $do$;
reset role;
select is((select flag_outside from public.event_entries where id = pg_temp.ref('e1')), true, 'a time outside the event is flagged');
select is((select review_state || ' ' || review_reason from public.event_entries where id = pg_temp.ref('e3')),
  'rejected The photo is not clear', 'an edit does not undo a rejection');

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select throws_ok($$ select public.review_entry(pg_temp.ref('e4'), 'accepted', null) $$, '23514', null,
  'an entry edited out of the rules cannot be accepted');
select lives_ok($$ select public.review_entry(pg_temp.ref('e4'), 'rejected', 'No weight any more') $$,
  'it can be rejected with a reason');
select lives_ok($$ select public.review_entry(pg_temp.ref('e1'), 'accepted', 'Time corrected, checked') $$,
  'an edited entry that still qualifies can be accepted');
reset role;

-- Deleting.
select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
do $do$ begin perform public.delete_catch(pg_temp.ref('c1')); end $do$;
select is((select count(*)::int from public.get_feed('en')), 2, 'nobody can take another angler''s post down this way');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin
  perform public.delete_catch(pg_temp.ref('c1'));
  perform public.delete_catch(pg_temp.ref('c3'));
end $do$;
reset role;
set local role anon;
select is((select array_agg(id) from public.get_feed('en')), array[pg_temp.ref('postb')], 'a deleted catch leaves the feed');
reset role;
select is((select review_state from public.event_entries where id = pg_temp.ref('e1')), 'withdrawn', 'its entry is withdrawn');
select is((select review_state from public.event_entries where id = pg_temp.ref('e3')), 'rejected', 'a rejected entry stays rejected');

-- Saving the catch again brings back the diary row only.
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000001', now() - interval '30 minutes',
  'pearl-spot', null, 1600, 310, 'backwater', null, null, true, 9.4981, 76.3388); end $do$;
select is((select count(*)::int from public.get_feed('en')), 1, 'the post does not come back by itself');
reset role;
select is((select review_state || ' ' || weight_g from public.event_entries where id = pg_temp.ref('e1')), 'withdrawn 1500',
  'a withdrawn entry stays as it was');

-- Published results are frozen.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.review_entry(pg_temp.ref('eb'), 'accepted', null); end $do$;
reset role;
update public.events set starts_at = starts_at - interval '2 days', ends_at = ends_at - interval '2 days' where id = pg_temp.ref('event');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.publish_results(pg_temp.ref('event')), 2, 'results are published');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin
  perform * from public.save_catch('a1a1a1a1-0000-4000-8000-000000000002', now() - interval '30 minutes',
    'pearl-spot', null, 9999, 300, 'backwater', null, null, false, 9.585, 76.522);
end $do$;
reset role;
select is((select review_state || ' ' || weight_g from public.event_entries where id = pg_temp.ref('e2')), 'accepted 1002',
  'an edit after the results changes no entry');
select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin perform public.delete_catch(pg_temp.ref('c2')); end $do$;
reset role;
set local role anon;
select is((select array_agg(score order by rank) from public.event_results(pg_temp.ref('event'))), array[1002, 700]::numeric[],
  'deleting the catch leaves the published results');
select throws_ok($$ select private.catch_carry() $$, '42501', null, 'clients cannot call the carry function');
reset role;
select is((select review_state from public.event_entries where id = pg_temp.ref('e2')), 'accepted', 'and the entry behind them');

select * from finish();
rollback;
