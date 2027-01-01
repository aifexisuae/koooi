-- S4-04 AI registry: kill switch, per-user quota, provider budgets and
-- priority, candidates limited to approved species, owner-only results,
-- service-role-only run control, admin MFA for provider changes.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(23);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000ad', 'admin@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000ad', 'admin', 'test admin grant');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

update public.app_config set value = '2' where key = 'ai.fish_id.daily_quota_per_user';

select is((select enabled from public.ai_providers where key = 'mock'), false, 'made-up results are off by default');
select is((select enabled from public.ai_providers where key = 'anthropic-fish'), false, 'Claude vision provider starts switched off');
select throws_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000a') $$, 'P0001', 'no fish ID provider available within budget',
  'no provider means no suggestions, not made-up ones');
update public.ai_providers set enabled = true where key = 'mock';
select is((select provider_key from public.begin_identification('00000000-0000-4000-a000-00000000000a')), 'mock', 'stand-in provider can be switched on for tests');

-- A paid provider with a higher priority but no budget is skipped.
insert into public.ai_providers (key, capability, display_name, model, enabled, priority, cost_per_call_minor)
values ('paidvision', 'fish_id', 'Paid test', 'pv-1', true, 1, 300);
select is((select provider_key from public.begin_identification('00000000-0000-4000-a000-00000000000b')), 'mock', 'paid provider without budgets is never used');

-- With a budget for exactly one call it is used once, then budget blocks it.
insert into public.ai_budgets (provider_key, period, limit_minor) values ('paidvision', 'day', 300), ('paidvision', 'month', 10000);
select is((select provider_key from public.begin_identification('00000000-0000-4000-a000-00000000000b')), 'paidvision', 'paid provider used within budget');
update public.app_config set value = '10' where key = 'ai.fish_id.daily_quota_per_user';
select is((select provider_key from public.begin_identification('00000000-0000-4000-a000-00000000000b')), 'mock', 'over budget falls back to the next provider');
update public.ai_providers set enabled = false where key = 'mock';
select throws_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000b') $$, 'P0001', 'no fish ID provider available within budget',
  'blocked when every provider is over budget or off');
update public.ai_providers set enabled = true where key = 'mock';

-- Quota
update public.app_config set value = '2' where key = 'ai.fish_id.daily_quota_per_user';
select lives_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000a') $$, 'second call within quota');
select throws_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000a') $$, 'P0001', 'daily fish ID limit reached', 'quota enforced');

-- Kill switch
update public.feature_flags set enabled = false where key = 'ai.fish_id';
select throws_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000b') $$, 'P0001', 'fish ID is switched off', 'kill switch stops every call');
update public.feature_flags set enabled = true where key = 'ai.fish_id';

-- Candidates: unknown species dropped, at most five kept.
select public.finish_identification(
  (select id from public.identification_runs where owner_id = '00000000-0000-4000-a000-00000000000a' order by created_at limit 1),
  'succeeded', '[{"slug":"pearl-spot","confidence":0.82},{"slug":"made-up-fish","confidence":0.5},{"slug":"orange-chromide","confidence":0.11}]', 420);
select is((select jsonb_array_length(candidates) from public.identification_runs where status = 'succeeded'), 2, 'unknown species removed from candidates');
select throws_ok($$ select public.finish_identification((select id from public.identification_runs where status = 'succeeded'), 'succeeded') $$,
  'P0002', null, 'a finished run cannot be overwritten');

-- Owner reads results; others and anon cannot ---------------------------------------------
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select common_name from public.my_identification((select id from public.identification_runs where status = 'succeeded'), 'ml') limit 1),
  'കരിമീൻ', 'owner sees localized top candidate');
select is((select count(*)::int from public.identification_runs), 2, 'owner sees only own runs');
select throws_ok($$ select * from public.begin_identification('00000000-0000-4000-a000-00000000000a') $$, '42501', null, 'clients cannot start runs');
select throws_ok($$ select public.finish_identification(gen_random_uuid(), 'succeeded') $$, '42501', null, 'clients cannot finish runs');
select throws_ok($$ select * from public.ai_providers $$, '42501', null, 'clients cannot read the provider table');
select throws_ok($$ select public.set_ai_provider('mock', false, 0, 0, 'turn it off') $$, '42501', null, 'non-admin cannot change providers');

reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.my_identification((select id from public.identification_runs where status = 'succeeded' limit 1))), 0,
  'another angler cannot read the result');

reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal1');
set local role authenticated;
select throws_ok($$ select public.set_ai_provider('mock', false, 0, 0, 'turn it off') $$, '42501', null, 'admin needs MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000ad', 'aal2');
set local role authenticated;
select lives_ok($$ select public.set_ai_provider('paidvision', false, 0, 0, 'pause paid provider') $$, 'admin with MFA can switch a provider off');
select ok((select calls_today >= 1 from public.ai_provider_usage() where key = 'paidvision'), 'admin sees usage per provider');

select * from finish();
rollback;
