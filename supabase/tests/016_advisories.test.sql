-- S5-06 advisories: curators with MFA and a reason post and withdraw
-- notices (audited); anyone reads live ones for a district and the regions
-- above it, in their language with English fallback; tables stay closed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(15);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c0', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000c0', 'curator', 'test curator grant');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- An angler cannot post.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_post_advisory('IN-KL-EKM', 'danger', now() + interval '1 day',
                     '{"en": {"title": "Rough sea"}}', 'testing post') $$, '42501', null, 'anglers cannot post advisories');
select throws_ok($$ select * from public.advisories $$, '42501', null, 'advisories table is closed to clients');
reset role;

-- Curator without MFA is refused; with MFA posts.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal1');
set local role authenticated;
select throws_ok($$ select public.admin_post_advisory('IN-KL-EKM', 'danger', now() + interval '1 day',
                     '{"en": {"title": "Rough sea"}}', 'testing post') $$, '42501', null, 'curator without MFA is refused');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_post_advisory('IN-KL-EKM', 'danger', now() + interval '1 day',
                     '{"ml": {"title": "കടൽ ക്ഷോഭം"}}', 'missing english') $$, '22023', null, 'an English title is required');
select throws_ok($$ select public.admin_post_advisory('IN-KL-EKM', 'danger', now() + interval '60 days',
                     '{"en": {"title": "Too long"}}', 'too long notice') $$, '23514', null, 'notices last at most 31 days');
select throws_ok($$ select public.admin_post_advisory('XX-NOPE', 'info', now() + interval '1 day',
                     '{"en": {"title": "Nowhere"}}', 'bad region') $$, 'P0002', null, 'unknown region is refused');
select lives_ok($$ select public.admin_post_advisory('IN-KL-EKM', 'danger', now() + interval '1 day',
                     '{"en": {"title": "Rough sea", "body": "Stay off the breakwater"}, "ml": {"title": "കടൽ ക്ഷോഭം"}}',
                     'IMD rough sea warning') $$, 'curator posts a district notice');
select lives_ok($$ select public.admin_post_advisory('IN-KL', 'info', now() + interval '2 days',
                     '{"en": {"title": "Monsoon trawling ban"}}', 'state wide notice') $$, 'curator posts a state notice');
select lives_ok($$ select public.admin_post_advisory('IN-KL-KNR', 'caution', now() + interval '1 day',
                     '{"en": {"title": "High tide"}}', 'kannur notice') $$, 'curator posts another district notice');
select is((select count(*)::int from public.admin_list_advisories()), 3, 'curator lists live notices');
reset role;

-- Anyone reads live notices.
set local role anon;
select is((select array_agg(title order by title) from public.get_advisories('en', 'IN-KL-EKM')),
  array['Monsoon trawling ban', 'Rough sea'], 'district view includes state-wide notices, not other districts');
select is((select title from public.get_advisories('ml', 'IN-KL-EKM') where severity = 'danger'), 'കടൽ ക്ഷോഭം',
  'text comes in the requested language');
select is((select title from public.get_advisories('hi', 'IN-KL-EKM') where severity = 'info'), 'Monsoon trawling ban',
  'missing languages fall back to English');
reset role;

-- Withdraw hides it.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal2');
set local role authenticated;
select lives_ok($$ select public.admin_withdraw_advisory(
                     (select id from public.admin_list_advisories() where title = 'Rough sea'), 'sea calmed down') $$,
  'curator withdraws a notice');
reset role;
select is((select count(*)::int from public.get_advisories('en', null)), 2, 'withdrawn notices are hidden');

select * from finish();
rollback;
