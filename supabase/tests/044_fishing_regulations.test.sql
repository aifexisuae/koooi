-- S14-03 fishing regulations: hidden until regulations.public is on; anyone
-- then reads them in their language for a district and the regions above
-- it; only curators (with MFA and a reason) write, audited; anglers mark
-- rules as seen and see only their own acknowledgements.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(24);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a143-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a143-00000000000b', 'babu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a143-0000000000c0', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a143-0000000000c0', 'curator', 'test curator grant');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

select is((select count(*)::int from public.fishing_regulations where indicative), 15,
  'fifteen placeholder rules are seeded, all indicative');
select is((select enabled from public.feature_flags where key = 'regulations.public'), false, 'the flag starts off');

-- Flag off: nothing is shown.
set local role anon;
select is((select count(*)::int from public.list_regulations('en')), 0, 'nothing shows while the flag is off');
select throws_ok($$ select * from public.fishing_regulations $$, '42501', null, 'the table is closed to guests');
reset role;
update public.feature_flags set enabled = true where key = 'regulations.public';

-- Flag on: anyone reads, in their language.
set local role anon;
select is((select count(*)::int from public.list_regulations('en', 'IN-KL-EKM')), 15,
  'a district sees the state-wide rules');
select is((select title from public.list_regulations('ml', 'IN-KL-EKM') where species_slug = 'pearl-spot'),
  'കരിമീൻ: കുറഞ്ഞത് 15 സെ.മീ.', 'titles come in the reader''s language');
select is((select count(*)::int from public.list_regulations('en', null, 'season')), 2, 'filter by category');
select ok((select bool_and(highlight) from public.list_regulations('en')), 'newly added rules are highlighted');
select throws_ok($$ select public.acknowledge_regulation('00000000-0000-4000-c143-000000000001') $$,
  '42501', null, 'guests cannot acknowledge');
reset role;

-- Anglers cannot write; curators need MFA and a reason.
select pg_temp.claims('00000000-0000-4000-a143-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_save_regulation('IN-KL', 'general', current_date,
                     '{"en": {"title": "Hacked"}}', 'angler trying') $$, '42501', null, 'anglers cannot add rules');
select throws_ok($$ update public.fishing_regulations set title_en = 'Hacked' $$, '42501', null, 'no direct edits');
select lives_ok($$ select public.acknowledge_regulation('00000000-0000-4000-c143-000000000001') $$, 'Anu marks a rule as seen');
select lives_ok($$ select public.acknowledge_regulation('00000000-0000-4000-c143-000000000001') $$, 'repeating it is harmless');
select is((select acknowledged from public.list_regulations('en') where id = '00000000-0000-4000-c143-000000000001'), true,
  'the list shows it as seen');
select is((select highlight from public.list_regulations('en') where id = '00000000-0000-4000-c143-000000000001'), false,
  'a seen rule is no longer highlighted');
reset role;

select pg_temp.claims('00000000-0000-4000-a143-00000000000b', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.regulation_acknowledgements), 0, 'Babu cannot see Anu''s acknowledgements');
select is((select acknowledged from public.list_regulations('en') where id = '00000000-0000-4000-c143-000000000001'), false,
  'acknowledgements are per angler');
reset role;

select pg_temp.claims('00000000-0000-4000-a143-0000000000c0', 'aal1');
set local role authenticated;
select throws_ok($$ select public.admin_list_regulations() $$, '42501', null, 'curators need MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a143-0000000000c0', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_save_regulation('IN-KL', 'general', current_date,
                     '{"ml": {"title": "മലയാളം മാത്രം"}}', 'missing english') $$, '22023', null, 'English title required');
select throws_ok($$ select public.admin_save_regulation('IN-KL', 'season', current_date,
                     '{"en": {"title": "Backwards"}}', 'bad dates', p_effective_until => current_date - 1) $$, '23514', null, 'end before start is refused');
select lives_ok($$ select public.admin_save_regulation('IN-KL-EKM', 'bag_limit', current_date,
                     '{"en": {"title": "Vembanad pearl spot limit", "body": "Keep **five** a day"}}', 'new district rule',
                     p_species_slug => 'pearl-spot', p_indicative => false) $$,
  'a curator adds a district rule');
select lives_ok($$ select public.admin_save_regulation('IN-KL', 'size_limit', '2026-01-01',
                     '{"en": {"title": "Pearl spot: minimum 16 cm"}}', 'checked with the department',
                     p_id => '00000000-0000-4000-c143-000000000003', p_species_slug => 'pearl-spot', p_indicative => false) $$,
  'a curator corrects a rule');
select is((select count(*)::int from public.admin_list_regulations() where not indicative), 2, 'checked rules lose the placeholder mark');
reset role;
select is((select count(*)::int from private.audit_log where action like 'regulation.%'), 2, 'curator changes are audited');

select * from finish();
rollback;
