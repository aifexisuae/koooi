-- S12-02 Gear scan: flag (kill switch), quota, budgets and provider choice
-- before every call; service role only for begin/finish; suggestions
-- cleaned; owners read only their own runs.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(18);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a121-00000000000a', 'scan-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a121-00000000000b', 'scan-b@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

select is((select enabled from public.feature_flags where key = 'gear.ai_scan'), false, 'gear scan is off by default');
select is((select enabled from public.ai_providers where key = 'anthropic-gear'), false, 'Claude vision provider starts switched off');

-- Off: refused with a stable reason.
select throws_like($$ select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a') $$,
  'gear scan is switched off', 'refused while the flag is off');

update public.feature_flags set enabled = true where key = 'gear.ai_scan';

-- Signed-in users cannot start or finish runs themselves.
select pg_temp.claims('00000000-0000-4000-a121-00000000000a');
set local role authenticated;
select throws_ok($$ select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a') $$,
  '42501', null, 'anglers cannot start a run directly');
select throws_ok($$ select public.finish_gear_scan(gen_random_uuid(), 'succeeded') $$,
  '42501', null, 'anglers cannot finish a run directly');
reset role;

-- The stand-in is off, so nobody gets made-up gear.
select throws_like($$ select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a') $$,
  'no gear scan provider available within budget', 'no provider means no scan, not a made-up one');
update public.ai_providers set enabled = true where key = 'mock-gear';

-- The paid provider is enabled but has no budgets: the free stand-in runs.
update public.ai_providers set enabled = true where key = 'anthropic-gear';
create temp table run on commit drop as
  select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a');
select is((select provider_key from run), 'mock-gear', 'a paid provider without budgets is never chosen');

-- With budgets that allow it, the paid provider goes first.
insert into public.ai_budgets (provider_key, period, limit_minor) values
  ('anthropic-gear', 'day', 600), ('anthropic-gear', 'month', 10000);
select is((select provider_key from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a')),
  'anthropic-gear', 'paid provider used within budget');
select is((select provider_key from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a')),
  'anthropic-gear', 'second paid call still within the day budget');
select is((select provider_key from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a')),
  'mock-gear', 'day budget spent: falls back to the free stand-in');

-- Suggestion cleaned: unknown keys and category dropped, text shortened.
select is(public.finish_gear_scan((select run_id from run), 'succeeded',
  jsonb_build_object('brand', ' Shimano ', 'model', repeat('x', 200), 'category', 'spaceship',
                     'confidence', 1.7, 'specs', jsonb_build_object('gear_ratio', '6.0:1', 'deep', '{"a":1}'::jsonb),
                     'secret', 'drop me'), 1200),
  jsonb_build_object('brand', 'Shimano', 'model', repeat('x', 80), 'confidence', 1,
                     'specs', jsonb_build_object('gear_ratio', '6.0:1')),
  'suggestion cleaned to known fields');
select throws_ok($$ select public.finish_gear_scan((select run_id from run), 'succeeded') $$,
  'P0002', null, 'a run finishes once');

-- Quota: 10 a day (4 used above).
update public.app_config set value = '4' where key = 'ai.gear_scan.daily_quota_per_user';
select throws_like($$ select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000a') $$,
  'daily gear scan limit reached', 'daily quota enforced');
select lives_ok($$ select * from public.begin_gear_scan('00000000-0000-4000-a121-00000000000b') $$,
  'another angler has their own quota');

-- Owners read their own runs only.
select pg_temp.claims('00000000-0000-4000-a121-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.gear_scan_runs), 4, 'owner reads own runs');
reset role;
select pg_temp.claims('00000000-0000-4000-a121-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.gear_scan_runs
            where owner_id = '00000000-0000-4000-a121-00000000000a'), 0, 'another angler reads none of my runs');
reset role;
set local role anon;
select throws_ok($$ select count(*) from public.gear_scan_runs $$, '42501', null, 'guests cannot read runs');
reset role;

-- Fish ID is untouched by gear providers.
select is((select count(*)::int from public.ai_providers where capability = 'fish_id' and key like '%gear%'), 0,
  'gear providers are not fish ID providers');

select * from finish();
rollback;
