-- G2-01 Money engine: shares add up to the last minor unit, and the payment
-- plan clears everyone with the fewest payments (compared with a separate
-- brute-force search).
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(27);

create function pg_temp.id(n integer) returns uuid language sql immutable as $$
  select ('00000000-0000-4000-c300-' || lpad(n::text, 12, '0'))::uuid $$;
create function pg_temp.parts(p_amount bigint, p_method text, variadic p_values bigint[]) returns bigint[]
language sql as $$
  select array_agg(s.amount_minor order by s.member_id)
    from private.split_amounts(p_amount, p_method,
      (select jsonb_agg(jsonb_build_object('member', pg_temp.id(i::int), 'value', v))
         from unnest(p_values) with ordinality as x(v, i))) s $$;
create function pg_temp.plan(variadic p_net bigint[]) returns jsonb language sql as $$
  select private.fewest_payments(array_agg(pg_temp.id(i::int) order by i), array_agg(n order by i))
    from unnest(p_net) with ordinality as x(n, i) $$;
-- Applies a plan: everyone's balance must end at zero, all amounts positive.
create function pg_temp.clears(p_plan jsonb, variadic p_net bigint[]) returns boolean language sql as $$
  select coalesce((select min(amount) from jsonb_to_recordset(p_plan -> 'items') as y(amount bigint)), 1) > 0
     and not exists (
    select 1 from unnest(p_net) with ordinality as x(n, i)
     where n + coalesce((select sum(amount) from jsonb_to_recordset(p_plan -> 'items') as y("from" uuid, amount bigint)
                          where y."from" = pg_temp.id(i::int)), 0)
             - coalesce((select sum(amount) from jsonb_to_recordset(p_plan -> 'items') as y("to" uuid, amount bigint)
                          where y."to" = pg_temp.id(i::int)), 0) <> 0) $$;
-- Oracle: tries every possible way to pay one person off at a time.
create function pg_temp.brute(p_net bigint[]) returns integer language plpgsql as $$
declare
  v_first integer;
  v_best integer := 99;
  v_next bigint[];
  i integer;
begin
  select min(x.i) into v_first from unnest(p_net) with ordinality as x(n, i) where n <> 0;
  if v_first is null then return 0; end if;
  for i in v_first + 1..cardinality(p_net) loop
    if sign(p_net[i]) = -sign(p_net[v_first]) then
      v_next := p_net;
      v_next[i] := v_next[i] + v_next[v_first];
      v_next[v_first] := 0;
      v_best := least(v_best, 1 + pg_temp.brute(v_next));
    end if;
  end loop;
  return v_best;
end $$;

-- Shares
select is(pg_temp.parts(1000, 'equal', 1, 1, 1), array[334, 333, 333]::bigint[], 'the spare fils goes to one person');
select is(pg_temp.parts(2, 'equal', 1, 1, 1), array[1, 1, 0]::bigint[], 'an amount smaller than the group still adds up');
select is(pg_temp.parts(1000, 'exact', 250, 750), array[250, 750]::bigint[], 'exact amounts are kept');
select is(pg_temp.parts(1001, 'percent', 3333, 3333, 3334), array[334, 333, 334]::bigint[], 'percent: largest remainder');
select is(pg_temp.parts(1000, 'shares', 1, 2, 4), array[143, 286, 571]::bigint[], 'parts');
select is(pg_temp.parts(100000000000, 'shares', 1000, 999), array[50025012506, 49974987494]::bigint[], 'no overflow at the top');
select is((select count(*)::int from generate_series(1, 300) s,
             lateral (select 1 + (s * 7919) % 99991 as a, 1 + s % 7 as n) k,
             lateral (select sum(x.amount_minor) as t
                        from private.split_amounts(k.a, 'shares',
                          (select jsonb_agg(jsonb_build_object('member', pg_temp.id(i), 'value', 1 + (s * i) % 13))
                             from generate_series(1, k.n) i)) x) r
            where r.t <> k.a), 0, '300 mixed splits all add up');
select throws_ok($$ select pg_temp.parts(1000, 'exact', 250, 749) $$, '22023', null, 'exact amounts must add up');
select throws_ok($$ select pg_temp.parts(1000, 'percent', 5000, 4999) $$, '22023', null, 'percentages must be 100');
select throws_ok($$ select pg_temp.parts(1000, 'shares', 1, -1) $$, '22023', null, 'no negative parts');
select throws_ok($$ select pg_temp.parts(0, 'equal', 1) $$, '22023', null, 'no zero amounts');
select throws_ok($$ select * from private.split_amounts(100, 'equal', '[]') $$, '22023', null, 'somebody must share it');
select throws_ok($$ select * from private.split_amounts(100, 'equal', jsonb_build_array(
  jsonb_build_object('member', pg_temp.id(1)), jsonb_build_object('member', pg_temp.id(1)))) $$, '22023', null,
  'each person once');
select throws_ok($$ select * from private.split_amounts(100, 'exact', jsonb_build_array(
  jsonb_build_object('member', pg_temp.id(1), 'value', 100), jsonb_build_object('member', pg_temp.id(2)))) $$, '22023', null,
  'a missing value is refused');
select is(array[private.currency_decimals('AED'), private.currency_decimals('OMR'), private.currency_decimals('JPY')],
          array[2, 3, 0], 'decimals follow the currency');

-- Fewest payments
select is(pg_temp.plan(-10000, 0, 10000) -> 'items',
          jsonb_build_array(jsonb_build_object('from', pg_temp.id(1), 'to', pg_temp.id(3), 'amount', 10000)),
          'A owes B, B owes C: only A pays C');
select is(jsonb_array_length(pg_temp.plan(35000, 5000, -7000, -13000, -19000, -1000) -> 'items'), 5,
          'the six-person example needs five');
select ok(pg_temp.clears(pg_temp.plan(35000, 5000, -7000, -13000, -19000, -1000), 35000, 5000, -7000, -13000, -19000, -1000),
          'and it clears everybody');
select is(jsonb_array_length(pg_temp.plan(-7, 3, 5, 4, -5) -> 'items'), 3, 'better than biggest-pays-biggest');
select is(pg_temp.plan(0, 0), '{"items": [], "proven": true}'::jsonb, 'nothing owed, nothing to pay');
select is(private.fewest_payments(null, null), '{"items": [], "proven": true}'::jsonb, 'no expenses yet');
select throws_ok($$ select pg_temp.plan(5, -4) $$, 'XX000', null, 'balances that do not add up are refused');

create temp table cases on commit drop as
select s as id, (select array_agg(v order by i) from (
         select i, case when i < n then ((s * (i * i + 31) * 7919) % 15) - 7
                        else -(select sum(((s * (k * k + 31) * 7919) % 15) - 7) from generate_series(1, n - 1) k) end as v
           from generate_series(1, n) i) y)::bigint[] as net
  from generate_series(1, 250) s, lateral (select 3 + s % 5 as n) c;
select is((select count(*)::int from cases
            where jsonb_array_length(pg_temp.plan(variadic net) -> 'items') <> pg_temp.brute(net)), 0,
          '250 small groups: never more payments than the brute-force minimum');
select is((select count(*)::int from cases where not pg_temp.clears(pg_temp.plan(variadic net), variadic net)), 0,
          'and every plan clears everybody');

create temp table big on commit drop as
select n, (select array_agg(case when i < n then i * 101 + i * i else -(select sum(k * 101 + k * k) from generate_series(1, n - 1) k) end
                            order by i) from generate_series(1, n) i)::bigint[] as net
  from (values (16), (30)) v(n);
select ok((select (pg_temp.plan(variadic net) ->> 'proven')::boolean and pg_temp.clears(pg_temp.plan(variadic net), variadic net)
             from big where n = 16), '16 people: proven');
select ok((select not (pg_temp.plan(variadic net) ->> 'proven')::boolean and pg_temp.clears(pg_temp.plan(variadic net), variadic net)
             from big where n = 30), '30 people: valid, and labelled not proven');
select is(pg_temp.plan(variadic (select net from cases where id = 77)), pg_temp.plan(variadic (select net from cases where id = 77)),
          'the same balances always give the same plan');

select * from finish();
rollback;
