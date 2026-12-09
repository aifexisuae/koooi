-- S10-02 orders and stock holds: checkout is signed-in only and flag-gated,
-- retries with the same key return the same order, prices are snapshotted,
-- a short line fails the whole checkout (no partial holds), items from
-- another shop are refused, cancelling or expiry gives held stock back
-- exactly once, only the service role runs expiry, buyers see only their
-- own orders, shops see only their own paid orders and move them along in
-- order, tables are closed and the event log is append-only.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(32);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a340-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000c', 'buyer-c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000d', 'buyer-d@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon, service_role;

-- Two verified shops, each with a product in stock.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
insert into refs values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000b');
set local role authenticated;
insert into refs values ('b', public.apply_shop('Alappuzha Bait Point', 'IN-KL-ALP', 'Boat jetty road, Alappuzha'));
reset role;
update public.shops set state = 'verified';
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');

select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
insert into refs values ('pa', public.save_product((select id from refs where name = 'a'), null,
  '{"en": {"name": "Braided line"}, "ml": {"name": "ബ്രെയ്ഡഡ് ലൈൻ"}}'::jsonb));
insert into refs values ('v1', public.save_variant((select id from refs where name = 'pa'), null, '150 m', 45000));
insert into refs values ('v2', public.save_variant((select id from refs where name = 'pa'), null, '300 m', 80000));
do $do$ begin
  perform public.set_product_state((select id from refs where name = 'pa'), 'active');
  perform public.adjust_stock((select id from refs where name = 'v1'), 3);
  perform public.adjust_stock((select id from refs where name = 'v2'), 1);
end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000b');
set local role authenticated;
insert into refs values ('pb', public.save_product((select id from refs where name = 'b'), null,
  '{"en": {"name": "Prawn bait"}, "ml": {"name": "ചെമ്മീൻ ഇര"}}'::jsonb));
insert into refs values ('vb', public.save_variant((select id from refs where name = 'pb'), null, '250 g', 12000));
do $do$ begin
  perform public.set_product_state((select id from refs where name = 'pb'), 'active');
  perform public.adjust_stock((select id from refs where name = 'vb'), 10);
end $do$;
reset role;

create function pg_temp.items(variadic p text[]) returns jsonb language sql as $$
  select jsonb_agg(jsonb_build_object('variant_id', (select id from refs where name = split_part(x, ':', 1)),
                                      'qty', split_part(x, ':', 2)::int))
    from unnest(p) x;
$$;
grant execute on function pg_temp.items(text[]) to authenticated, anon;

-- Guests cannot check out.
set local role anon;
select throws_ok($$ select * from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:1'), gen_random_uuid()) $$,
  '42501', null, 'guests cannot check out');
reset role;

-- Buyer C checks out 2 x 150 m and 1 x 300 m.
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
insert into refs values ('key1', '00000000-0000-4000-a340-0000000000f1');
insert into refs select 'o1', order_id from public.checkout((select id from refs where name = 'a'),
  pg_temp.items('v1:2', 'v2:1'), '00000000-0000-4000-a340-0000000000f1');
select is((select total_minor from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:2', 'v2:1'),
  '00000000-0000-4000-a340-0000000000f1')), 170000::bigint, 'the total is computed on the server');
select is((select order_id from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:1'),
  '00000000-0000-4000-a340-0000000000f1')), (select id from refs where name = 'o1'), 'a retry with the same key returns the same order');
select throws_ok($$ select * from public.checkout((select id from refs where name = 'a'), pg_temp.items('v2:1'), gen_random_uuid()) $$,
  '23514', null, 'held stock cannot be sold twice');
select throws_ok($$ select * from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:1', 'v2:1'), gen_random_uuid()) $$,
  '23514', null, 'one short line fails the whole checkout');
select throws_ok($$ select * from public.checkout((select id from refs where name = 'a'), pg_temp.items('vb:1'), gen_random_uuid()) $$,
  '22023', null, 'items from another shop are refused');
select throws_ok($$ select * from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:0'), gen_random_uuid()) $$,
  '22023', null, 'quantities must be positive');
select throws_ok($$ select * from public.orders $$, '42501', null, 'orders table is closed');
select throws_ok($$ select * from public.order_items $$, '42501', null, 'order items table is closed');
select throws_ok($$ select * from public.reservations $$, '42501', null, 'reservations table is closed');
select throws_ok($$ select * from public.order_events $$, '42501', null, 'order events table is closed');
select is((select count(*)::int from public.my_orders()), 1, 'the buyer sees the order');
reset role;
select is((select reserved from public.inventory where variant_id = (select id from refs where name = 'v1')), 2,
  'stock is held for the failed attempts only once');
select is((select reserved from public.inventory where variant_id = (select id from refs where name = 'v2')), 1,
  'the failed checkout held nothing');

-- Price changes after checkout do not change the order.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
do $do$ begin perform public.save_variant((select id from refs where name = 'pa'), (select id from refs where name = 'v1'), '150 m', 99900); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
select is((select (j -> 'items' -> 0 ->> 'unit_price_minor')::bigint from public.my_orders() j), 45000::bigint,
  'the order keeps the price at checkout');
reset role;

-- Buyer D cannot see or cancel C's order.
select pg_temp.claims('00000000-0000-4000-a340-00000000000d');
set local role authenticated;
select is((select count(*)::int from public.my_orders()), 0, 'other buyers see none of it');
select throws_ok($$ select public.cancel_checkout((select id from refs where name = 'o1')) $$, 'P0002', null,
  'other buyers cannot cancel it');
insert into refs select 'o2', order_id from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:1'), gen_random_uuid());
select throws_ok($$ select public.expire_checkouts() $$, '42501', null, 'members cannot run the expiry worker');
reset role;

-- Shops do not see unpaid checkouts; staff cannot accept an unpaid order.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.shop_orders((select id from refs where name = 'a'))), 0,
  'unpaid checkouts stay out of the shop queue');
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o1'), 'accepted') $$, '55000', null,
  'unpaid orders cannot be accepted');
reset role;

-- C cancels: stock goes back once.
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
select lives_ok($$ select public.cancel_checkout((select id from refs where name = 'o1')) $$, 'the buyer cancels');
select throws_ok($$ select public.cancel_checkout((select id from refs where name = 'o1')) $$, '55000', null,
  'a cancelled order cannot be cancelled again');
reset role;
select is((select reserved from public.inventory where variant_id = (select id from refs where name = 'v2')), 0,
  'cancelling releases held stock');

-- D's checkout expires; the worker releases it exactly once.
update public.orders set expires_at = now() - interval '1 minute' where id = (select id from refs where name = 'o2');
set local role service_role;
select is(public.expire_checkouts(), 1, 'the worker expires the stale checkout');
select is(public.expire_checkouts(), 0, 'running it again changes nothing');
reset role;
select is((select reserved from public.inventory where variant_id = (select id from refs where name = 'v1')), 0,
  'expiry releases held stock once');

-- A paid order moves through the shop in order (payment itself is S10-03).
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
insert into refs select 'o3', order_id from public.checkout((select id from refs where name = 'a'), pg_temp.items('v1:1'), gen_random_uuid());
reset role;
select private.order_transition((select id from refs where name = 'o3'), array['pending_payment'], 'paid', 'provider');
select private.sell_holds((select id from refs where name = 'o3'));
select is((select on_hand from public.inventory where variant_id = (select id from refs where name = 'v1')), 2,
  'a paid order takes the stock');

select pg_temp.claims('00000000-0000-4000-a340-00000000000b');
set local role authenticated;
select throws_ok($$ select * from public.shop_orders((select id from refs where name = 'a')) $$, '42501', null,
  'another shop cannot list the orders');
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o3'), 'accepted') $$, '42501', null,
  'another shop cannot accept the order');
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o3'), 'collected') $$, '55000', null,
  'steps cannot be skipped');
select lives_ok($$ select public.set_order_state((select id from refs where name = 'o3'), 'accepted');
                   select public.set_order_state((select id from refs where name = 'o3'), 'ready', 'packed at counter') $$,
  'the shop accepts and readies the order');
reset role;
select throws_ok($$ delete from public.order_events $$, '42501', null, 'order events cannot be deleted');

select * from finish();
rollback;
