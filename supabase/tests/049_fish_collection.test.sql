-- My Fish Collection: one unlock per fish, worked out from the caller's own
-- live catches, per region, and closed to everyone else.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(24);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'biju@example.test', 'authenticated', 'authenticated');
-- Two approved Kerala fish to catch, and one that is still a draft.
create temp table pick as
  select row_number() over (order by s.sort_order, s.slug) as i, s.slug
    from public.species s where s.review_state = 'approved' limit 2;
grant select on pick to authenticated;
create function pg_temp.fish(p_i int) returns text language sql as $$ select slug from pick where i = p_i $$;
create function pg_temp.card(p_region text, p_i int) returns jsonb language sql as $$
  select x from jsonb_array_elements(public.my_collection('en', p_region) -> 'species') x
   where x ->> 'slug' = (select slug from pick where i = p_i)
$$;
create function pg_temp.as_user(p_id text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_id, 'role', 'authenticated', 'aal', 'aal1')::text, true)
$$;
grant execute on function pg_temp.fish(int), pg_temp.card(text, int), pg_temp.as_user(text) to authenticated;

set local role anon;
select throws_ok($$ select public.my_collection('en') $$, '42501', null, 'guests have no collection');
reset role;

do $do$ begin perform pg_temp.as_user('00000000-0000-4000-a000-00000000000a'); end $do$;
set local role authenticated;
select throws_ok($$ select public.my_collection('en') $$, '55000', null, 'off by default');
reset role;
update public.feature_flags set enabled = true where key = 'diary.collection';
set local role authenticated;

select is((public.my_collection('en') ->> 'caught')::int, 0, 'nothing caught yet');
select is((public.my_collection('en') ->> 'total')::int,
  (select count(*)::int from public.species where review_state = 'approved'), 'everywhere: every approved fish is the total');
select is(public.my_collection('en') -> 'regions' -> 0 ->> 'code', 'IN-KL', 'Kerala has a fish list');
select is(jsonb_array_length(public.my_collection('en') -> 'regions'), 2, 'a region without a list of its own is not offered');
select throws_ok($$ select public.my_collection('en', 'AE-DU') $$, '22023', null, 'and cannot be asked for');

-- Kochi twice and a Dubai catch of the first fish, a placeless one of the
-- second, and one fish the angler could not name.
do $do$ begin
  perform * from public.save_catch('a1111111-1111-4111-8111-111111111111', '2026-12-01T06:00Z', pg_temp.fish(1), p_weight_g => 900, p_length_mm => 400, p_lat => 9.97, p_lng => 76.28);
  perform * from public.save_catch('a2222222-1111-4111-8111-111111111111', '2026-12-03T06:00Z', pg_temp.fish(1), p_weight_g => 700, p_length_mm => 450, p_lat => 9.97, p_lng => 76.28);
  perform * from public.save_catch('a3333333-1111-4111-8111-111111111111', '2026-12-05T06:00Z', pg_temp.fish(1), p_weight_g => 2000, p_lat => 25.2, p_lng => 55.3);
  perform * from public.save_catch('a4444444-1111-4111-8111-111111111111', '2026-12-06T06:00Z', pg_temp.fish(2));
  perform * from public.save_catch('a5555555-1111-4111-8111-111111111111', '2026-12-06T07:00Z', null, 'some fish');
end $do$;

select is((public.my_collection('en') ->> 'caught')::int, 2, 'three catches of one fish unlock it once');
select is((pg_temp.card(null, 1) ->> 'count')::int, 3, 'and all three are counted');
select is((pg_temp.card(null, 1) ->> 'best_g')::int, 2000, 'heaviest');
select is((pg_temp.card(null, 1) ->> 'best_mm')::int, 450, 'longest, from another catch');
select is((pg_temp.card(null, 1) ->> 'first_at')::timestamptz, '2026-12-01T06:00Z'::timestamptz, 'first catch');
select is((pg_temp.card(null, 1) ->> 'last_at')::timestamptz, '2026-12-05T06:00Z'::timestamptz, 'latest catch');
select is((public.my_collection('en', 'IN-KL') ->> 'caught')::int, 1, 'Kerala: only fish caught there');
select is((pg_temp.card('IN-KL', 1) ->> 'count')::int, 2, 'without the Dubai catch');
select is((pg_temp.card('IN-KL', 1) ->> 'best_g')::int, 900, 'nor its weight');
select is((public.my_collection('en') ->> 'without_place')::int, 1, 'the named catch without a place is reported');
select ok(not (public.my_collection('en')::text ~ '"(lat|lng|private_point|spot_id)"'), 'no position in the answer');

-- Deleting the only catch of a fish locks it again; saving it again restores it.
do $do$ begin perform public.delete_catch((select id from public.catches where client_uuid = 'a4444444-1111-4111-8111-111111111111')); end $do$;
select is((pg_temp.card(null, 2) ->> 'count')::int, 0, 'the only catch deleted: locked again');
select is((public.my_collection('en') ->> 'caught')::int, 1, 'and out of the total');
do $do$ begin perform * from public.save_catch('a4444444-1111-4111-8111-111111111111', '2026-12-06T06:00Z', pg_temp.fish(1)); end $do$;
select is((public.my_collection('en') ->> 'caught')::int, 1, 'a corrected fish moves to the right card');

-- Another angler sees none of it.
do $do$ begin perform pg_temp.as_user('00000000-0000-4000-a000-00000000000b'); end $do$;
select is((public.my_collection('en') ->> 'caught')::int, 0, 'another angler starts empty');
select is((public.my_collection('en') ->> 'without_place')::int, 0, 'and learns nothing about these catches');
reset role;

-- A retired fish leaves the list and the total.
update public.species set review_state = 'retired' where slug = pg_temp.fish(1);
do $do$ begin perform pg_temp.as_user('00000000-0000-4000-a000-00000000000a'); end $do$;
set local role authenticated;
select is((public.my_collection('en') ->> 'caught')::int, 0, 'a retired fish is not counted');
reset role;

select * from finish();
rollback;
