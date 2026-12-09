-- S10-01 commerce catalogue: managers write products and prices, verified
-- shops publish (ml + en names, a price), staff count stock but never below
-- what is reserved, the movement log is append-only, shop B cannot read or
-- change shop A, tables stay closed, guests see in stock / out of stock
-- only, and the commerce flag hides the catalogue.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(26);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a330-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a330-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a330-00000000000c', 'counter-a@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

select pg_temp.claims('00000000-0000-4000-a330-00000000000a');
set local role authenticated;
insert into refs values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
select pg_temp.claims('00000000-0000-4000-a330-00000000000b');
set local role authenticated;
insert into refs values ('b', public.apply_shop('Alappuzha Bait Point', 'IN-KL-ALP', 'Boat jetty road, Alappuzha'));
reset role;
insert into public.shop_staff (shop_id, user_id, role)
  values ((select id from refs where name = 'a'), '00000000-0000-4000-a330-00000000000c', 'counter');
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');

-- Owner A drafts a product with a variant.
select pg_temp.claims('00000000-0000-4000-a330-00000000000a');
set local role authenticated;
insert into refs values ('p', public.save_product((select id from refs where name = 'a'), null,
  '{"en": {"name": "Braided line 20 lb", "description": "150 m spool"}}'::jsonb, true, false));
insert into refs values ('v', public.save_variant((select id from refs where name = 'p'), null, '150 m', 45000, 'BL-20-150'));
select throws_ok($$ select public.set_product_state((select id from refs where name = 'p'), 'active') $$, '42501', null,
  'unverified shops cannot sell');
select throws_ok($$ select * from public.products $$, '42501', null, 'products table is closed');
select throws_ok($$ select * from public.product_variants $$, '42501', null, 'variants table is closed');
select throws_ok($$ select * from public.inventory $$, '42501', null, 'inventory table is closed');
select throws_ok($$ select * from public.inventory_movements $$, '42501', null, 'movement log is closed');
select throws_ok($$ select public.save_variant((select id from refs where name = 'p'), null, 'Free', 0) $$, '23514', null,
  'prices must be positive');
reset role;
update public.shops set state = 'verified' where id = (select id from refs where name = 'a');

select pg_temp.claims('00000000-0000-4000-a330-00000000000a');
set local role authenticated;
select throws_ok($$ select public.set_product_state((select id from refs where name = 'p'), 'active') $$, '23514', null,
  'publishing needs Malayalam and English names');
do $do$ begin perform public.save_product((select id from refs where name = 'a'), (select id from refs where name = 'p'),
  '{"en": {"name": "Braided line 20 lb"}, "ml": {"name": "ബ്രെയ്ഡഡ് ലൈൻ 20 lb"}}'::jsonb, true, false); end $do$;
select lives_ok($$ select public.set_product_state((select id from refs where name = 'p'), 'active') $$,
  'the verified shop publishes');
reset role;

-- Guests see the product as out of stock until stock is counted in.
set local role anon;
select is((select name from public.list_products('ml')), 'ബ്രെയ്ഡഡ് ലൈൻ 20 lb', 'Malayalam readers get the Malayalam name');
select is((select name from public.list_products('ar')), 'Braided line 20 lb', 'other languages fall back to English');
select is((select (variants -> 0 ->> 'in_stock')::boolean from public.list_products('en')), false, 'no stock shows out of stock');
select is((select variants -> 0 -> 'on_hand' from public.list_products('en')), null, 'guests never see stock counts');
select throws_ok($$ select public.adjust_stock((select id from refs where name = 'v'), 5) $$, '42501', null,
  'guests cannot count stock');
reset role;

-- Counter staff count stock in but cannot change prices.
select pg_temp.claims('00000000-0000-4000-a330-00000000000c');
set local role authenticated;
select is(public.adjust_stock((select id from refs where name = 'v'), 5, 'delivery from wholesaler'), 5,
  'counter staff count stock in');
select throws_ok($$ select public.save_variant((select id from refs where name = 'p'), (select id from refs where name = 'v'), '150 m', 1) $$,
  '42501', null, 'counter staff cannot change prices');
reset role;
set local role anon;
select is((select (variants -> 0 ->> 'in_stock')::boolean from public.list_products('en')), true, 'counted stock shows in stock');
reset role;

-- Stock never drops below what open checkouts hold.
update public.inventory set reserved = 3 where variant_id = (select id from refs where name = 'v');
select pg_temp.claims('00000000-0000-4000-a330-00000000000a');
set local role authenticated;
select throws_ok($$ select public.adjust_stock((select id from refs where name = 'v'), -3) $$, '23514', null,
  'stock cannot drop below reserved');
select is(public.adjust_stock((select id from refs where name = 'v'), -2, 'damaged'), 3, 'stock can drop to reserved');
select is((select (variants -> 0 ->> 'reserved')::int from public.shop_products((select id from refs where name = 'a'))), 3,
  'staff see reserved stock');
reset role;
select throws_ok($$ update public.inventory_movements set delta = 100 $$, '42501', null, 'movement log cannot be changed');
select throws_ok($$ delete from public.inventory_movements $$, '42501', null, 'movement log cannot be deleted');
select is((select count(*)::int from public.inventory_movements where variant_id = (select id from refs where name = 'v')), 2,
  'each stock change is logged');

-- Shop B cannot touch A's products.
select pg_temp.claims('00000000-0000-4000-a330-00000000000b');
set local role authenticated;
select throws_ok($$ select * from public.shop_products((select id from refs where name = 'a')) $$, '42501', null,
  'another shop cannot list the products');
select throws_ok($$ select public.adjust_stock((select id from refs where name = 'v'), 100) $$, '42501', null,
  'another shop cannot change stock');
select throws_ok($$ select public.set_product_state((select id from refs where name = 'p'), 'archived') $$, '42501', null,
  'another shop cannot archive the product');
reset role;

-- Flag off hides the catalogue.
update public.feature_flags set enabled = false where key = 'commerce.checkout';
set local role anon;
select is((select count(*)::int from public.list_products('en')), 0, 'commerce flag off hides the catalogue');
reset role;

select * from finish();
rollback;
