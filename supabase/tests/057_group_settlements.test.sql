-- G3-01 Closing expenses, recording and confirming payments, reopening, and
-- what people who left still see.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(78);

insert into auth.users (id, email, aud, role)
select ('00000000-0000-4000-b600-00000000000' || x)::uuid, x || '@example.test', 'authenticated', 'authenticated'
  from unnest(array['a', 'b', 'c', 'd']) x;
update public.feature_flags set enabled = true where key in ('groups.private', 'groups.expenses');

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-4000-b600-00000000000' || p_who, 'role', 'authenticated')::text, true);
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

create function pg_temp.led(p_trip text) returns jsonb language sql as $$
  select public.get_group_ledger(pg_temp.r('g'), case when p_trip is null then null else pg_temp.r(p_trip) end) $$;
create function pg_temp.item(p_from text, p_to text) returns uuid language sql security definer as $$
  select i.id from public.group_settlement_items i join public.group_settlements s on s.id = i.settlement_id and s.state = 'active'
   where i.from_member = pg_temp.mid(p_from) and i.to_member = pg_temp.mid(p_to) $$;
create function pg_temp.close() returns void language sql as $$
  select public.close_group_ledger(pg_temp.r('g'), pg_temp.r('t'), (pg_temp.led('t') ->> 'version')::int) $$;
create function pg_temp.pay(p_from text, p_to text, p_amount bigint, p_key uuid default gen_random_uuid()) returns uuid language sql as $$
  select public.record_group_payment(pg_temp.item(p_from, p_to), p_key, p_amount, current_date, 'cash') $$;
grant execute on function pg_temp.led(text), pg_temp.item(text, text), pg_temp.close(), pg_temp.pay(text, text, bigint, uuid) to authenticated;

-- Babu's trip. Babu paid 90.00 for himself, Anas and Carl; Anas paid 30.00
-- for Babu, Anas and Guest: Babu +50, Anas -10, Carl -30, Guest -10.
select pg_temp.act('b');
set local role authenticated;
insert into refs (name, id) values ('t', public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Kingfish',
  '2027-01-09 02:00+00', null, 'Asia/Dubai',
  array[pg_temp.mid('Babu'), pg_temp.mid('Anas'), pg_temp.mid('Carl'), pg_temp.mid('Guest')]));
select throws_ok($$ select public.close_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 0) $$, 'P0002', null, 'nothing to close yet');
insert into refs (name, id) values
  ('boat', public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
     pg_temp.data('Boat', 9000, 'equal', pg_temp.ppl('amount', 'Babu=9000'), pg_temp.ppl('value', 'Babu=1', 'Anas=1', 'Carl=1')))),
  ('food', public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
     pg_temp.data('Food', 3000, 'equal', pg_temp.ppl('amount', 'Anas=3000'), pg_temp.ppl('value', 'Babu=1', 'Anas=1', 'Guest=1'))));
select is(pg_temp.net(pg_temp.led('t')), '{"Babu": 5000, "Anas": -1000, "Carl": -3000, "Guest": -1000}'::jsonb, 'balances');
reset role;

-- Carl is on the trip but does not run it, and disagrees with something.
select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select pg_temp.close() $$, '42501', null, 'only the organiser or an admin closes');
insert into refs (name, id) values ('f', public.flag_group_expense(pg_temp.r('boat'), 'Too much'));
reset role;
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select pg_temp.close() $$, '55006', null, 'a challenge must be settled first');
select public.settle_expense_flag(pg_temp.r('f'), 'Talked about it');
select throws_ok($$ select public.close_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 1) $$, '40001', null,
  'closing an old version is refused');
select lives_ok($$ select pg_temp.close() $$, 'the organiser closes');
select is(pg_temp.led('t') ->> 'state', 'finalised', 'closed');
select is(jsonb_array_length(pg_temp.led('t') #> '{settlement,items}'), 3, 'three payments are kept');
select is(pg_temp.led('t') -> 'payments', '[]'::jsonb, 'no more suggestions');
select throws_ok($$ select pg_temp.close() $$, '55000', null, 'only once');
select throws_ok($$ select public.update_group_expense(pg_temp.r('boat'), 1,
  pg_temp.data('Boat', 1, 'equal', pg_temp.ppl('amount', 'Babu=1'), pg_temp.ppl('value', 'Babu=1'))) $$, '55000', null,
  'expenses are locked');
select throws_ok($$ select public.delete_group_expense(pg_temp.r('boat'), 1) $$, '55000', null, 'also against deleting');
select throws_ok($$ select public.flag_group_expense(pg_temp.r('boat'), 'Too late') $$, '55000', null, 'and challenges');
reset role;

-- Carl pays in two parts.
select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select pg_temp.pay('Anas', 'Babu', 1000) $$, '42501', null, 'nobody records for another account');
select throws_ok($$ select pg_temp.pay('Carl', 'Babu', 3001) $$, '22023', null, 'not more than what is owed');
select throws_ok($$ select pg_temp.pay('Carl', 'Babu', 0) $$, '22023', null, 'not nothing');
select throws_ok($$ select public.record_group_payment(pg_temp.item('Carl', 'Babu'), gen_random_uuid(), 1, current_date + 5, 'cash') $$,
  '22023', null, 'not in the future');
insert into refs (name, id) values ('key', gen_random_uuid());
insert into refs (name, id) values ('p1', pg_temp.pay('Carl', 'Babu', 2000, pg_temp.r('key')));
select is(pg_temp.pay('Carl', 'Babu', 2000, pg_temp.r('key')), pg_temp.r('p1'), 'a retry adds nothing');
select throws_ok($$ select pg_temp.pay('Carl', 'Babu', 1001) $$, '22023', null, 'what waits counts against the rest');
select is((pg_temp.net(pg_temp.led('t')) ->> 'Carl')::int, -3000, 'not confirmed, not counted');
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, '42501', null, 'the payer cannot confirm');
reset role;
select pg_temp.act('a');
set local role authenticated;
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, '42501', null, 'an admin cannot either');
select throws_ok($$ select public.dispute_group_payment(pg_temp.r('p1'), 'Nope') $$, '42501', null, 'or dispute it');
select throws_ok($$ select public.cancel_group_payment(pg_temp.r('p1')) $$, '42501', null, 'or take it back');
reset role;
select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, 'P0002', null, 'a stranger finds nothing');
select throws_ok($$ select pg_temp.pay('Carl', 'Babu', 1) $$, 'P0002', null, 'and records nothing');
select throws_ok($$ select public.close_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 1) $$, 'P0002', null, 'closes nothing');
select throws_ok($$ select public.reopen_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 'Why not') $$, 'P0002', null, 'reopens nothing');
select throws_ok($$ select * from public.get_group_history(pg_temp.r('g'), pg_temp.r('t')) $$, 'P0002', null, 'and sees no history');
select throws_ok($$ select * from public.group_payments $$, '42501', null, 'tables are closed');
select throws_ok($$ select * from public.group_settlements $$, '42501', null, 'the plan too');
select throws_ok($$ select * from public.group_settlement_items $$, '42501', null, 'and its parts');
reset role;
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select public.dispute_group_payment(pg_temp.r('p1'), ' ') $$, '22023', null, 'a dispute needs a reason');
select lives_ok($$ select public.dispute_group_payment(pg_temp.r('p1'), 'Not on my account yet') $$, 'the receiver disputes');
select lives_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, 'then it arrives');
select lives_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, 'confirming twice is fine');
select is((pg_temp.net(pg_temp.led('t')) ->> 'Carl')::int, -1000, 'and counted once');
select lives_ok($$ select pg_temp.pay('Carl', 'Babu', 1000) $$, 'the receiver records the rest');
select is((pg_temp.net(pg_temp.led('t')) ->> 'Carl')::int, 0, 'which counts at once');
-- Guest has no account: Babu receives it himself, so his word is enough.
select lives_ok($$ select pg_temp.pay('Guest', 'Babu', 1000) $$, 'money from a friend without an account');
select throws_ok($$ select public.reverse_group_payment(pg_temp.r('p1'), '') $$, '22023', null, 'reversing needs a reason');
select lives_ok($$ select public.reverse_group_payment(pg_temp.r('p1'), 'The transfer bounced') $$, 'a payment is reversed');
select is((pg_temp.net(pg_temp.led('t')) ->> 'Carl')::int, -2000, 'and owed again');
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p1')) $$, '55000', null, 'a reversed payment is over');
select is((select sum((b ->> 'net')::bigint) from jsonb_array_elements(pg_temp.led('t') -> 'balances') b), 0::numeric, 'still zero in all');

-- Reopening
select throws_ok($$ select public.reopen_group_ledger(pg_temp.r('g'), pg_temp.r('t'), '') $$, '22023', null, 'reopening needs a reason');
reset role;
select pg_temp.act('c');
set local role authenticated;
select throws_ok($$ select public.reopen_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 'I want to') $$, '42501', null, 'and the organiser');
insert into refs (name, id) values ('p2', pg_temp.pay('Carl', 'Babu', 500));
insert into refs (name, id) values ('old', pg_temp.item('Carl', 'Babu'));
reset role;
select pg_temp.act('b');
set local role authenticated;
select lives_ok($$ select public.reopen_group_ledger(pg_temp.r('g'), pg_temp.r('t'), 'Forgot the ice') $$, 'reopened');
select is(pg_temp.led('t') -> 'settlement', 'null'::jsonb, 'the old plan is gone');
select throws_ok($$ select public.record_group_payment(pg_temp.r('old'), gen_random_uuid(), 1, current_date, 'cash') $$,
  '55000', null, 'and takes no payments');
select is((pg_temp.net(pg_temp.led('t')) ->> 'Guest')::int, 0, 'confirmed payments stay');
select lives_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 400, 'equal', pg_temp.ppl('amount', 'Babu=400'), pg_temp.ppl('value', 'Babu=1', 'Guest=1'))) $$, 'the ice');
select throws_ok($$ select pg_temp.close() $$, '55006', null, 'a payment waiting for an answer blocks closing');
select public.confirm_group_payment(pg_temp.r('p2'));
select lives_ok($$ select pg_temp.close() $$, 'closed again');
select is((select i ->> 'amount' from jsonb_array_elements(pg_temp.led('t') #> '{settlement,items}') i
  where (i ->> 'from')::uuid = pg_temp.mid('Guest')), '200', 'only the new part is left');
select throws_ok($$ select public.reverse_group_payment(pg_temp.r('p2'), 'Changed my mind') $$, '55000', null,
  'payments of an earlier plan are fixed while closed');
select is((select array_agg(h.action order by h.id) from public.get_group_history(pg_temp.r('g'), pg_temp.r('t')) h
            where h.action in ('closed', 'reopened')), array['closed', 'reopened', 'closed'], 'members can read the history');
select ok(not (select string_agg(h.detail::text, '') from public.get_group_history(pg_temp.r('g'), pg_temp.r('t')) h)
  like '%00000000-0000-4000-b600%', 'without account ids');
reset role;

-- Carl leaves with 15.00 open: he sees his own part only, and can still pay.
select pg_temp.act('c');
set local role authenticated;
select public.leave_fishing_group(pg_temp.r('g'));
select is((select my_net::int from public.my_open_past_ledgers()), -1500, 'what I still owe after leaving');
select is(jsonb_array_length(pg_temp.led('t') -> 'balances'), 1, 'only my balance');
select is(jsonb_array_length(pg_temp.led('t') -> 'expenses'), 1, 'only my expenses');
select is(jsonb_array_length(pg_temp.led('t') #> '{settlement,items}'), 1, 'only my payments');
select throws_ok($$ select pg_temp.led(null) $$, 'P0002', null, 'nothing I had no part in');
select throws_ok($$ select public.get_group_history(pg_temp.r('g'), pg_temp.r('t')) $$, 'P0002', null, 'no history');
insert into refs (name, id) values ('p3', pg_temp.pay('Carl', 'Babu', 1500));
select lives_ok($$ select public.cancel_group_payment(pg_temp.r('p3')) $$, 'take it back');
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p3')) $$, '42501', null, 'never confirm my own');
insert into refs (name, id) values ('p4', pg_temp.pay('Carl', 'Babu', 1500));
reset role;
select pg_temp.act('b');
set local role authenticated;
select public.confirm_group_payment(pg_temp.r('p4'));
reset role;
select pg_temp.act('c');
set local role authenticated;
select is((select count(*)::int from public.my_open_past_ledgers()), 0, 'paid: nothing left to see');
reset role;

-- General costs: Guest (no account) is owed money by Anas, the only admin.
select pg_temp.act('a');
set local role authenticated;
select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Cool box', 2000, 'equal', pg_temp.ppl('amount', 'Guest=2000'), pg_temp.ppl('value', 'Anas=1', 'Babu=1')));
select public.close_group_ledger(pg_temp.r('g'), null, (pg_temp.led(null) ->> 'version')::int);
select lives_ok($$ select pg_temp.pay('Anas', 'Guest', 1000) $$, 'the only admin pays a friend without an account');
select is((pg_temp.net(pg_temp.led(null)) ->> 'Anas')::int, 0, 'nobody else could confirm it, so it counts');
select public.reverse_group_payment((select (p ->> 'id')::uuid from jsonb_array_elements(pg_temp.led(null) -> 'recorded') p), 'Trying again');
select public.set_group_member_role(pg_temp.r('g'), pg_temp.mid('Babu'), 'admin');
insert into refs (name, id) values ('p5', pg_temp.pay('Anas', 'Guest', 1000));
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p5')) $$, '42501', null, 'with a second admin, the payer cannot');
reset role;
select pg_temp.act('b');
set local role authenticated;
select lives_ok($$ select public.confirm_group_payment(pg_temp.r('p5')) $$, 'the other admin does');
-- The group changes its currency; money already counted keeps its own.
select public.update_fishing_group(pg_temp.r('g'), 'Dawn Crew', 'INR', null);
select public.reopen_group_ledger(pg_temp.r('g'), null, 'Wrong box');
select public.delete_group_expense((pg_temp.led(null) #>> '{expenses,0,id}')::uuid, 1);
select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Net', 2000, 'equal', pg_temp.ppl('amount', 'Babu=2000'), pg_temp.ppl('value', 'Anas=1', 'Babu=1')));
select is(pg_temp.led(null) ->> 'currency', 'AED', 'payments keep the currency');
-- Archived groups can still be paid up.
select public.close_group_ledger(pg_temp.r('g'), null, (pg_temp.led(null) ->> 'version')::int);
select public.set_fishing_group_archived(pg_temp.r('g'), true);
select lives_ok($$ select public.record_group_payment((pg_temp.led(null) #>> '{settlement,items,0,id}')::uuid, gen_random_uuid(), 1,
  current_date, 'bank', 'Ref 12') $$, 'payments still work in an archived group');
select throws_ok($$ select public.reopen_group_ledger(pg_temp.r('g'), null, 'Too late') $$, '55000', null, 'reopening does not');
reset role;

select is((select jsonb_array_length(x -> 'payments') from jsonb_array_elements(
  (select private.export_my_groups('00000000-0000-4000-b600-00000000000c'))) x), 5, 'the export has my payments');

-- Deleting the receiver's account keeps the numbers; switched off means off.
create temp table before_delete on commit drop as
  select b.* from public.group_ledgers l, private.ledger_balances(l.id) b where l.group_id = pg_temp.r('g');
delete from auth.users where id = '00000000-0000-4000-b600-00000000000b';
set constraints all immediate;
set constraints all deferred;
select results_eq(
  $$ select b.member_id, b.net from public.group_ledgers l, private.ledger_balances(l.id) b where l.group_id = pg_temp.r('g') order by 1, 2 $$,
  $$ select member_id, net from before_delete order by 1, 2 $$, 'balances stay after an account is deleted');
update public.feature_flags set enabled = false where key = 'groups.expenses';
select pg_temp.act('a');
set local role authenticated;
select throws_ok($$ select public.confirm_group_payment(pg_temp.r('p5')) $$, '55000', null, 'nothing works while switched off');
reset role;
delete from auth.users where id in ('00000000-0000-4000-b600-00000000000a', '00000000-0000-4000-b600-00000000000c');
set constraints all immediate;
select is((select count(*)::int from public.group_payments where group_id = pg_temp.r('g')), 0, 'the last account takes the records with it');

select * from finish();
rollback;
