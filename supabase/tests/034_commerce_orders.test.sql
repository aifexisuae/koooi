-- S10-02 orders (reserve online, pay at the shop): ordering is signed-in
-- only and flag-gated, retries with the same key return the same order,
-- prices are snapshotted, a short line fails the whole order (no partial
-- holds), items from another shop are refused, cancel / decline / expiry
-- give held stock back exactly once, collection sells it, only the service
-- role runs expiry, buyers see only their own orders, shops see and move
-- only their own orders in order, admins need MFA, tables are closed and
-- the event log is append-only.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(42);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a340-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000c', 'buyer-c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-00000000000d', 'buyer-d@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a340-0000000000f1', 'admin@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a340-0000000000f1', 'admin', 'test admin');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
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
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.orders');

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

create function pg_temp.held(p_name text) returns integer language sql as $$
  select reserved from public.inventory where variant_id = (select id from refs where name = p_name);
$$;

-- Guests cannot order.
set local role anon;
select throws_ok($$ select * from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:1'), gen_random_uuid()) $$,
  '42501', null, 'guests cannot order');
reset role;

-- Buyer C orders 2 x 150 m and 1 x 300 m.
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
insert into refs select 'o1', order_id from public.place_order((select id from refs where name = 'a'),
  pg_temp.items('v1:2', 'v2:1'), '00000000-0000-4000-a340-0000000000f1');
select is((select total_minor from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:2', 'v2:1'),
  '00000000-0000-4000-a340-0000000000f1')), 170000::bigint, 'the total is computed on the server');
select is((select order_id from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:1'),
  '00000000-0000-4000-a340-0000000000f1')), (select id from refs where name = 'o1'), 'a retry with the same key returns the same order');
select throws_ok($$ select * from public.place_order((select id from refs where name = 'a'), pg_temp.items('v2:1'), gen_random_uuid()) $$,
  '23514', null, 'held stock cannot be ordered twice');
select throws_ok($$ select * from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:1', 'v2:1'), gen_random_uuid()) $$,
  '23514', null, 'one short line fails the whole order');
select throws_ok($$ select * from public.place_order((select id from refs where name = 'a'), pg_temp.items('vb:1'), gen_random_uuid()) $$,
  '22023', null, 'items from another shop are refused');
select throws_ok($$ select * from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:0'), gen_random_uuid()) $$,
  '22023', null, 'quantities must be positive');
select throws_ok($$ select * from public.orders $$, '42501', null, 'orders table is closed');
select throws_ok($$ select * from public.order_items $$, '42501', null, 'order items table is closed');
select throws_ok($$ select * from public.reservations $$, '42501', null, 'reservations table is closed');
select throws_ok($$ select * from public.order_events $$, '42501', null, 'order events table is closed');
select is((select count(*)::int from public.my_orders()), 1, 'the buyer sees the order');
select is((select (j ->> 'pay_at_shop')::boolean from public.my_orders() j), true, 'the order says to pay at the shop');
reset role;
select is(pg_temp.held('v1'), 2, 'failed attempts held nothing extra');
select is(pg_temp.held('v2'), 1, 'the failed order held nothing');

-- Price changes after ordering do not change the order.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
do $do$ begin perform public.save_variant((select id from refs where name = 'pa'), (select id from refs where name = 'v1'), '150 m', 99900); end $do$;
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
select is((select (j -> 'items' -> 0 ->> 'unit_price_minor')::bigint from public.my_orders() j), 45000::bigint,
  'the order keeps the price it was placed at');
reset role;

-- Buyer D cannot see or cancel C's order; members cannot run expiry.
select pg_temp.claims('00000000-0000-4000-a340-00000000000d');
set local role authenticated;
select is((select count(*)::int from public.my_orders()), 0, 'other buyers see none of it');
select throws_ok($$ select public.cancel_order((select id from refs where name = 'o1')) $$, 'P0002', null,
  'other buyers cannot cancel it');
insert into refs select 'o2', order_id from public.place_order((select id from refs where name = 'a'), pg_temp.items('v1:1'), gen_random_uuid());
select throws_ok($$ select public.expire_orders() $$, '42501', null, 'members cannot run the expiry worker');
reset role;

-- Shop B cannot see or move A's orders.
select pg_temp.claims('00000000-0000-4000-a340-00000000000b');
set local role authenticated;
select throws_ok($$ select * from public.shop_orders((select id from refs where name = 'a')) $$, '42501', null,
  'another shop cannot list the orders');
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o1'), 'accepted') $$, '42501', null,
  'another shop cannot accept the order');
reset role;

-- Shop A: new orders come first; steps cannot be skipped; declining needs a reason.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.shop_orders((select id from refs where name = 'a'), 'placed')), 2,
  'the shop sees new orders');
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o1'), 'collected') $$, '55000', null,
  'steps cannot be skipped');
select throws_ok($$ select public.set_order_state((select id from refs where name = 'o2'), 'declined') $$, '22023', null,
  'declining needs a reason');
select lives_ok($$ select public.set_order_state((select id from refs where name = 'o2'), 'declined', 'Sold out at the counter') $$,
  'the shop declines with a reason');
reset role;
select is(pg_temp.held('v1'), 2, 'declining releases its stock');

-- C cannot cancel once the order is ready; collection sells the stock.
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
select lives_ok($$ select public.set_order_state((select id from refs where name = 'o1'), 'accepted');
                   select public.set_order_state((select id from refs where name = 'o1'), 'ready', 'packed at counter') $$,
  'the shop accepts and readies the order');
reset role;
select ok((select expires_at > now() + interval '2 days' from public.orders where id = (select id from refs where name = 'o1')),
  'ready restarts the pickup window');
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
select throws_ok($$ select public.cancel_order((select id from refs where name = 'o1')) $$, '55000', null,
  'a ready order cannot be cancelled by the buyer');
reset role;
select pg_temp.claims('00000000-0000-4000-a340-00000000000a');
set local role authenticated;
select lives_ok($$ select public.set_order_state((select id from refs where name = 'o1'), 'collected') $$,
  'the angler collects and pays at the shop');
reset role;
select is((select on_hand || '/' || reserved from public.inventory where variant_id = (select id from refs where name = 'v1')), '1/0',
  'collection sells the stock');

-- C cancels a new order: stock goes back once.
select pg_temp.claims('00000000-0000-4000-a340-00000000000c');
set local role authenticated;
insert into refs select 'o3', order_id from public.place_order((select id from refs where name = 'b'), pg_temp.items('vb:4'), gen_random_uuid());
select lives_ok($$ select public.cancel_order((select id from refs where name = 'o3')) $$, 'the buyer cancels');
select throws_ok($$ select public.cancel_order((select id from refs where name = 'o3')) $$, '55000', null,
  'a cancelled order cannot be cancelled again');
insert into refs select 'o4', order_id from public.place_order((select id from refs where name = 'b'), pg_temp.items('vb:2'), gen_random_uuid());
reset role;
select is(pg_temp.held('vb'), 2, 'cancelling releases held stock');

-- An uncollected order expires; the worker releases it exactly once.
update public.orders set expires_at = now() - interval '1 minute' where id = (select id from refs where name = 'o4');
set local role service_role;
select is(public.expire_orders(), 1, 'the worker expires the uncollected order');
select is(public.expire_orders(), 0, 'running it again changes nothing');
reset role;
select is(pg_temp.held('vb'), 0, 'expiry releases held stock once');

-- Admin overview needs the admin role and a multi-factor session.
select pg_temp.claims('00000000-0000-4000-a340-0000000000f1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_orders(null, null, 'order review') $$, '42501', null, 'admins need MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a340-0000000000f1', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.admin_orders(null, null, 'order review')), 4, 'admins see orders across shops');
select is((select orders from public.admin_order_summary(current_date, current_date, 'order review') where state = 'collected'), 1,
  'admins see counts per shop and state');
reset role;
select throws_ok($$ delete from public.order_events $$, '42501', null, 'order events cannot be deleted');

-- Right to erasure: deleting the buyer and the shop owner still works; the
-- order and stock records stay, without the people.
select lives_ok($$ delete from auth.users where id in ('00000000-0000-4000-a340-00000000000a', '00000000-0000-4000-a340-00000000000c') $$,
  'buyer and staff accounts can be deleted');

select * from finish();
rollback;
