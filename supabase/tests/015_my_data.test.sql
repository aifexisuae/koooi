-- S5-05 my data: export holds only the caller's rows (with their own
-- coordinates); account deletion needs the typed confirmation, refuses
-- staff, turns off share links, audits, and every owned row cascades when
-- the auth user is deleted.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(14);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c0', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000c0', 'curator', 'test curator grant');
update public.feature_flags set enabled = true where key = 'share.public_links';

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

-- Rahul has a catch that must never appear in Anu's export.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
do $do$ begin perform * from public.save_catch('98999999-9999-4999-8999-999999999999', '2026-12-01T12:00:00+05:30', 'asian-seabass', null,
  9000, null, 'sea', null, 'rahul secret', false, 9.95, 76.26); end $do$;
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
do $do$ begin perform * from public.save_private_spot('11111111-1111-4111-8111-111111111111', 'Canal', 9.585, 76.522, 'canal'); end $do$;
do $do$ begin perform * from public.save_catch('33333333-3333-4333-8333-333333333333', '2026-12-06T06:30:00+05:30', 'pearl-spot', null,
  450, 240, 'canal', null, 'anu story', false, 9.31, 76.38); end $do$;
do $do$ begin perform public.share_catch((select id from public.catches limit 1)); end $do$;
do $do$ begin perform public.suggest_species('Kallada', 'ml'); end $do$;

select is((public.export_my_data() ->> 'format'), 'koooi-export-1', 'export has a format marker');
select is((public.export_my_data() -> 'account' ->> 'email'), 'anu@example.test', 'export is for the caller');
select is(jsonb_array_length(public.export_my_data() -> 'catches'), 1, 'only my catches');
select is((public.export_my_data() -> 'catches' -> 0 ->> 'story'), 'anu story', 'catch details included');
select is(round((public.export_my_data() -> 'catches' -> 0 ->> 'lat')::numeric, 2), 9.31, 'my own catch coordinates included');
select is((public.export_my_data() -> 'spots' -> 0 ->> 'label'), 'Canal', 'my spots included');
select is(jsonb_array_length(public.export_my_data() -> 'share_links'), 1, 'my share links included');
select is(jsonb_array_length(public.export_my_data() -> 'species_suggestions'), 1, 'my suggestions included');
select ok(position('rahul secret' in public.export_my_data()::text) = 0, 'nothing from another angler');

select throws_ok($$ select public.prepare_account_deletion('yes') $$, '22023', null, 'typed confirmation required');
select is(cardinality(public.prepare_account_deletion('DELETE')), 0, 'deletion lists photo files to remove');
select is((select count(*)::int from public.catch_shares where revoked_at is null), 0, 'share links turned off');
reset role;

-- The Edge Function then deletes the auth user; owned rows cascade.
delete from auth.users where id = '00000000-0000-4000-a000-00000000000a';
select is((select count(*)::int from public.catches) + (select count(*)::int from public.private_spots)
          + (select count(*)::int from public.catch_shares) + (select count(*)::int from public.species_suggestions)
          + (select count(*)::int from public.profiles where id = '00000000-0000-4000-a000-00000000000a'),
  1, 'only the other angler''s catch remains');

select pg_temp.claims('00000000-0000-4000-a000-0000000000c0');
set local role authenticated;
select throws_ok($$ select public.prepare_account_deletion('DELETE') $$, '55000', null, 'staff accounts are removed by an admin');

select * from finish();
rollback;
