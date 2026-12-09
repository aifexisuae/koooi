-- S9-02 pre-pilot permissions matrix (testing strategy: anon, two anglers,
-- shop staff, organiser, moderator, admin). Per-feature files cover each
-- module in depth; this file checks the cross-cutting rules in one place:
--   * personal tables show a person only their own rows, whoever asks,
--     staff included (staff use audited functions, never direct reads);
--   * every admin_* function refuses guests, members without a staff role,
--     staff of another kind, and admins without a multi-factor session.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(13);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a900-00000000000a', 'angler-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a900-00000000000b', 'angler-b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a900-0000000000c1', 'shop-owner@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a900-0000000000c2', 'organiser@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a900-0000000000e1', 'moderator@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a900-0000000000f1', 'admin@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a900-0000000000e1', 'moderator', 'test moderator'),
  ('00000000-0000-4000-a900-0000000000f1', 'admin', 'test admin');

-- Angler A's private data, written directly (bypassing RLS) so every table has rows.
insert into public.private_spots (id, owner_id, client_uuid, label, water_type, point) values
  ('00000000-0000-4000-a900-0000000005a1', '00000000-0000-4000-a900-00000000000a', gen_random_uuid(),
   'Secret jetty', 'backwater', 'SRID=4326;POINT(76.2673 9.9312)');
insert into public.trips (id, owner_id, client_uuid, spot_id, started_at) values
  ('00000000-0000-4000-a900-0000000007a1', '00000000-0000-4000-a900-00000000000a', gen_random_uuid(),
   '00000000-0000-4000-a900-0000000005a1', now() - interval '3 hours');
insert into public.catches (owner_id, client_uuid, trip_id, spot_id, caught_at, private_point) values
  ('00000000-0000-4000-a900-00000000000a', gen_random_uuid(), '00000000-0000-4000-a900-0000000007a1',
   '00000000-0000-4000-a900-0000000005a1', now() - interval '2 hours', 'SRID=4326;POINT(76.2673 9.9312)');
insert into public.consents (user_id, consent_type, version) values
  ('00000000-0000-4000-a900-00000000000a', 'terms', '2026-12'),
  ('00000000-0000-4000-a900-00000000000a', 'privacy', '2026-12');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal2') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- Rows of A visible to each viewer, across every personal table.
create temp table matrix (viewer text, tbl text, foreign_rows bigint);
grant select, insert on matrix to authenticated, anon;

create function pg_temp.collect(p_viewer text) returns void language plpgsql as $$
declare
  t text;
  n bigint;
begin
  foreach t in array array['private_spots', 'trips', 'catches', 'consents'] loop
    execute format('select count(*) from public.%I where %I = %L', t,
      case when t = 'consents' then 'user_id' else 'owner_id' end,
      '00000000-0000-4000-a900-00000000000a') into n;
    insert into matrix values (p_viewer, t, n);
  end loop;
end;
$$;
grant execute on function pg_temp.collect(text) to authenticated;

select pg_temp.claims('00000000-0000-4000-a900-00000000000a');
set local role authenticated;
select pg_temp.collect('angler A (owner)');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-00000000000b');
set local role authenticated;
select pg_temp.collect('angler B');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000c1');
set local role authenticated;
select ok(public.apply_shop('Matrix Tackle', 'IN-KL-EKM', 'Boat jetty road, Kochi') is not null, 'the shop owner has a shop');
select pg_temp.collect('shop owner');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000c2');
set local role authenticated;
select ok(public.apply_club('Matrix Anglers', 'IN-KL-KTM') is not null, 'the organiser has a club');
select pg_temp.collect('organiser');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000e1');
set local role authenticated;
select pg_temp.collect('moderator');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000f1');
set local role authenticated;
select pg_temp.collect('admin');
reset role;

select is((select sum(foreign_rows)::int from matrix where viewer = 'angler A (owner)'), 5,
  'the owner sees all of their own personal rows');
select is_empty($$ select viewer, tbl from matrix where viewer <> 'angler A (owner)' and foreign_rows > 0 $$,
  'no other member, shop, organiser, moderator or admin reads another person''s rows directly');

select set_config('request.jwt.claims', '', true);
set local role anon;
select throws_ok($$ select count(*) from public.catches $$, '42501', null, 'guests cannot read catches');
select throws_ok($$ select count(*) from public.private_spots $$, '42501', null, 'guests cannot read private spots');
reset role;

-- Every admin_* function, called as each viewer with empty arguments.
create temp table admin_calls (viewer text, fn text, sqlstate text);
grant select, insert on admin_calls to authenticated, anon;

create function pg_temp.call_admin(p_viewer text) returns void language plpgsql as $$
declare
  f record;
  v_state text;
begin
  for f in
    select p.oid::regprocedure::text as sig, p.proname, p.pronargs, p.proretset
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname like 'admin\_%'
  loop
    v_state := 'ok';
    begin
      execute format('select %s public.%I(%s)',
        case when f.proretset then '* from' else '' end,
        f.proname,
        (select coalesce(string_agg('null', ', '), '') from generate_series(1, f.pronargs)));
    exception when others then
      v_state := sqlstate;
    end;
    insert into admin_calls values (p_viewer, f.sig, v_state);
  end loop;
end;
$$;
grant execute on function pg_temp.call_admin(text) to authenticated, anon;

select set_config('request.jwt.claims', '', true);
set local role anon;
select pg_temp.call_admin('guest');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-00000000000b');
set local role authenticated;
select pg_temp.call_admin('angler');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000c1');
set local role authenticated;
select pg_temp.call_admin('shop owner');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000c2');
set local role authenticated;
select pg_temp.call_admin('organiser');
reset role;
select pg_temp.claims('00000000-0000-4000-a900-0000000000f1', 'aal1');
set local role authenticated;
select pg_temp.call_admin('admin without MFA');
reset role;

select ok((select count(distinct fn) from admin_calls) >= 20, 'the admin function list was found');
select is_empty($$ select fn, sqlstate from admin_calls where viewer = 'guest' and sqlstate <> '42501' $$,
  'guests cannot run any admin function');
select is_empty($$ select fn, sqlstate from admin_calls where viewer = 'angler' and sqlstate <> '42501' $$,
  'members without a staff role cannot run any admin function');
select is_empty($$ select fn, sqlstate from admin_calls where viewer = 'shop owner' and sqlstate <> '42501' $$,
  'shop staff cannot run any admin function');
select is_empty($$ select fn, sqlstate from admin_calls where viewer = 'organiser' and sqlstate <> '42501' $$,
  'club organisers cannot run any admin function');
select is_empty($$ select fn, sqlstate from admin_calls where viewer = 'admin without MFA' and sqlstate <> '42501' $$,
  'admins without a multi-factor session cannot run any admin function');

-- Sanity: the same calls do get past the role check for a real admin with MFA.
select pg_temp.claims('00000000-0000-4000-a900-0000000000f1', 'aal2');
set local role authenticated;
select lives_ok($$ select * from public.admin_list_flags('matrix test') $$, 'an admin with MFA can run an admin read');
reset role;

select * from finish();
rollback;
