-- S4-03 catch diary: owner-only trips, catches and photos; idempotent sync
-- saves with version checks; server-derived locality; analytics; storage
-- folder isolation. Denial cases for other anglers and anon.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(30);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

-- Anu ---------------------------------------------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;

select lives_ok($$ select * from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'Canal', 9.585, 76.522, 'canal') $$, 'spot saved');
select lives_ok($$ select * from public.save_trip('22222222-2222-4222-8222-222222222222', '2026-12-06T05:00:00+05:30', '2026-12-06T09:00:00+05:30',
                      (select id from public.private_spots limit 1)) $$, 'trip saved');
select lives_ok($$ select * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
                      450, 240, 'canal', 'prawn', 'First karimeen', false, null, null,
                      (select id from public.private_spots limit 1), (select id from public.trips limit 1)) $$, 'catch saved with spot and trip');
select is((select r.code from public.catches c join public.regions r on r.id = c.public_locality_id), 'IN-KL-KTM',
  'catch locality derived from the private spot');
select is((select count(*)::int from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
                      450, 240, 'canal', 'prawn', 'First karimeen', false, null, null,
                      (select id from public.private_spots limit 1), (select id from public.trips limit 1), 1)), 1, 'retry is idempotent');
select is((select count(*)::int from public.catches), 1, 'still one catch');
select throws_ok($$ select * from public.save_catch('33333333-3333-4333-8333-333333333333', now(), null, null, null, null, null, null, null, false,
                      null, null, null, null, 1) $$, '40001', null, 'stale version rejected');
select lives_ok($$ select * from public.save_catch('44444444-4444-4444-8444-444444444444', '2026-11-20T18:00:00+05:30', 'asian-seabass', null,
                      2800, null, 'backwater', null, null, true, 9.31, 76.38) $$, 'catch with its own coordinates');
select is((select r.code from public.catches c join public.regions r on r.id = c.public_locality_id where c.weight_g = 2800), 'IN-KL-ALP',
  'locality from catch coordinates (Alappuzha)');
select throws_ok($$ select * from public.save_catch('55555555-5555-4555-8555-555555555555', now(), 'not-a-fish') $$, '22023', null, 'unknown species rejected');
select throws_ok($$ select * from public.save_catch('55555555-5555-4555-8555-555555555555', now(), null, null, null, null, null, null, null, false, 9.5, null) $$,
  '22023', null, 'half a coordinate rejected');
update public.catches set public_locality_id = (select id from public.regions where code = 'IN-KL-KSD') where weight_g = 450;
select is((select r.code from public.catches c join public.regions r on r.id = c.public_locality_id where c.weight_g = 450), 'IN-KL-KTM',
  'locality cannot be set by the client');
select is((select count(*)::int from public.list_my_catches('ml')), 2, 'diary lists two catches');
select is((select species_name from public.list_my_catches('ml') where species_slug = 'pearl-spot'), 'കരിമീൻ', 'diary shows Malayalam names');
select is((select (public.my_diary_stats('en') ->> 'catches')::int), 2, 'stats count catches');
select is((select (public.my_diary_stats('en') ->> 'released')::int), 1, 'stats count releases');
select is((select (public.my_diary_stats('en') ->> 'heaviest_g')::int), 2800, 'stats heaviest');
select is((select catch_count from public.list_my_trips()), 1, 'trip counts its catches');

-- Photos
select is((select upload_state from public.register_catch_photo((select id from public.catches where weight_g = 450),
  '66666666-6666-4666-8666-666666666666', 'image/jpeg')), 'pending', 'photo slot reserved');
select ok((select object_path like '00000000-0000-4000-a000-00000000000a/%' from public.catch_media), 'photo path is inside the owner folder');
select is((select public.confirm_catch_photo((select id from public.catch_media))), 'pending', 'not uploaded until the object exists');

select lives_ok($$ select public.delete_catch((select id from public.catches where weight_g = 2800)) $$, 'catch soft-deleted');
select is((select count(*)::int from public.list_my_catches('en')), 1, 'deleted catch leaves the diary');
select is((select count(*)::int from public.list_my_catches('en', '2000-01-01') where deleted), 1, 'sync sees the deletion');

-- Rahul -----------------------------------------------------------------------------------
reset role;
create temp table anu_refs on commit drop as
  select (select id from public.private_spots limit 1) as spot_id, (select id from public.catches where deleted_at is null limit 1) as catch_id;
grant select on anu_refs to authenticated;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.catches) + (select count(*)::int from public.trips) + (select count(*)::int from public.catch_media), 0,
  'another angler sees no catches, trips or photos');
select is_empty($$ update public.catches set story = 'hijack' returning id $$, 'another angler cannot edit a catch');
select throws_ok($$ select * from public.register_catch_photo((select catch_id from anu_refs), gen_random_uuid(), 'image/jpeg') $$,
  'P0002', null, 'cannot attach a photo to someone else''s catch');
select throws_ok($$ select * from public.save_catch('77777777-7777-4777-8777-777777777777', now(), null, null, null, null, null, null, null, false, null, null,
                     (select spot_id from anu_refs)) $$, '23503', null, 'cannot reference a spot that is not yours');

-- Anonymous ----------------------------------------------------------------------------
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select * from public.catches $$, '42501', null, 'anon cannot read catches');
select throws_ok($$ select public.my_diary_stats() $$, '42501', null, 'anon cannot read stats');

select * from finish();
rollback;
