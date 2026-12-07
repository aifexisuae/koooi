-- S2-03 identity: profiles, platform roles, role grants, consents.
-- Personas: anon, user A, user B (unrelated). Synthetic data only.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(30);

-- Fixtures (as migration role) ---------------------------------------------------
insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-4000-a000-00000000000a', 'a@example.test', 'authenticated', 'authenticated', '{"locale":"ar","full_name":"Angler A"}'),
  ('00000000-0000-4000-a000-00000000000b', 'b@example.test', 'authenticated', 'authenticated', '{"locale":"xx"}'),
  ('00000000-0000-4000-a000-00000000000c', 'c@example.test', 'authenticated', 'authenticated', '{}');

create function pg_temp.as_user(p uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
$$;

-- Sign-up trigger ---------------------------------------------------------------
select is((select count(*)::int from public.profiles), 3, 'a profile is created for every new auth user');
select is((select locale from public.profiles where id = '00000000-0000-4000-a000-00000000000a'), 'ar', 'valid sign-up locale is kept');
select is((select locale from public.profiles where id = '00000000-0000-4000-a000-00000000000b'), 'ml', 'invalid sign-up locale falls back to ml');
select is((select display_name from public.profiles where id = '00000000-0000-4000-a000-00000000000a'), 'Angler A', 'full_name from sign-up becomes display name');
select is((select visibility from public.profiles where id = '00000000-0000-4000-a000-00000000000c'), 'private', 'profiles are private by default');

-- Anonymous ---------------------------------------------------------------------
set local role anon;
select throws_ok('select * from public.profiles', '42501', null, 'anon cannot read profiles');
select throws_ok('select * from public.consents', '42501', null, 'anon cannot read consents');
select throws_ok('select * from public.role_grants', '42501', null, 'anon cannot read role grants');
select throws_ok($$ select public.record_consent('terms', 'v1') $$, '42501', null, 'anon cannot record consent');
reset role;

-- User A --------------------------------------------------------------------------
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
set local role authenticated;

select is((select count(*)::int from public.profiles), 1, 'user sees only own profile');
select is((select id from public.profiles), '00000000-0000-4000-a000-00000000000a'::uuid, 'the visible profile is the user''s own');

update public.profiles set display_name = 'Renamed', locale = 'en' where id = '00000000-0000-4000-a000-00000000000a';
select is((select display_name from public.profiles), 'Renamed', 'user can update own display name');

update public.profiles set display_name = 'Hijack' where id = '00000000-0000-4000-a000-00000000000b';

select throws_ok($$ update public.profiles set version = 99 $$, '42501', null, 'user cannot set version');
select throws_ok($$ update public.profiles set id = gen_random_uuid() $$, '42501', null, 'user cannot change profile id');
select throws_ok($$ update public.profiles set locale = 'fr' $$, '23514', null, 'unsupported locale is rejected');
select throws_ok($$ insert into public.profiles (id) values (gen_random_uuid()) $$, '42501', null, 'user cannot insert profiles');
select throws_ok($$ delete from public.profiles $$, '42501', null, 'user cannot delete profiles');

select throws_ok('select * from public.role_grants', '42501', null, 'user cannot read role grants');
select throws_ok('select * from public.platform_roles', '42501', null, 'user cannot read platform roles');
select throws_ok($$ insert into public.role_grants (user_id, role, reason) values ('00000000-0000-4000-a000-00000000000a', 'admin', 'self grant') $$,
  '42501', null, 'user cannot grant themselves a role');
select throws_ok($$ select private.user_has_role('00000000-0000-4000-a000-00000000000a', 'admin') $$,
  '42501', null, 'user cannot call private role helper');

select throws_ok($$ insert into public.consents (user_id, consent_type, version) values ('00000000-0000-4000-a000-00000000000a', 'terms', 'v1') $$,
  '42501', null, 'user cannot write consents directly');
select lives_ok($$ select public.record_consent('terms', '2026-12') $$, 'user records terms consent');
select lives_ok($$ select public.record_consent('terms', '2026-12') $$, 'recording the same version again is idempotent');
select lives_ok($$ select public.record_consent('terms', '2027-01') $$, 'user records a newer terms version');
select is((select count(*)::int from public.consents where consent_type = 'terms' and withdrawn_at is null), 1, 'only one active terms consent');
select is((select count(*)::int from public.consents where consent_type = 'terms'), 2, 'consent history is kept');
select lives_ok($$ select public.withdraw_consent('terms') $$, 'user withdraws consent');
reset role;

-- Effects checked as migration role ------------------------------------------------
select is((select display_name from public.profiles where id = '00000000-0000-4000-a000-00000000000b'), null, 'user A could not change user B''s profile');
select is((select version from public.profiles where id = '00000000-0000-4000-a000-00000000000a'), 2, 'profile version bumped on update');

select * from finish();
rollback;
