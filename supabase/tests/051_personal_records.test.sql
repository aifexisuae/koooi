-- Personal records: longest and heaviest are independent, name their catch,
-- go to the earliest on a tie, and follow edits and deletes.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(18);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'biju@example.test', 'authenticated', 'authenticated');
create temp table pick as
  select row_number() over (order by s.sort_order, s.slug) as i, s.slug
    from public.species s where s.review_state = 'approved' limit 2;
grant select on pick to authenticated;
create function pg_temp.fish(p_i int) returns text language sql as $$ select slug from pick where i = p_i $$;
-- The client uuid's first digits say which catch holds the record.
create function pg_temp.holder(p_i int, p_kind text) returns text language sql as $$
  select left(c.client_uuid::text, 2)
    from jsonb_array_elements(public.my_records('en') -> 'records') x
    join public.catches c on c.id = (x -> p_kind ->> 'catch_id')::uuid
   where x ->> 'slug' = (select slug from pick where i = p_i)
$$;
create function pg_temp.as_user(p_id text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_id, 'role', 'authenticated', 'aal', 'aal1')::text, true)
$$;
grant execute on function pg_temp.fish(int), pg_temp.holder(int, text), pg_temp.as_user(text) to authenticated;

set local role anon;
select throws_ok($$ select public.my_records('en') $$, '42501', null, 'guests have no records');
reset role;
do $do$ begin perform pg_temp.as_user('00000000-0000-4000-a000-00000000000a'); end $do$;
set local role authenticated;
select throws_ok($$ select public.my_records('en') $$, '55000', null, 'off by default');
reset role;
update public.feature_flags set enabled = true where key = 'diary.records';
set local role authenticated;
select is(public.my_records('en'), '{"records": []}'::jsonb, 'nothing caught yet');

do $do$ begin
  perform * from public.save_catch('a1111111-1111-4111-8111-111111111111', '2026-12-03T06:00Z', pg_temp.fish(1), p_weight_g => 900, p_length_mm => 500, p_lat => 9.97, p_lng => 76.28);
  perform * from public.save_catch('a2222222-1111-4111-8111-111111111111', '2026-12-04T06:00Z', pg_temp.fish(1), p_weight_g => 1500, p_length_mm => 450);
  -- As long as the first, but earlier.
  perform * from public.save_catch('a3333333-1111-4111-8111-111111111111', '2026-12-01T06:00Z', pg_temp.fish(1), p_length_mm => 500);
  -- Unmeasured, and an unknown fish.
  perform * from public.save_catch('a4444444-1111-4111-8111-111111111111', '2026-12-05T06:00Z', pg_temp.fish(2));
  perform * from public.save_catch('a5555555-1111-4111-8111-111111111111', '2026-12-05T07:00Z', null, 'some fish', 9000, 900);
end $do$;

select is(jsonb_array_length(public.my_records('en') -> 'records'), 1, 'only fish that are known and measured');
select is(pg_temp.holder(1, 'longest'), 'a3', 'equal length: the earliest catch keeps the record');
select is(pg_temp.holder(1, 'heaviest'), 'a2', 'the heaviest is another catch');
select is((public.my_records('en') #>> '{records,0,longest,value}')::int, 500, 'length in mm');
select is((public.my_records('en') #>> '{records,0,heaviest,value}')::int, 1500, 'weight in grams');
select is((public.my_records('en') #>> '{records,0,longest,caught_at}')::timestamptz, '2026-12-01T06:00Z'::timestamptz, 'when it was caught');
select ok(not (public.my_records('en')::text ~ '"(lat|lng|private_point|spot_id)"'), 'no position in the answer');

-- A second fish with only a weight.
do $do$ begin perform * from public.save_catch('a4444444-1111-4111-8111-111111111111', '2026-12-05T06:00Z', pg_temp.fish(2), p_weight_g => 300); end $do$;
select is(pg_temp.holder(2, 'heaviest'), 'a4', 'a weight alone is a record');
select is(public.my_records('en') #> '{records,1,longest}', 'null'::jsonb, 'without inventing a length');

-- Corrections and deletes.
do $do$ begin perform * from public.save_catch('a3333333-1111-4111-8111-111111111111', '2026-12-01T06:00Z', pg_temp.fish(1), p_length_mm => 300); end $do$;
select is(pg_temp.holder(1, 'longest'), 'a1', 'a corrected length gives the record to the next');
do $do$ begin perform public.delete_catch((select id from public.catches where client_uuid = 'a2222222-1111-4111-8111-111111111111')); end $do$;
select is(pg_temp.holder(1, 'heaviest'), 'a1', 'so does deleting the heaviest');
do $do$ begin perform * from public.save_catch('a2222222-1111-4111-8111-111111111111', '2026-12-04T06:00Z', pg_temp.fish(1), p_weight_g => 1500); end $do$;
select is(pg_temp.holder(1, 'heaviest'), 'a2', 'and restoring it takes the record back');

-- Two at the same moment: the lowest id, every time.
do $do$ begin perform * from public.save_catch('a6666666-1111-4111-8111-111111111111', '2026-12-04T06:00Z', pg_temp.fish(1), p_weight_g => 1500); end $do$;
select is((public.my_records('en') #>> '{records,0,heaviest,catch_id}')::uuid,
  (select id from public.catches where weight_g = 1500 order by id limit 1), 'a full tie is settled by id');

do $do$ begin perform pg_temp.as_user('00000000-0000-4000-a000-00000000000b'); end $do$;
select is(public.my_records('en'), '{"records": []}'::jsonb, 'another angler sees none of it');
reset role;
select is(has_function_privilege('anon', 'public.my_records(text)', 'execute'), false, 'guests cannot call it');

select * from finish();
rollback;
