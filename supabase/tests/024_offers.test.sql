-- S7-03/04 offers and claims: managers write offers, verified shops publish
-- (ml + en needed); anglers claim once and get a code stored only as a
-- hash; counter staff redeem codes for their own shop only, exactly once;
-- expired or archived offers cannot be claimed or redeemed; wrong codes
-- are counted and pause the counter; clicks stay apart from sales.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(30);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'angler@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000d', 'angler2@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated, anon;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
insert into refs (name, id) values ('b', public.apply_shop('Alappuzha Bait Point', 'IN-KL-ALP', 'Boat jetty road, Alappuzha'));
reset role;
update public.feature_flags set enabled = true where key = 'shops.offers';

-- Owner A writes an offer in English only; publishing needs verification and ml + en.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('o', public.save_offer((select id from refs where name = 'a'), null,
  '{"en": {"title": "10% off lures", "terms": "One per customer"}}'::jsonb, 450, 500,
  now() - interval '1 hour', now() + interval '10 days', 'in_stock', 'pickup', true, 2, 7));
select throws_ok($$ select public.set_offer_state((select id from refs where name = 'o'), 'published') $$, '42501', null,
  'unverified shops cannot publish');
select throws_ok($$ select * from public.offers $$, '42501', null, 'offers table is closed');
select throws_ok($$ select * from public.offer_claims $$, '42501', null, 'claims table is closed');
select throws_ok($$ select * from public.offer_clicks $$, '42501', null, 'clicks table is closed');
reset role;
update public.shops set state = 'verified' where id = (select id from refs where name = 'a');
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select throws_ok($$ select public.set_offer_state((select id from refs where name = 'o'), 'published') $$, '23514', null,
  'publishing needs Malayalam and English titles');
do $do$ begin perform public.save_offer((select id from refs where name = 'a'), (select id from refs where name = 'o'),
  '{"en": {"title": "10% off lures", "terms": "One per customer"}, "ml": {"title": "ലൂറുകൾക്ക് 10% കിഴിവ്"}}'::jsonb, 450, 500,
  now() - interval '1 hour', now() + interval '10 days', 'in_stock', 'pickup', true, 2, 7); end $do$;
select lives_ok($$ select public.set_offer_state((select id from refs where name = 'o'), 'published') $$, 'the verified shop publishes');
reset role;

-- Shop B cannot touch A's offer.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select throws_ok($$ select public.set_offer_state((select id from refs where name = 'o'), 'archived') $$, '42501', null,
  'another shop cannot archive the offer');
select throws_ok($$ select public.save_offer((select id from refs where name = 'a'), (select id from refs where name = 'o'),
  '{"en": {"title": "Free everything"}}'::jsonb, 0, null, null, now() + interval '1 day', 'in_stock', 'pickup', false, null, 7) $$,
  '42501', null, 'another shop cannot edit the offer');
select throws_ok($$ select * from public.shop_offers((select id from refs where name = 'a')) $$, '42501', null,
  'another shop cannot list the offers');
select throws_ok($$ select * from public.shop_dashboard((select id from refs where name = 'a'), current_date - 1, current_date) $$,
  '42501', null, 'another shop cannot read the dashboard');
reset role;

-- Guests see it in their language with an English fallback; clicks count.
set local role anon;
select is((select title from public.list_offers('ml')), 'ലൂറുകൾക്ക് 10% കിഴിവ്', 'Malayalam readers get the Malayalam title');
select is((select title from public.list_offers('hi')), '10% off lures', 'other languages fall back to English');
select is((select live_offers from public.list_shops('en')), 1, 'the directory counts live offers');
do $do$ begin perform public.record_offer_click((select id from refs where name = 'o')); end $do$;
select throws_ok($$ select * from public.claim_offer((select id from refs where name = 'o')) $$, '42501', null,
  'guests cannot claim');
reset role;

-- The angler claims once and gets a code; only its hash is stored.
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
insert into refs (name, id, code) select 'c', claim_id, code from public.claim_offer((select id from refs where name = 'o'));
select ok((select code from refs where name = 'c') ~ '^[A-HJ-NP-Z2-9]{8}$', 'the code is 8 unambiguous characters');
select throws_ok($$ select * from public.claim_offer((select id from refs where name = 'o')) $$, '23505', null,
  'one claim per member');
select is((select state from public.my_claims('en')), 'claimed', 'the claim shows as open');
reset role;
select ok(not exists (select 1 from public.offer_claims c
  where encode(c.code_hash, 'escape') like '%' || (select code from refs where name = 'c') || '%'),
  'the code is not stored in clear');

-- A second angler takes the last claim; a third would be refused.
select pg_temp.claims('00000000-0000-4000-a000-00000000000d');
set local role authenticated;
insert into refs (name, id, code) select 'd', claim_id, code from public.claim_offer((select id from refs where name = 'o'));
select is((select sold_out from public.list_offers('en')), true, 'a fully claimed offer shows as sold out');
reset role;

-- Shop B's staff cannot redeem A's code; A's owner can, exactly once.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select throws_ok($$ select * from public.redeem_claim((select id from refs where name = 'a'), (select code from refs where name = 'c')) $$,
  '42501', null, 'another shop cannot redeem');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select ok from public.redeem_claim((select id from refs where name = 'a'), (select code from refs where name = 'c'), 1250)),
  true, 'the counter redeems the code');
select is((select ok from public.redeem_claim((select id from refs where name = 'a'), (select code from refs where name = 'c'), 1250)),
  false, 'the same code cannot be redeemed twice');
select is((select redemptions from public.shop_offers((select id from refs where name = 'a'))), 1, 'one redemption is recorded');
select is((select row(clicks, claims, redemptions, verified_purchases, purchase_total)::text
             from public.shop_dashboard((select id from refs where name = 'a'), current_date - 1, current_date)),
  '(1,2,1,1,1250.00)', 'the funnel keeps clicks, claims, redemptions and purchases apart');
select is((select count(*)::int from public.shop_redemptions((select id from refs where name = 'a'), current_date - 1, current_date)),
  1, 'the export lists the redemption');
reset role;

-- The angler sees it redeemed.
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select is((select state from public.my_claims('en')), 'redeemed', 'the angler sees the claim redeemed');
reset role;

-- Archived offers stop redeeming; wrong codes pause the counter.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.set_offer_state((select id from refs where name = 'o'), 'archived'); end $do$;
select is((select ok from public.redeem_claim((select id from refs where name = 'a'), (select code from refs where name = 'd'))),
  false, 'archived offers cannot be redeemed');
reset role;
insert into private.redeem_failures (shop_id) select (select id from refs where name = 'a') from generate_series(1, 19);
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select throws_ok($$ select * from public.redeem_claim((select id from refs where name = 'a'), 'WRONGCODE') $$, '54000', null,
  'too many wrong codes pause the counter');
reset role;
set local role anon;
select is((select count(*)::int from public.list_offers('en')), 0, 'archived offers leave the public list');
reset role;

-- Flag off hides everything.
update public.feature_flags set enabled = false where key = 'shops.offers';
set local role anon;
select is((select count(*)::int from public.list_shops('en')), 0, 'flag off hides the directory');
reset role;

select * from finish();
rollback;
