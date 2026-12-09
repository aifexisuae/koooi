-- S10-04 ledger and refunds (placeholder rules): a paid order writes one
-- sale row per item at the snapshotted rate, rounded half up; a shop rate
-- overrides the default; managers (not counter staff, not other shops)
-- request refunds; nothing reverses until the provider confirms; refunds
-- never exceed what was paid; one refund at a time; replayed refund events
-- have one effect; restock is optional; a full refund marks the order
-- refunded; the ledger is append-only and its tables are closed; deleting
-- accounts keeps the records but drops the people.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(29);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a360-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a360-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a360-00000000000c', 'buyer-c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a360-00000000000e', 'counter-a@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon, service_role;

select pg_temp.claims('00000000-0000-4000-a360-00000000000a');
set local role authenticated;
insert into refs values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
select pg_temp.claims('00000000-0000-4000-a360-00000000000b');
set local role authenticated;
insert into refs values ('b', public.apply_shop('Alappuzha Bait Point', 'IN-KL-ALP', 'Boat jetty road, Alappuzha'));
reset role;
update public.shops set state = 'verified';
insert into public.shop_staff (shop_id, user_id, role)
  values ((select id from refs where name = 'a'), '00000000-0000-4000-a360-00000000000e', 'counter');
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');

select pg_temp.claims('00000000-0000-4000-a360-00000000000a');
set local role authenticated;
insert into refs values ('p', public.save_product((select id from refs where name = 'a'), null,
  '{"en": {"name": "Braided line"}, "ml": {"name": "ബ്രെയ്ഡഡ് ലൈൻ"}}'::jsonb));
insert into refs values ('v1', public.save_variant((select id from refs where name = 'p'), null, '150 m', 45000));
insert into refs values ('v2', public.save_variant((select id from refs where name = 'p'), null, 'Sample', 333));
do $do$ begin
  perform public.set_product_state((select id from refs where name = 'p'), 'active');
  perform public.adjust_stock((select id from refs where name = 'v1'), 10);
  perform public.adjust_stock((select id from refs where name = 'v2'), 10);
end $do$;
reset role;

-- C buys 2 x 450.00 and 1 x 3.33 and pays (mock).
create function pg_temp.buy_and_pay(p_key uuid) returns uuid language plpgsql as $$
declare v_order uuid; v_pay uuid;
begin
  perform pg_temp.claims('00000000-0000-4000-a360-00000000000c');
  set local role authenticated;
  select order_id into v_order from public.checkout((select id from refs where name = 'a'), jsonb_build_array(
    jsonb_build_object('variant_id', (select id from refs where name = 'v1'), 'qty', 2),
    jsonb_build_object('variant_id', (select id from refs where name = 'v2'), 'qty', 1)), p_key);
  select payment_id into v_pay from public.start_payment(v_order);
  reset role;
  perform public.record_payment_event('mock', 'evt_pay_' || v_order, 'payment.captured', v_pay, 'ref_' || v_order,
    90333, 'INR', repeat('a', 64));
  return v_order;
end $$;

insert into refs values ('o1', pg_temp.buy_and_pay('00000000-0000-4000-a360-000000000101'));
select is((select count(*)::int from public.commission_ledger where order_id = (select id from refs where name = 'o1') and entry_type = 'sale'), 2,
  'one sale row per item');
select is((select commission_bps from public.orders where id = (select id from refs where name = 'o1')), 500,
  'the default placeholder rate is snapshotted');
select is((select sum(commission_minor)::bigint from public.commission_ledger where order_id = (select id from refs where name = 'o1')), 4517::bigint,
  'commission is 5% rounded half up per item (4500 + 17)');
select is((select sum(seller_minor)::bigint from public.commission_ledger where order_id = (select id from refs where name = 'o1')), 85816::bigint,
  'the seller share is the rest');

-- A shop agreement overrides the default for later orders only.
insert into public.shop_commission_rates (shop_id, rate_bps, effective_from)
  values ((select id from refs where name = 'a'), 300, now() - interval '1 second');
insert into refs values ('o2', pg_temp.buy_and_pay('00000000-0000-4000-a360-000000000102'));
select is((select commission_bps from public.orders where id = (select id from refs where name = 'o2')), 300,
  'the shop rate applies to new orders');
select is((select commission_bps from public.orders where id = (select id from refs where name = 'o1')), 500,
  'earlier orders keep their rate');

-- Who may refund.
select pg_temp.claims('00000000-0000-4000-a360-00000000000e');
set local role authenticated;
select throws_ok($$ select * from public.request_refund((select id from refs where name = 'o1'), null, 'damaged') $$,
  '42501', null, 'counter staff cannot refund');
reset role;
select pg_temp.claims('00000000-0000-4000-a360-00000000000b');
set local role authenticated;
select throws_ok($$ select * from public.request_refund((select id from refs where name = 'o1'), null, 'damaged') $$,
  '42501', null, 'another shop cannot refund');
reset role;
select pg_temp.claims('00000000-0000-4000-a360-00000000000c');
set local role authenticated;
select throws_ok($$ select * from public.request_refund((select id from refs where name = 'o1'), null, 'changed my mind') $$,
  '42501', null, 'buyers cannot refund themselves');
select throws_ok($$ select * from public.commission_ledger $$, '42501', null, 'ledger table is closed');
select throws_ok($$ select * from public.refunds $$, '42501', null, 'refunds table is closed');
select throws_ok($$ select * from public.shop_commission_rates $$, '42501', null, 'rates table is closed');
reset role;

-- Owner A refunds one of the two lines, with restock.
insert into refs select 'i1', i.id from public.order_items i
 where i.order_id = (select id from refs where name = 'o1') and i.unit_price_minor = 45000;
select pg_temp.claims('00000000-0000-4000-a360-00000000000a');
set local role authenticated;
select throws_ok(format($$ select * from public.request_refund(%L, '[{"item_id": "%s", "qty": 3}]', 'damaged spool') $$,
  (select id from refs where name = 'o1'), (select id from refs where name = 'i1')), '23514', null,
  'cannot refund more units than were bought');
insert into refs select 'r1', refund_id from public.request_refund((select id from refs where name = 'o1'),
  jsonb_build_array(jsonb_build_object('item_id', (select id from refs where name = 'i1'), 'qty', 1)), 'damaged spool', true);
select throws_ok($$ select * from public.request_refund((select id from refs where name = 'o1'), null, 'second try') $$,
  '55000', null, 'one refund at a time');
reset role;
select is((select count(*)::int from public.commission_ledger where entry_type = 'refund'), 0,
  'nothing reverses before the provider confirms');

set local role service_role;
select is(public.record_refund_event('mock', 'evt_r1', 'refund.succeeded', (select id from refs where name = 'r1'),
  'rf_1', 45000, repeat('b', 64)), 'refunded', 'the provider confirms the refund');
select is(public.record_refund_event('mock', 'evt_r1', 'refund.succeeded', (select id from refs where name = 'r1'),
  'rf_1', 45000, repeat('b', 64)), 'duplicate', 'a replayed refund event is ignored');
select is(public.record_refund_event('mock', 'evt_r1b', 'refund.succeeded', (select id from refs where name = 'r1'),
  'rf_1', 45000, repeat('c', 64)), 'ignored', 'a second confirmation changes nothing');
reset role;
select is((select commission_minor from public.commission_ledger where refund_id = (select id from refs where name = 'r1')), -2250::bigint,
  'half the line reverses half its commission');
select is((select on_hand from public.inventory where variant_id = (select id from refs where name = 'v1')), 7,
  'the refunded unit goes back on the shelf');
select is((select state from public.orders where id = (select id from refs where name = 'o1')), 'paid',
  'a partial refund keeps the order open');

-- Refund the rest without restock: the order is refunded and nets to zero.
select pg_temp.claims('00000000-0000-4000-a360-00000000000a');
set local role authenticated;
insert into refs select 'r2', refund_id from public.request_refund((select id from refs where name = 'o1'), null, 'shop cancelled');
reset role;
select is((select amount_minor from public.refunds where id = (select id from refs where name = 'r2')), 45333::bigint,
  'the rest is what is still refundable');
set local role service_role;
select is(public.record_refund_event('mock', 'evt_r2', 'refund.succeeded', (select id from refs where name = 'r2'),
  'rf_2', 45333, repeat('d', 64)), 'refunded', 'the second refund is confirmed');
reset role;
select is((select state from public.orders where id = (select id from refs where name = 'o1')), 'refunded',
  'a fully refunded order is marked refunded');
select is((select sum(commission_minor)::bigint || '/' || sum(seller_minor)::bigint from public.commission_ledger
            where order_id = (select id from refs where name = 'o1')), '0/0', 'the ledger nets to zero');

select pg_temp.claims('00000000-0000-4000-a360-00000000000a');
set local role authenticated;
select is((select gross_minor from public.shop_finance((select id from refs where name = 'a'), current_date, current_date)),
  180666::bigint, 'the shop sees its gross sales');
reset role;
select throws_ok($$ delete from public.commission_ledger $$, '42501', null, 'ledger rows cannot be deleted');

-- Right to erasure: deleting the buyer and the shop owner still works; the
-- money and stock records stay, without the people.
select lives_ok($$ delete from auth.users where id in ('00000000-0000-4000-a360-00000000000a', '00000000-0000-4000-a360-00000000000c') $$,
  'buyer and staff accounts can be deleted');
select is((select count(*)::int from public.inventory_movements where by_user is not null)
          + (select count(*)::int from public.orders where buyer_id is not null), 0,
  'the records stay without the people');

select * from finish();
rollback;
