-- S10-03 test payments: only the buyer starts a payment for their own
-- unpaid order; members cannot record provider events; a replayed event
-- id has one effect; a second capture of a paid order changes nothing; a
-- matching capture marks the order paid and sells the held stock; a wrong
-- amount, an unknown payment or a capture after expiry goes to the
-- reconciliation queue; the event log is write-once; tables are closed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(24);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a350-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a350-00000000000c', 'buyer-c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a350-00000000000d', 'buyer-d@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon, service_role;

select pg_temp.claims('00000000-0000-4000-a350-00000000000a');
set local role authenticated;
insert into refs values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
update public.shops set state = 'verified';
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');
select pg_temp.claims('00000000-0000-4000-a350-00000000000a');
set local role authenticated;
insert into refs values ('p', public.save_product((select id from refs where name = 'a'), null,
  '{"en": {"name": "Braided line"}, "ml": {"name": "ബ്രെയ്ഡഡ് ലൈൻ"}}'::jsonb));
insert into refs values ('v', public.save_variant((select id from refs where name = 'p'), null, '150 m', 45000));
do $do$ begin
  perform public.set_product_state((select id from refs where name = 'p'), 'active');
  perform public.adjust_stock((select id from refs where name = 'v'), 10);
end $do$;
reset role;

-- C checks out three orders of one unit each.
select pg_temp.claims('00000000-0000-4000-a350-00000000000c');
set local role authenticated;
insert into refs select 'o' || g, (public.checkout((select id from refs where name = 'a'),
  jsonb_build_array(jsonb_build_object('variant_id', (select id from refs where name = 'v'), 'qty', 1)),
  ('00000000-0000-4000-a350-00000000010' || g)::uuid)).order_id
  from generate_series(1, 3) g;
insert into refs select 'pay1', payment_id from public.start_payment((select id from refs where name = 'o1'));
select is((select payment_id from public.start_payment((select id from refs where name = 'o1'))),
  (select id from refs where name = 'pay1'), 'starting again resumes the same payment');
select is((select amount_minor from public.start_payment((select id from refs where name = 'o1'))), 45000::bigint,
  'the amount comes from the order');
select throws_ok($$ select public.record_payment_event('mock', 'evt_fake', 'payment.captured',
  (select id from refs where name = 'pay1'), null, 45000, 'INR', repeat('a', 64)) $$, '42501', null,
  'members cannot record payment events');
select throws_ok($$ select public.link_payment_ref((select id from refs where name = 'pay1'), 'x') $$, '42501', null,
  'members cannot link provider sessions');
select throws_ok($$ select * from public.payments $$, '42501', null, 'payments table is closed');
select throws_ok($$ select * from public.provider_events $$, '42501', null, 'provider events table is closed');
select throws_ok($$ select * from public.payment_reconciliation $$, '42501', null, 'reconciliation table is closed');
insert into refs select 'pay2', payment_id from public.start_payment((select id from refs where name = 'o2'));
insert into refs select 'pay3', payment_id from public.start_payment((select id from refs where name = 'o3'));
reset role;

select pg_temp.claims('00000000-0000-4000-a350-00000000000d');
set local role authenticated;
select throws_ok($$ select * from public.start_payment((select id from refs where name = 'o1')) $$, 'P0002', null,
  'another buyer cannot pay for the order');
reset role;

-- Matching capture: paid once, replays change nothing.
set local role service_role;
select is(public.record_payment_event('mock', 'evt_1', 'payment.captured', (select id from refs where name = 'pay1'),
  'mock_ref_1', 45000, 'INR', repeat('a', 64)), 'paid', 'a matching capture marks the order paid');
select is(public.record_payment_event('mock', 'evt_1', 'payment.captured', (select id from refs where name = 'pay1'),
  'mock_ref_1', 45000, 'INR', repeat('a', 64)), 'duplicate', 'a replayed event is ignored');
select is(public.record_payment_event('mock', 'evt_1b', 'payment.captured', (select id from refs where name = 'pay1'),
  'mock_ref_1', 45000, 'INR', repeat('b', 64)), 'duplicate', 'a second capture of a paid payment is ignored');
reset role;
select is((select state from public.orders where id = (select id from refs where name = 'o1')), 'paid', 'the order is paid');
select is((select on_hand from public.inventory where variant_id = (select id from refs where name = 'v')), 9,
  'the stock is sold exactly once');
select is((select reserved from public.inventory where variant_id = (select id from refs where name = 'v')), 2,
  'the other two orders still hold stock');
select is((select count(*)::int from public.order_events where order_id = (select id from refs where name = 'o1') and to_state = 'paid'), 1,
  'one paid event in the order log');

-- Wrong amount: reconciliation, order stays unpaid.
set local role service_role;
select is(public.record_payment_event('mock', 'evt_2', 'payment.captured', (select id from refs where name = 'pay2'),
  'mock_ref_2', 100, 'INR', repeat('c', 64)), 'reconcile', 'a wrong amount goes to reconciliation');
reset role;
select is((select state from public.orders where id = (select id from refs where name = 'o2')), 'pending_payment',
  'a wrong amount does not mark the order paid');

-- Capture after expiry: reconciliation, stock not sold.
update public.orders set expires_at = now() - interval '1 minute' where id = (select id from refs where name = 'o3');
set local role service_role;
select is(public.expire_checkouts(), 1, 'the stale checkout expires');
select is(public.record_payment_event('mock', 'evt_3', 'payment.captured', (select id from refs where name = 'pay3'),
  'mock_ref_3', 45000, 'INR', repeat('d', 64)), 'reconcile', 'a capture after expiry goes to reconciliation');
select is(public.record_payment_event('mock', 'evt_4', 'payment.captured', null, 'nobody_knows', 45000, 'INR',
  repeat('e', 64)), 'reconcile', 'an unknown payment goes to reconciliation');
select is(public.record_payment_event('mock', 'evt_5', 'refund.processed', null, null, null, null, repeat('f', 64)),
  'ignored', 'unknown event types are recorded and ignored');
reset role;
select is((select state from public.orders where id = (select id from refs where name = 'o3')), 'expired',
  'an expired order stays expired');
select is((select array_agg(reason order by reason) from public.payment_reconciliation where state = 'open'),
  array['amount_mismatch', 'paid_after_expiry', 'unknown_payment'], 'three cases wait for an admin');
select throws_ok($$ update public.provider_events set outcome = 'paid' where event_id = 'evt_2' $$, '42501', null,
  'event outcomes are written once');

select * from finish();
rollback;
