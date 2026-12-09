-- S9-07 (FR-09): organisers see which photos an entry has (the Edge
-- Function re-encodes them without metadata); nobody else does.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(6);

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
reset role;
update public.clubs set state = 'verified' where id = (select id from refs where name = 'club');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.save_event((select id from refs where name = 'club'), (select id from refs where name = 'event'),
  '{"en": {"title": "Monsoon Karimeen Cup", "rules": "Photograph every fish on the measuring board."},
    "ml": {"title": "മൺസൂൺ കരിമീൻ കപ്പ്"}}',
  'IN-KL-KTM', now() - interval '1 hour', now() + interval '1 hour', '{}', '{pearl-spot}', 'heaviest', 3, false,
  'Kochi Tackle House'); end $do$;
do $do$ begin perform public.set_event_state((select id from refs where name = 'event'), 'published'); end $do$;
reset role;

set local role anon;
reset role;
update public.feature_flags set enabled = true where key = 'clubs.events';
set local role anon;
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
do $do$ begin perform public.register_event((select id from refs where name = 'event')); end $do$;
insert into refs (name, id) values ('ea', public.submit_entry((select id from refs where name = 'event'), (select id from refs where name = 'a1')));
reset role;

-- Mark Anu's photo as uploaded (the storage upload is not part of this test).
update public.catch_media set upload_state = 'uploaded' where client_uuid = 'a1a1a1a1-0000-4000-8000-0000000000f1';

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-0000000000d1', 'other-club@example.test', 'authenticated', 'authenticated');
select pg_temp.claims('00000000-0000-4000-a000-0000000000d1');
set local role authenticated;
insert into refs (name, id) values ('club2', public.apply_club('Periyar Anglers', 'IN-KL-IDK'));
select throws_ok($$ select * from public.entry_photo_sources((select id from refs where name = 'ea')) $$, '42501', null,
  'another club''s organiser cannot see the entry photos');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000b1');
set local role authenticated;
select throws_ok($$ select * from public.entry_photo_sources((select id from refs where name = 'ea')) $$, '42501', null,
  'another angler cannot see the entry photos');
reset role;

set local role anon;
select throws_ok($$ select * from public.entry_photo_sources((select id from refs where name = 'ea')) $$, '42501', null,
  'guests cannot call it');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select is((select count(*)::int from public.entry_photo_sources((select id from refs where name = 'ea'))), 1,
  'the event organiser sees the uploaded photo');
select throws_ok($$ select * from public.entry_photo_sources('00000000-0000-4000-a000-000000000999') $$, 'P0002', null,
  'unknown entries are not found');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000a1');
set local role authenticated;
do $do$ begin perform public.withdraw_entry((select id from refs where name = 'ea')); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select is((select count(*)::int from public.entry_photo_sources((select id from refs where name = 'ea'))), 0,
  'withdrawn entries show no photos');
reset role;

select * from finish();
rollback;
