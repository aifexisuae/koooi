-- G2-01/02 Shared expenses: who may see, add, change and challenge them;
-- balances add up; closed ledgers, stale edits and other groups are refused.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(56);

insert into auth.users (id, email, aud, role)
select ('00000000-0000-4000-b500-00000000000' || x)::uuid, x || '@example.test', 'authenticated', 'authenticated'
  from unnest(array['a', 'b', 'c', 'd']) x;
update public.feature_flags set enabled = true where key in ('groups.private', 'groups.expenses');

create function pg_temp.act(p_who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-4000-b500-00000000000' || p_who, 'role', 'authenticated')::text, true);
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

-- Babu plans the trip: Babu, Anas and Guest. Carl stays home.
select pg_temp.act('b');
set local role authenticated;
insert into refs (name, id) values ('t', public.create_group_trip(pg_temp.r('g'), gen_random_uuid(), 'Kingfish',
  '2027-01-09 02:00+00', null, 'Asia/Dubai', array[pg_temp.mid('Babu'), pg_temp.mid('Anas'), pg_temp.mid('Guest')]));

select ok(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) @>
  '{"currency": "AED", "decimals": 2, "state": "open", "version": 0, "i_run_it": true, "total": 0, "balances": [],
    "payments": [], "fewest_proven": true, "expense_count": 0, "expenses": []}'::jsonb, 'an empty trip has nothing to pay');
select is((select count(*)::int from public.my_group_balances(pg_temp.r('g'))), 0, 'and no balance');

insert into refs (name, id) values ('key', gen_random_uuid());
insert into refs (name, id) values ('e1', public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), pg_temp.r('key'),
  pg_temp.data(' Fuel ', 10000, 'equal', pg_temp.ppl('amount', 'Babu=10000'), pg_temp.ppl('value', 'Babu=1', 'Anas=1', 'Guest=1'))));
select is(public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), pg_temp.r('key'),
  pg_temp.data('Fuel', 10000, 'equal', pg_temp.ppl('amount', 'Babu=10000'), pg_temp.ppl('value', 'Babu=1'))),
  pg_temp.r('e1'), 'a retry returns the same expense');
select is((public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'expense_count')::int, 1, 'and does not add a second');
select is((select sum((s ->> 'amount')::bigint) from jsonb_array_elements(
  public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) #> '{expenses,0,splits}') s), 10000::numeric, 'the shares add up');
select is(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) #>> '{expenses,0,description}', 'Fuel', 'text is trimmed');

-- Several payers, exact amounts; then a refund.
select lives_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Boat', 30000, 'exact', pg_temp.ppl('amount', 'Anas=20000', 'Guest=10000'),
               pg_temp.ppl('value', 'Babu=15000', 'Anas=15000'))) $$, 'several payers, somebody left out');
select lives_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Deposit back', 3000, 'percent', pg_temp.ppl('amount', 'Anas=3000'),
               pg_temp.ppl('value', 'Babu=5000', 'Anas=5000'), 'refund')) $$, 'a refund');
select is((public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'total')::bigint, 37000::bigint, 'a refund lowers the total');
select is((select sum((b ->> 'net')::bigint) from jsonb_array_elements(
  public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) -> 'balances') b), 0::numeric, 'balances add up to zero');
-- Babu: paid 100.00, shares 15000 - 1500 + a third. Anas: 20000 - 3000 paid, 13500 + a third.
select is((pg_temp.net(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t'))) ->> 'Guest')::bigint
          + (select (s ->> 'amount')::bigint from jsonb_array_elements(private_e.x -> 'splits') s
              where (s ->> 'member')::uuid = pg_temp.mid('Guest')), 10000::bigint, 'Guest: paid minus share')
  from (select e as x from jsonb_array_elements(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) -> 'expenses') e
         where e ->> 'description' = 'Fuel') private_e;
select is((select my_net from public.my_group_balances(pg_temp.r('g')) where trip_id = pg_temp.r('t')),
          (pg_temp.net(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t'))) ->> 'Babu')::bigint, 'my balance on the group screen');
select is(public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'fewest_proven', 'true', 'with a proven plan');
select ok(not public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t'))::text like '%00000000-0000-4000-b500%', 'no account ids');

-- Refused input
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=999'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '22023', null, 'payments must add up to the amount');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1500', 'Anas=-500'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '22023', null, 'no negative payments');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), pg_temp.ppl('value', 'Babu=1', 'Carl=1'))) $$,
  'P0002', null, 'somebody not on the trip cannot be charged');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), pg_temp.ppl('value', 'Dev=1'))) $$,
  'P0002', null, 'nor somebody from another group');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), null)) $$, '22023', null, 'say who shares it');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data(' ', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '23514', null, 'say what it was');
select is((select count(*)::int from public.preview_group_split(1000, 'equal', pg_temp.ppl('value', 'Babu=1', 'Anas=1'))), 2, 'preview');

-- The general ledger is separate.
select lives_ok($$ select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Cool box', 9000, 'shares', pg_temp.ppl('amount', 'Babu=9000'), pg_temp.ppl('value', 'Babu=1', 'Carl=2'))) $$,
  'a general cost');
select is(pg_temp.net(public.get_group_ledger(pg_temp.r('g'))), '{"Babu": 6000, "Carl": -6000}'::jsonb, 'has its own balances');
select is((public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'expense_count')::int, 3, 'the trip is not touched');
select throws_ok($$ select public.update_group_trip(pg_temp.r('t'), 1, 'Kingfish', '2027-01-09 02:00+00', null, 'Asia/Dubai',
  array[pg_temp.mid('Babu'), pg_temp.mid('Anas')]) $$, '55006', null, 'somebody with expenses stays on the trip');
reset role;

-- Carl is in the group but not on the trip.
select pg_temp.act('c');
set local role authenticated;
select is((public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'expense_count')::int, 3, 'members can read a trip''s expenses');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '42501', null, 'but not add to a trip they are not on');
select throws_ok($$ select public.update_group_expense(pg_temp.r('e1'), 1,
  pg_temp.data('Fuel', 1, 'equal', pg_temp.ppl('amount', 'Babu=1'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '42501', null, 'or change somebody else''s');
select throws_ok($$ select public.delete_group_expense(pg_temp.r('e1'), 1) $$, '42501', null, 'or delete it');
select throws_ok($$ select public.flag_group_expense(pg_temp.r('e1'), 'Not fair') $$, '42501', null,
  'or challenge what does not involve them');
select throws_ok($$ select * from public.group_expenses $$, '42501', null, 'tables are closed');
select throws_ok($$ select * from public.group_history $$, '42501', null, 'history too');
reset role;

-- Anas is charged and disagrees.
select pg_temp.act('a');
set local role authenticated;
insert into refs (name, id) values ('f', public.flag_group_expense(pg_temp.r('e1'), 'Only 80 litres'));
select is(public.flag_group_expense(pg_temp.r('e1'), 'Again'), pg_temp.r('f'), 'one open flag per person');
select is((select e #>> '{flags,0,reason}' from jsonb_array_elements(
  public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) -> 'expenses') e where (e ->> 'id')::uuid = pg_temp.r('e1')),
  'Only 80 litres', 'everybody sees it');
reset role;
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select public.settle_expense_flag(pg_temp.r('f')) $$, '22023', null, 'the organiser must say why');
select lives_ok($$ select public.settle_expense_flag(pg_temp.r('f'), 'Receipt checked') $$, 'the organiser settles it');
select is((select e -> 'flags' from jsonb_array_elements(
  public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) -> 'expenses') e where (e ->> 'id')::uuid = pg_temp.r('e1')),
  '[]'::jsonb, 'and it is gone');

-- Changing and deleting
select is(public.update_group_expense(pg_temp.r('e1'), 1,
  pg_temp.data('Fuel, 80 l', 8000, 'equal', pg_temp.ppl('amount', 'Babu=8000'), pg_temp.ppl('value', 'Babu=1', 'Anas=1'))), 2,
  'the author changes it');
select throws_ok($$ select public.update_group_expense(pg_temp.r('e1'), 1,
  pg_temp.data('Fuel', 1, 'equal', pg_temp.ppl('amount', 'Babu=1'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '40001', null, 'an old version is refused');
reset role;
select pg_temp.act('a');
set local role authenticated;
select lives_ok($$ select public.delete_group_expense(pg_temp.r('e1'), 2) $$, 'an admin may delete it');
select is((public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) ->> 'total')::bigint, 27000::bigint, 'and it no longer counts');
select throws_ok($$ select public.flag_group_expense(pg_temp.r('e1'), 'Too late') $$, 'P0002', null, 'a deleted expense is over');
select throws_ok($$ select public.add_named_group_member(pg_temp.r('other'), 'X') $$, 'P0002', null, 'another group stays closed');
select throws_ok($$ select public.get_group_ledger(pg_temp.r('other')) $$, 'P0002', null, 'its expenses too');
select throws_ok($$ select public.get_group_ledger(pg_temp.r('other'), pg_temp.r('t')) $$, 'P0002', null, 'with any trip id');
reset role;
select is((select string_agg(action, ',' order by id) from public.group_history where expense_id = pg_temp.r('e1')),
  'expense_added,flag_raised,flag_settled,expense_changed,expense_deleted', 'the history has every step');
select is((select detail ->> 'amount' from public.group_history where expense_id = pg_temp.r('e1') and action = 'expense_added'),
  '10000', 'with the amounts as they were');

select pg_temp.act('d');
set local role authenticated;
select throws_ok($$ select public.get_group_ledger(pg_temp.r('g'), pg_temp.r('t')) $$, 'P0002', null, 'a stranger reads nothing');
select throws_ok($$ select public.my_group_balances(pg_temp.r('g')) $$, 'P0002', null, 'no balances');
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), null, gen_random_uuid(),
  pg_temp.data('Ice', 1, 'equal', pg_temp.ppl('amount', 'Dev=1'), pg_temp.ppl('value', 'Dev=1'))) $$, 'P0002', null, 'and adds nothing');
select throws_ok($$ select public.create_group_expense(pg_temp.r('other'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1, 'equal', pg_temp.ppl('amount', 'Dev=1'), pg_temp.ppl('value', 'Dev=1'))) $$, 'P0002', null,
  'nor mixes two groups');
reset role;

-- Closed ledger
update public.group_ledgers set state = 'finalised' where trip_id = pg_temp.r('t');
select pg_temp.act('b');
set local role authenticated;
select throws_ok($$ select public.create_group_expense(pg_temp.r('g'), pg_temp.r('t'), gen_random_uuid(),
  pg_temp.data('Ice', 1000, 'equal', pg_temp.ppl('amount', 'Babu=1000'), pg_temp.ppl('value', 'Babu=1'))) $$,
  '55000', null, 'nothing is added to closed expenses');
reset role;

-- Deleting an account keeps everyone's numbers.
create temp table before_delete on commit drop as
  select b.* from public.group_ledgers l, private.ledger_balances(l.id) b where l.group_id = pg_temp.r('g');
select is((select jsonb_array_length(x -> 'expenses') from jsonb_array_elements(
  (select private.export_my_groups('00000000-0000-4000-b500-00000000000b'))) x), 3, 'the export has my expenses');
delete from auth.users where id = '00000000-0000-4000-b500-00000000000b';
select results_eq(
  $$ select b.member_id, b.net from public.group_ledgers l, private.ledger_balances(l.id) b where l.group_id = pg_temp.r('g') order by 1, 2 $$,
  $$ select member_id, net from before_delete order by 1, 2 $$, 'balances stay after an account is deleted');

-- Switched off
update public.feature_flags set enabled = false where key = 'groups.expenses';
select pg_temp.act('a');
set local role authenticated;
select throws_ok($$ select public.get_group_ledger(pg_temp.r('g')) $$, '55000', null, 'nothing works while switched off');
reset role;
-- Nobody is left: the group and all its money records go together.
delete from auth.users where id in ('00000000-0000-4000-b500-00000000000a', '00000000-0000-4000-b500-00000000000c');
set constraints all immediate;
select is((select count(*)::int from public.group_expenses where group_id = pg_temp.r('g')), 0, 'the last account takes the records with it');

select * from finish();
rollback;
