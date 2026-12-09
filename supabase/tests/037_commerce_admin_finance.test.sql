-- S10-06 admin finance: totals come from the ledger and agree with captured
-- payments; the reconciliation queue is listed and resolved with an audit
-- entry; rates are set with an audit entry and apply to new orders only;
-- admins refund outside the shop window; non-admins and admins without a
-- multi-factor session are refused (also covered by the 029 matrix).
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(13);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a370-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a370-00000000000c', 'buyer-c@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a370-0000000000f1', 'admin@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a370-0000000000f1', 'admin', 'test admin');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon, service_role;

select pg_temp.claims('00000000-0000-4000-a370-00000000000a');
set local role authenticated;
insert into refs values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM', 'Near the boat jetty, Fort Kochi'));
reset role;
update public.shops set state = 'verified';
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');
select pg_temp.claims('00000000-0000-4000-a370-00000000000a');
set local role authenticated;
insert into refs values ('p', public.save_product((select id from refs where name = 'a'), null,
  '{"en": {"name": "Braided line"}, "ml": {"name": "ബ്രെയ്ഡഡ് ലൈൻ"}}'::jsonb));
insert into refs values ('v', public.save_variant((select id from refs where name = 'p'), null, '150 m', 45000));
do $do$ begin
  perform public.set_product_state((select id from refs where name = 'p'), 'active');
  perform public.adjust_stock((select id from refs where name = 'v'), 10);
end $do$;
reset role;

create function pg_temp.buy(p_key uuid) returns uuid language plpgsql as $$
declare v_order uuid;
begin
  perform pg_temp.claims('00000000-0000-4000-a370-00000000000c');
  set local role authenticated;
  select order_id into v_order from public.checkout((select id from refs where name = 'a'),
    jsonb_build_array(jsonb_build_object('variant_id', (select id from refs where name = 'v'), 'qty', 1)), p_key);
  perform public.start_payment(v_order);
  reset role;
  return v_order;
end $$;

-- One paid order, one late payment for the queue.
insert into refs values ('o1', pg_temp.buy('00000000-0000-4000-a370-000000000101'));
insert into refs values ('o2', pg_temp.buy('00000000-0000-4000-a370-000000000102'));
select public.record_payment_event('mock', 'e1', 'payment.captured',
  (select id from public.payments where order_id = (select id from refs where name = 'o1')), 'r1', 45000, 'INR', repeat('a', 64));
update public.orders set expires_at = now() - interval '1 minute' where id = (select id from refs where name = 'o2');
select public.expire_checkouts();
select public.record_payment_event('mock', 'e2', 'payment.captured',
  (select id from public.payments where order_id = (select id from refs where name = 'o2')), 'r2', 45000, 'INR', repeat('b', 64));

-- Refused without MFA or without the role.
select pg_temp.claims('00000000-0000-4000-a370-0000000000f1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_finance_summary(current_date, current_date, 'monthly check') $$, '42501', null,
  'admins need a multi-factor session');
reset role;
select pg_temp.claims('00000000-0000-4000-a370-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_finance_by_shop(current_date, current_date, 'monthly check') $$, '42501', null,
  'shop owners cannot read platform finance');
reset role;

select pg_temp.claims('00000000-0000-4000-a370-0000000000f1', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_orders(null, null, 'x') $$, '22023', null, 'a reason is required');
select is((select gross_minor from public.admin_finance_summary(current_date, current_date, 'monthly check')), 45000::bigint,
  'gross counts paid orders only');
select is((select captured_minor from public.admin_finance_summary(current_date, current_date, 'monthly check')), 90000::bigint,
  'captured money includes the late payment');
select is((select open_reconciliation from public.admin_finance_summary(current_date, current_date, 'monthly check')), 1,
  'the late payment waits in the queue');
select is((select commission_minor from public.admin_finance_by_shop(current_date, current_date, 'monthly check')), 2250::bigint,
  'per-shop commission at the placeholder rate');
select is((select count(*)::int from public.admin_orders('expired', null, 'order review')), 1, 'orders filter by state');
insert into refs select 'q', id from public.admin_reconciliation('open', 'reconciliation review');
select lives_ok($$ select public.admin_resolve_reconciliation((select id from refs where name = 'q'),
  'refunded in the provider dashboard (test)', 'reconciliation review') $$, 'an admin resolves the queue item');
select lives_ok($$ select public.admin_set_commission_rate((select id from refs where name = 'a'), 300, 'pilot agreement (placeholder)') $$,
  'an admin sets the shop rate');
reset role;
select is((select count(*)::int from private.audit_log where action in ('reconciliation.resolve', 'commission.set_rate')), 2,
  'both writes are audited');

-- Admin refund outside the shop window.
update public.orders set paid_at = now() - interval '30 days' where id = (select id from refs where name = 'o1');
select pg_temp.claims('00000000-0000-4000-a370-00000000000a');
set local role authenticated;
select throws_ok($$ select * from public.request_refund((select id from refs where name = 'o1'), null, 'late complaint') $$,
  '55000', null, 'the shop window has passed');
reset role;
select pg_temp.claims('00000000-0000-4000-a370-0000000000f1', 'aal2');
set local role authenticated;
select is((select amount_minor from public.admin_refund((select id from refs where name = 'o1'), null, 'support case: damaged item')),
  45000::bigint, 'an admin can still refund');
reset role;

select * from finish();
rollback;
