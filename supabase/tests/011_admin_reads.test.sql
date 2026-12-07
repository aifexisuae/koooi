-- S4-07 admin reads: staff role, aal2 and a reason are required; curators
-- see the species queue but not flags or the audit log.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(11);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c0', 'curator@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000ad', 'admin@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000c0', 'curator', 'test curator grant'),
  ('00000000-0000-4000-a000-0000000000ad', 'admin', 'test admin grant');
update public.species set review_state = 'draft' where slug = 'milkfish';

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

set local role anon;
select throws_ok($$ select * from public.admin_list_flags() $$, '42501', null, 'anon cannot list flags');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_list_flags() $$, '42501', null, 'anglers cannot list flags');
select throws_ok($$ select * from public.admin_species_queue() $$, '42501', null, 'anglers cannot see the species queue');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_list_flags() $$, '42501', null, 'admin without MFA is refused');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal2');
set local role authenticated;
select throws_ok($$ select * from public.admin_list_flags('no') $$, '22023', null, 'a reason is required');
select ok((select count(*) from public.admin_list_flags() where key = 'ai.fish_id') = 1, 'admin with MFA lists flags');
select lives_ok($$ select public.set_flag('map.osm_tiles', true, '{}', 'turn on tiles for testing') $$, 'admin changes a flag');
select is((select action from public.admin_audit_log(1)), 'flag.set', 'the change is in the audit log');
reset role;

select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal2');
set local role authenticated;
select is((select array_agg(slug) from public.admin_species_queue()), array['milkfish'], 'curator sees species waiting for review');
select throws_ok($$ select * from public.admin_audit_log() $$, '42501', null, 'curator cannot read the audit log');
select throws_ok($$ select * from public.admin_list_flags() $$, '42501', null, 'curator cannot list flags');
reset role;

select * from finish();
rollback;
