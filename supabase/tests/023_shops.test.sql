-- S7-01/02 shops: members apply (pending), admins verify with MFA and a
-- reason (audited); staff roles via single-use invites; shop A's staff
-- cannot read or change shop B; a shop always keeps an owner; the public
-- directory lists verified shops only and only while shops.offers is on.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(27);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'owner-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'owner-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'counter-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000f1', 'admin@example.test', 'authenticated', 'authenticated');
update public.profiles set display_name = 'Owner A' where id = '00000000-0000-4000-a000-00000000000a';
update public.profiles set display_name = 'Counter A' where id = '00000000-0000-4000-a000-00000000000c';
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000f1', 'admin', 'test admin');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid, code text) on commit drop;
grant select, insert, update on refs to authenticated, anon;

select is((select enabled from public.feature_flags where key = 'shops.offers'), false, 'shops are off by default');

-- Owner A applies for a shop; Owner B applies for another.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs (name, id) values ('a', public.apply_shop('Kochi Tackle House', 'IN-KL-EKM',
  'Near the boat jetty, Fort Kochi', 'Lures and lines', '+91 98470 00000', '9am-8pm', true, false, 'GST certificate available'));
select is((select state from public.my_shops()), 'pending', 'a new shop is pending');
select is((select role from public.my_shops()), 'owner', 'the applicant is its owner');
select throws_ok($$ select public.apply_shop('Nowhere Shop', 'IN-KL', 'Somewhere in Kerala') $$, '22023', null,
  'shops need a district');
select throws_ok($$ select * from public.shops $$, '42501', null, 'shops table is closed');
select throws_ok($$ select * from public.shop_staff $$, '42501', null, 'shop staff table is closed');
select throws_ok($$ select * from public.shop_invites $$, '42501', null, 'shop invites table is closed');
update refs set code = public.create_shop_invite(id, 'counter') where name = 'a';
select throws_ok($$ select public.create_shop_invite((select id from refs where name = 'a'), 'owner') $$, '22023', null,
  'invites cannot make owners');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
insert into refs (name, id) values ('b', public.apply_shop('Alappuzha Bait Point', 'IN-KL-ALP', 'Boat jetty road, Alappuzha'));
-- Tenant isolation: B cannot read or change A.
select throws_ok($$ select * from public.shop_details((select id from refs where name = 'a')) $$, '42501', null,
  'another shop''s owner cannot read it');
select throws_ok($$ select public.update_shop((select id from refs where name = 'a'), 'Taken over', 'IN-KL-EKM',
  'Some address here', null, null, null, true, false) $$, '42501', null, 'another shop''s owner cannot edit it');
select throws_ok($$ select * from public.shop_staff_list((select id from refs where name = 'a')) $$, '42501', null,
  'another shop''s owner cannot list its staff');
select throws_ok($$ select public.create_shop_invite((select id from refs where name = 'a'), 'manager') $$, '42501', null,
  'another shop''s owner cannot invite staff');
reset role;

-- Counter A joins with the code; it works once.
select pg_temp.claims('00000000-0000-4000-a000-00000000000c');
set local role authenticated;
select is(public.accept_shop_invite(lower((select code from refs where name = 'a'))), (select id from refs where name = 'a'),
  'the invite code joins the shop (case-insensitive)');
select is((select role from public.my_shops()), 'counter', 'joined as counter staff');
select throws_ok($$ select * from public.shop_staff_list((select id from refs where name = 'a')) $$, '42501', null,
  'counter staff cannot list staff');
select throws_ok($$ select public.update_shop((select id from refs where name = 'a'), 'Renamed', 'IN-KL-EKM',
  'Some address here', null, null, null, true, false) $$, '42501', null, 'counter staff cannot edit the shop');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select throws_ok($$ select public.accept_shop_invite((select code from refs where name = 'a')) $$, 'P0002', null,
  'an invite code works only once');
reset role;

-- A shop always keeps an owner.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.shop_staff_list((select id from refs where name = 'a'))), 2, 'owner sees both staff');
select throws_ok($$ select public.set_shop_staff((select id from refs where name = 'a'),
  '00000000-0000-4000-a000-00000000000a', null) $$, '23514', null, 'the last owner cannot leave');
reset role;

-- Admin verification needs MFA, then is audited.
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_shop_queue() $$, '42501', null, 'verification needs MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_shop_queue() $$, '42501', null, 'shop owners cannot open the queue');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.admin_shop_queue()), 2, 'admin sees both pending shops');
do $do$ begin perform public.admin_set_shop_state((select id from refs where name = 'a'), 'verified', 'documents checked in person'); end $do$;
reset role;
select is((select count(*)::int from private.audit_log where action = 'shop.verified'), 1, 'verification is audited');

-- Directory: verified only, and only with the flag on.
set local role anon;
select is((select count(*)::int from public.list_shops('en')), 0, 'directory is empty while the flag is off');
reset role;
update public.feature_flags set enabled = true where key = 'shops.offers';
set local role anon;
select is((select name from public.list_shops('en')), 'Kochi Tackle House', 'only the verified shop is listed');
select is((select district_name from public.get_shop((select slug from public.list_shops('en')), 'en')), 'Ernakulam',
  'the shop page shows its district');
reset role;

-- Renaming a verified shop sends it back to review.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.update_shop((select id from refs where name = 'a'), 'Kochi Tackle World', 'IN-KL-EKM',
  'Near the boat jetty, Fort Kochi', null, null, null, true, true); end $do$;
select is((select state from public.my_shops()), 'pending', 'a renamed shop goes back to review');
reset role;

select * from finish();
rollback;
