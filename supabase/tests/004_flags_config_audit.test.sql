-- S2-05 flags, config, audit log and role administration (T19, T20, T22).
-- Personas: anon, user U (no role), admin A with and without MFA (aal1/aal2).
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(42);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-0000000000ad', 'admin@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000a', 'u@example.test',     'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c0', 'c@example.test',     'authenticated', 'authenticated');

-- First admin is bootstrapped by the migration role (as it would be by the owner).
insert into public.role_grants (user_id, role, reason)
values ('00000000-0000-4000-a000-0000000000ad', 'admin', 'bootstrap for tests');

update public.profiles set region_id = (select id from public.regions where code = 'IN-KL-EKM')
 where id = '00000000-0000-4000-a000-00000000000a';

insert into public.feature_flags (key, enabled, rules, description) values
  ('t.plain',    true,  '{}', 'on for everyone'),
  ('t.off',      false, '{}', 'off'),
  ('t.staff',    true,  '{"roles":["admin","moderator"]}', 'staff only'),
  ('t.kerala',   true,  '{"regions":["IN-KL"]}', 'Kerala only'),
  ('t.tamil',    true,  '{"regions":["IN-TN"]}', 'other state'),
  ('t.newapp',   true,  '{"min_app_version":"1.2.0"}', 'needs app 1.2.0'),
  ('t.pct0',     true,  '{"percentage":0}', 'nobody'),
  ('t.pct100',   true,  '{"percentage":100}', 'every signed-in user');

insert into public.app_config (key, value, value_type, is_public, description) values
  ('t.secret_limit', '5', 'integer', false, 'not public');

create function pg_temp.claims(p_sub uuid, p_aal text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create function pg_temp.flag(p_key text, p_version text default null, p_region text default null) returns boolean language sql as $$
  select enabled from public.get_flags(p_version, p_region) where key = p_key;
$$;
grant execute on function pg_temp.flag(text, text, text) to anon, authenticated;

-- Constraints ----------------------------------------------------------------------------
select throws_ok($$ insert into public.app_config (key, value, value_type, description) values ('t.bad', '"x"', 'integer', 'd') $$,
  '23514', null, 'config value must match its type');

-- Anonymous ------------------------------------------------------------------------------
set local role anon;
select throws_ok('select * from public.feature_flags', '42501', null, 'anon cannot read flag table');
select throws_ok('select * from public.app_config', '42501', null, 'anon cannot read config table');
select throws_ok('select * from private.audit_log', '42501', null, 'anon cannot read audit log');
select is(pg_temp.flag('t.plain'), true, 'plain flag on for guests');
select is(pg_temp.flag('t.off'), false, 'disabled flag off');
select is(pg_temp.flag('t.staff'), false, 'role flag off for guests');
select is(pg_temp.flag('t.kerala'), false, 'region flag off for guests without a region');
select is(pg_temp.flag('t.kerala', null, 'IN-KL-TSR'), true, 'guest in a Kerala district gets Kerala flag');
select is(pg_temp.flag('t.pct100'), false, 'percentage flag off for guests');
select is(pg_temp.flag('t.newapp', '1.1.9'), false, 'old app version gets flag off');
select is(pg_temp.flag('t.newapp', '1.10.0'), true, 'newer app version gets flag on (numeric compare)');
select is(pg_temp.flag('t.newapp', 'garbage'), false, 'malformed version gets flag off');
select is((select value from public.get_config() where key = 'legal.terms_version'), '"2026-12"'::jsonb, 'public config readable');
select is((select count(*)::int from public.get_config() where key = 't.secret_limit'), 0, 'non-public config hidden');
select throws_ok($$ select public.set_flag('t.plain', false, '{}', 'turn it off') $$, '42501', null, 'anon cannot set flags');
select throws_ok($$ select public.grant_role('00000000-0000-4000-a000-00000000000a', 'admin', 'please') $$, '42501', null, 'anon cannot grant roles');
reset role;

-- Ordinary user ----------------------------------------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select is(pg_temp.flag('t.kerala'), true, 'user with an Ernakulam profile gets Kerala flag');
select is(pg_temp.flag('t.tamil'), false, 'user outside the region rule gets flag off');
select is(pg_temp.flag('t.staff'), false, 'role flag off for user without role');
select is(pg_temp.flag('t.pct0'), false, '0 percent flag off');
select is(pg_temp.flag('t.pct100'), true, '100 percent flag on for signed-in user');
select throws_ok($$ select public.set_flag('t.plain', false, '{}', 'turn it off') $$, '42501', null, 'non-admin cannot set flags (T22)');
select throws_ok($$ select public.grant_role('00000000-0000-4000-a000-00000000000a', 'admin', 'self service') $$, '42501', null, 'non-admin cannot grant roles (T19)');
select throws_ok($$ select public.set_config_value('legal.terms_version', '"x"', 'change it') $$, '42501', null, 'non-admin cannot change config');
reset role;

-- Admin without MFA ----------------------------------------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal1');
set local role authenticated;
select is(pg_temp.flag('t.staff'), true, 'role flag on for admin');
select throws_ok($$ select public.set_flag('t.plain', false, '{}', 'turn it off') $$, '42501', null, 'admin without MFA cannot set flags (T19)');
select throws_ok($$ select public.grant_role('00000000-0000-4000-a000-00000000000a', 'moderator', 'new moderator') $$, '42501', null, 'admin without MFA cannot grant roles (T19)');
reset role;

-- Admin with MFA ------------------------------------------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal2');
set local role authenticated;
select throws_ok($$ select public.set_flag('t.plain', false, '{}', '') $$, '22023', null, 'reason is required');
select lives_ok($$ select public.set_flag('t.plain', false, '{}', 'pause for testing') $$, 'admin with MFA sets a flag');
select is(pg_temp.flag('t.plain'), false, 'flag change is effective on the next read (T22)');
select lives_ok($$ select public.set_config_value('legal.terms_version', '"2027-01"', 'new terms published') $$, 'admin changes config');
select throws_ok($$ select public.grant_role('00000000-0000-4000-a000-0000000000ad', 'finance', 'self promotion') $$, '42501', null, 'admin cannot grant roles to themselves');
select lives_ok($$ select public.grant_role('00000000-0000-4000-a000-00000000000a', 'moderator', 'pilot moderator') $$, 'admin grants moderator');
select throws_ok($$ select public.grant_role('00000000-0000-4000-a000-00000000000a', 'moderator', 'again please') $$, '23505', null, 'duplicate open grant refused');
select lives_ok($$ select public.grant_role('00000000-0000-4000-a000-0000000000c0', 'curator', 'short trial', now() + interval '1 second') $$, 'admin grants an expiring role');
select lives_ok($$ select public.revoke_role('00000000-0000-4000-a000-00000000000a', 'moderator', 'trial finished') $$, 'admin revokes moderator');
reset role;

-- Effects ---------------------------------------------------------------------------------------
select is((select count(*)::int from private.audit_log
            where action in ('flag.set', 'config.set', 'role.grant', 'role.revoke') and actor_id = '00000000-0000-4000-a000-0000000000ad'
              and actor_aal = 'aal2' and reason is not null), 5, 'every privileged change wrote an audit row with actor, MFA level and reason');
select is(private.user_has_role('00000000-0000-4000-a000-00000000000a', 'moderator'), false, 'revoked role is no longer effective');
update public.role_grants set created_at = now() - interval '2 days', expires_at = now() - interval '1 day'
 where user_id = '00000000-0000-4000-a000-0000000000c0';
select is(private.user_has_role('00000000-0000-4000-a000-0000000000c0', 'curator'), false, 'expired grant is not effective (T19)');

-- Audit log is append-only, even for the migration role (T20).
select throws_ok($$ update private.audit_log set reason = 'edited' $$, '42501', null, 'audit rows cannot be updated');
select throws_ok($$ delete from private.audit_log $$, '42501', null, 'audit rows cannot be deleted');

select * from finish();
rollback;
