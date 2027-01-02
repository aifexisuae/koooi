-- S4-02 places: private spots are visible to their owner only (coordinates
-- never leak), the public locality is derived on the server, offline saves
-- are idempotent with version checks, and public places are curated.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(26);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-00000000000c', 'curator', 'test curator grant');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- Reference data ----------------------------------------------------------------------
select is((select count(*)::int from public.regions where level = 'district' and code like 'IN-KL-%' and centroid is not null), 14, 'every Kerala district has a centre');
select is((select r.code from public.public_places p join public.regions r on r.id = p.region_id where p.slug = 'fort-kochi'), 'IN-KL-EKM',
  'public place locality derived (Fort Kochi is in Ernakulam)');

-- Anu saves spots ------------------------------------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;

select lives_ok($$ select * from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'My canal corner', 9.585, 76.522, 'canal', 'quiet mornings') $$,
  'angler can save a private spot');
select is((select r.code from public.private_spots s join public.regions r on r.id = s.public_locality_id where s.label = 'My canal corner'),
  'IN-KL-KTM', 'locality derived server-side (Kottayam)');
select is((select owner_id from public.private_spots where label = 'My canal corner'), '00000000-0000-4000-a000-00000000000a'::uuid,
  'owner set by the server');
select is((select count(*)::int from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'My canal corner', 9.585, 76.522, 'canal', 'quiet mornings', 1)), 1,
  'saving again with the same client id is idempotent');
select is((select count(*)::int from public.private_spots), 1, 'still one spot after a retry');
select is((select version from public.private_spots where label = 'My canal corner'), 2, 'update bumps the version');
select throws_ok($$ select * from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'Stale edit', 9.585, 76.522, 'canal', null, 1) $$,
  '40001', null, 'a stale base version is rejected');
select throws_ok($$ select * from public.save_private_spot('22222222-2222-4222-8222-222222222222', 'Bad', 123, 76, 'sea') $$,
  '22023', null, 'invalid coordinates rejected');
insert into public.private_spots (client_uuid, label, water_type, point, owner_id)
values ('33333333-3333-4333-8333-333333333333', 'Spoof', 'sea', 'SRID=4326;POINT(76 9)', '00000000-0000-4000-a000-00000000000b');
select is((select owner_id from public.private_spots where label = 'Spoof'), '00000000-0000-4000-a000-00000000000a'::uuid,
  'a spoofed owner is replaced by the caller');
select public.delete_private_spot(id) from public.private_spots where label = 'Spoof';
select lives_ok($$ select * from public.save_private_spot('44444444-4444-4444-8444-444444444444', 'Far away', 38.7, -9.1, 'sea') $$,
  'a spot outside every known district can be saved');
select is((select public_locality_id from public.private_spots where label = 'Far away'), null, 'no locality guessed far from known districts');
select is((select count(*)::int from public.list_my_spots()), 2, 'owner lists own spots with coordinates');
select is((select round(lat::numeric, 3) from public.list_my_spots() where label = 'My canal corner'), 9.585, 'owner sees exact latitude');

-- Rahul cannot see or change Anu's spots ----------------------------------------------------
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.private_spots), 0, 'another angler cannot read the spot table rows');
select is((select count(*)::int from public.list_my_spots()), 0, 'another angler lists none');
select is_empty($$ update public.private_spots set label = 'hijack' returning id $$, 'another angler cannot update the spot');
select lives_ok($$ select public.delete_private_spot(id) from public.private_spots $$, 'delete by another angler is a no-op');
select throws_ok($$ delete from public.private_spots $$, '42501', null, 'hard delete is not allowed');

-- Anonymous -------------------------------------------------------------------------------
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select * from public.private_spots $$, '42501', null, 'anon cannot read private spots');
select throws_ok($$ select * from public.list_my_spots() $$, '42501', null, 'anon cannot call list_my_spots');
select is((select count(*)::int from public.list_public_places('ml')), 7, 'anon lists published public places');
select is((select name from public.list_public_places('ar') where slug = 'neyyar'), 'خزان نييار', 'public place names in Arabic');

-- Curator ---------------------------------------------------------------------------------
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c', 'aal2');
set local role authenticated;
select lives_ok($$ select public.set_place_state('neyyar', 'unpublished', 'access closed for test') $$, 'curator with MFA can unpublish a place');
reset role;
set local role anon;
select is((select count(*)::int from public.list_public_places('en') where slug = 'neyyar'), 0, 'an unpublished place disappears for anon');

select * from finish();
rollback;
