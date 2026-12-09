-- S9-04 (D-24): the 18+ confirmation is a recorded consent, and while
-- onboarding.require_adult_confirmation is on the backend refuses the terms
-- until it exists.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(7);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a910-00000000000a', 'adult-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a910-00000000000b', 'adult-b@example.test', 'authenticated', 'authenticated');

select is((select value from public.app_config where key = 'onboarding.require_adult_confirmation'), 'false'::jsonb,
  'the 18+ question is off by default');

-- Off: terms can be accepted without the confirmation.
select set_config('request.jwt.claims',
  json_build_object('sub', '00000000-0000-4000-a910-00000000000a', 'role', 'authenticated')::text, true);
set local role authenticated;
select lives_ok($$ select public.record_consent('terms', '2026-12') $$, 'terms accepted while the question is off');
reset role;

-- On: B must confirm first.
update public.app_config set value = 'true' where key = 'onboarding.require_adult_confirmation';
select set_config('request.jwt.claims',
  json_build_object('sub', '00000000-0000-4000-a910-00000000000b', 'role', 'authenticated')::text, true);
set local role authenticated;
select throws_ok($$ select public.record_consent('terms', '2026-12') $$, '22023', null,
  'terms are refused until the 18+ confirmation is recorded');
select lives_ok($$ select public.record_consent('age_18', 'v1') $$, 'the 18+ confirmation is recorded');
select lives_ok($$ select public.record_consent('terms', '2026-12') $$, 'terms accepted after confirming');
select is((select count(*)::int from public.consents where consent_type in ('age_18', 'terms') and withdrawn_at is null), 2,
  'both consents are active for B');
select throws_ok($$ select public.record_consent('age_17', 'v1') $$, '23514', null, 'unknown consent types are refused');
reset role;

select * from finish();
rollback;
