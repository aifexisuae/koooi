-- S5-02 share links: off by default; owner-only creation and revocation;
-- the public card never carries coordinates, spot, notes or owner; links die
-- when revoked, when the catch is deleted or when the flag is switched off.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(16);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

select is((select enabled from public.feature_flags where key = 'share.public_links'), false, 'sharing is off by default');

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
  450, 240, 'canal', 'prawn', 'Secret canal behind the temple', true, 9.585, 76.522); end $do$;
select throws_ok($$ select public.share_catch((select id from public.catches limit 1)) $$, '55000', null, 'no links while the flag is off');

reset role;
update public.feature_flags set enabled = true where key = 'share.public_links';
create temp table refs (catch_id uuid, token text) on commit drop;
grant select, insert, update on refs to authenticated;
grant select on refs to anon;
insert into refs (catch_id) select id from public.catches;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
update refs set token = public.share_catch(catch_id);
select ok((select token ~ '^[A-Za-z0-9_-]{22}$' from refs), 'link token is 22 url-safe characters');
select is((select public.share_catch(catch_id) from refs), (select token from refs), 'sharing again returns the same link');
select is((select count(*)::int from public.catch_shares), 1, 'owner sees their link');
select throws_ok($$ insert into public.catch_shares (owner_id, catch_id, token)
                    values (auth.uid(), (select catch_id from refs), 'AAAAAAAAAAAAAAAAAAAAAA') $$, '42501', null,
  'links cannot be written directly');

-- Another angler
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.catch_shares), 0, 'another angler sees no links');
select throws_ok($$ select public.share_catch((select catch_id from refs)) $$, 'P0002', null, 'cannot share someone else''s catch');
do $do$ begin perform public.unshare_catch((select catch_id from refs)); end $do$;
select is((select count(*)::int from public.get_shared_catch((select token from refs), 'en')), 1, 'cannot revoke someone else''s link');

-- The public card, as a guest
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select common_name from public.get_shared_catch((select token from refs), 'en')), 'Pearl spot', 'guest sees the species');
select is((select district from public.get_shared_catch((select token from refs), 'en')), 'Kottayam', 'guest sees the district only');
select is((select caught_on from public.get_shared_catch((select token from refs), 'en')), date '2026-12-06', 'guest sees the day, not the time');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'get_shared_catch%' and parameter_mode = 'OUT'
     and parameter_name in ('lat', 'lng', 'spot_id', 'story', 'bait', 'owner_id', 'caught_at')),
  'the public card has no location, notes, bait, time or owner fields');
select is((select count(*)::int from public.get_shared_catch('not-a-real-token', 'en')), 0, 'unknown links show nothing');
select throws_ok($$ select * from public.catch_shares $$, '42501', null, 'guests cannot list links');

-- Revoked links stop working
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform public.unshare_catch((select catch_id from refs)); end $do$;
select is((select count(*)::int from public.get_shared_catch((select token from refs), 'en')), 0, 'revoked link shows nothing');

select * from finish();
rollback;
