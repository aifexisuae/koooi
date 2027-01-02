-- G4-01 Planning a trip together: answers, meeting point, what to bring, and
-- saved splits; strangers and people not on the trip are refused.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(33);

insert into auth.users (id, email, aud, role)
select ('00000000-0000-4000-b700-00000000000' || x)::uuid, x || '@example.test', 'authenticated', 'authenticated'
  from unnest(array['a', 'b', 'c', 'd']) x;
update public.feature_flags set enabled = true where key in ('groups.private', 'groups.expenses');

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-4000-b700-00000000000' || p_who, 'role', 'authenticated')::text, true);
$$;
create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated;
create function pg_temp.r(p_name text) returns uuid language sql as $$ select id from refs where name = p_name $$;
create function pg_temp.mid(p_name text) returns uuid language sql security definer as $$
  select id from public.fishing_group_members where name = p_name $$;
create function pg_temp.ppl(p_key text, variadic p text[]) returns jsonb language sql as $$
  select jsonb_agg(jsonb_build_object('member', pg_temp.mid(split_part(x, '=', 1)), p_key, split_part(x, '=', 2)::bigint))
    from unnest(p) x $$;
create function pg_temp.data(p_what text, p_amount bigint, p_method text, p_payers jsonb, p_splits jsonb, p_kind text default 'expense')
returns jsonb language sql as $$
  select jsonb_build_object('kind', p_kind, 'description', p_what, 'category', 'fuel', 'spent_on', '2027-01-09',
    'amount', p_amount, 'method', p_method, 'payers', p_payers, 'splits', p_splits) $$;
create function pg_temp.net(p_ledger jsonb) returns jsonb language sql security definer as $$
  select jsonb_object_agg(m.name, b.net) from jsonb_to_recordset(p_ledger -> 'balances') as b(member uuid, net bigint)
    join public.fishing_group_members m on m.id = b.member $$;
grant execute on function pg_temp.r(text), pg_temp.mid(text), pg_temp.ppl(text, text[]), pg_temp.net(jsonb),
  pg_temp.data(text, bigint, text, jsonb, jsonb, text) to authenticated;

select pg_temp.act('a');
set local role authenticated;
insert into refs (name, id) values ('g', public.create_fishing_group(gen_random_uuid(), 'Dawn Crew', 'AED', 'Anas'));
select public.add_named_group_member(pg_temp.r('g'), 'Guest');
insert into refs (name, code) select 'code', code from public.create_fishing_group_invite(pg_temp.r('g'));
reset role;
select pg_temp.act('b');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'code'), 'Babu');
reset role;
select pg_temp.act('c');
set local role authenticated;
select public.join_fishing_group((select code from refs where name = 'code'), 'Carl');
reset role;
select pg_temp.act('d');
set local role authenticated;
insert into refs (name, id) values ('other', public.create_fishing_group(gen_random_uuid(), 'Others', 'INR', 'Dev'));
reset role;

select pg_temp.act('b');
set local role authenticated;
insert into refs (name, id) values ('t', public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Kingfish',
  '2027-01-09 02:00+00', null, 'Asia/Dubai', array[pg_temp.mid('Babu'), pg_temp.mid('Anas'), pg_temp.mid('Guest')],
  ' Marina gate 3 ', 'Bring water'));
create function pg_temp.trip() returns jsonb language sql as $$
  select public.get_fishing_group(pg_temp.r('g')) #> '{trips,0}' $$;
select is(pg_temp.trip() ->> 'meeting_point', 'Marina gate 3', 'a meeting point, trimmed');
select is(pg_temp.trip() -> 'answers', '{}'::jsonb, 'nobody has answered');
select lives_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'going') $$, 'I answer');
select lives_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'maybe', pg_temp.mid('Guest')) $$,
  'the organiser answers for a friend without an account');
select throws_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'going', pg_temp.mid('Anas')) $$, '42501', null,
  'but not for an account');
select throws_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'perhaps') $$, '22023', null, 'only known answers');
select is(pg_temp.trip() -> 'answers',
  jsonb_build_object(pg_temp.mid('Babu'), 'going', pg_temp.mid('Guest'), 'maybe'), 'everybody sees the answers');
select is(public.update_group_trip(pg_temp.r('t'), 1, 'Kingfish', '2027-01-09 02:00+00', null, 'Asia/Dubai',
  array[pg_temp.mid('Babu'), pg_temp.mid('Anas'), pg_temp.mid('Guest')], 'Gate 4'), 2, 'the organiser changes the meeting point');
select is(pg_temp.trip() -> 'answers' ->> pg_temp.mid('Babu')::text, 'going', 'answers stay');

insert into refs (name, id) values ('i', public.save_group_trip_item(pg_temp.r('t'), null, ' Ice ', null, false));
select is((select label from public.get_group_trip_items(pg_temp.r('t'))), 'Ice', 'something to bring');
select is(public.save_group_trip_item(pg_temp.r('t'), pg_temp.r('i'), 'Ice', pg_temp.mid('Anas'), true), pg_temp.r('i'), 'Anas has it');
select ok((select done from public.get_group_trip_items(pg_temp.r('t'))), 'done');
select throws_ok($$ select public.save_group_trip_item(pg_temp.r('t'), null, 'Net', pg_temp.mid('Carl'), false) $$, 'P0002', null,
  'only somebody on the trip can bring it');
select throws_ok($$ select public.save_group_trip_item(pg_temp.r('t'), null, ' ', null, false) $$, '23514', null, 'an item needs a name');

select lives_ok($$ select public.save_group_split(pg_temp.r('g'), 'Boat owner double', 'shares',
  pg_temp.ppl('value', 'Babu=2', 'Anas=1')) $$, 'a saved split');
select lives_ok($$ select public.save_group_split(pg_temp.r('g'), 'boat owner DOUBLE', 'shares',
  pg_temp.ppl('value', 'Babu=3', 'Anas=1')) $$, 'the same name');
select is(jsonb_array_length(public.get_fishing_group(pg_temp.r('g')) -> 'splits'), 1, 'replaces it');
select throws_ok($$ select public.save_group_split(pg_temp.r('g'), 'Bad', 'percent', pg_temp.ppl('value', 'Babu=100')) $$,
  '22023', null, 'percentages must make 100');
select throws_ok($$ select public.save_group_split(pg_temp.r('g'), 'Bad', 'exact', pg_temp.ppl('value', 'Babu=10000')) $$,
  '22023', null, 'fixed amounts are not saved');
select throws_ok($$ select public.save_group_split(pg_temp.r('g'), 'Bad', 'equal', pg_temp.ppl('value', 'Dev=1')) $$,
  'P0002', null, 'nobody from outside');
reset role;

select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'going') $$, '42501', null, 'somebody not invited cannot answer');
select throws_ok($$ select public.save_group_trip_item(pg_temp.r('t'), null, 'Net', null, false) $$, '42501', null, 'or add items');
select throws_ok($$ select public.delete_group_trip_item(pg_temp.r('t'), pg_temp.r('i')) $$, '42501', null, 'or remove them');
select is((select count(*)::int from public.get_group_trip_items(pg_temp.r('t'))), 1, 'but sees them');
reset role;
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.get_group_trip_items(pg_temp.r('t')) $$, 'P0002', null, 'a stranger sees nothing');
select throws_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'going') $$, 'P0002', null, 'answers nothing');
select throws_ok($$ select public.save_group_split(pg_temp.r('g'), 'X', 'equal', '[]') $$, 'P0002', null, 'and saves nothing');
select throws_ok($$ select * from public.group_trip_items $$, '42501', null, 'tables are closed');
select throws_ok($$ select * from public.group_split_presets $$, '42501', null, 'both of them');
reset role;
select pg_temp.act('a');
set local role authenticated;
select public.delete_group_trip_item(pg_temp.r('t'), pg_temp.r('i'));
select is((select count(*)::int from public.get_group_trip_items(pg_temp.r('t'))), 0, 'an admin removes an item');
select public.delete_group_split(pg_temp.r('g'), (public.get_fishing_group(pg_temp.r('g')) #>> '{splits,0,id}')::uuid);
select is(public.get_fishing_group(pg_temp.r('g')) -> 'splits', '[]'::jsonb, 'and a saved split');
select public.save_group_trip_item(pg_temp.r('t'), null, 'Bait', pg_temp.mid('Babu'), false);
select public.cancel_group_trip(pg_temp.r('t'), 2);
select throws_ok($$ select public.answer_group_trip(pg_temp.r('t'), 'going') $$, '55000', null, 'a cancelled trip is over');
reset role;
delete from auth.users where id::text like '00000000-0000-4000-b700-%';
set constraints all immediate;
select is((select count(*)::int from public.group_trip_items where group_id = pg_temp.r('g')), 0, 'everything goes with the last account');

select * from finish();
rollback;
