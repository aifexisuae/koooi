-- S6-05 blog: curators (MFA + reason) save drafts with English required;
-- a different curator publishes; guests read published articles only, in
-- their language with English fallback; editing unpublishes; tables closed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(18);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c1', 'cur1@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c2', 'cur2@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000c1', 'curator', 'test curator one'),
  ('00000000-0000-4000-a000-0000000000c2', 'curator', 'test curator two');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- Anglers cannot write; tables are closed.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_save_article('tides-101', 'guide',
  '{"en": {"title": "Tides 101", "body": "How tides move fish along the coast."}}', 'new article') $$,
  '42501', null, 'anglers cannot write articles');
select throws_ok($$ select * from public.articles $$, '42501', null, 'articles table is closed');
select throws_ok($$ select * from public.article_translations $$, '42501', null, 'article texts table is closed');
reset role;

-- Curator one writes a draft in English and Malayalam.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_list_articles() $$, '42501', null, 'curators need MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000c1', 'aal2');
set local role authenticated;
select throws_ok($$ select public.admin_save_article('tides-101', 'guide',
  '{"ml": {"title": "വേലിയേറ്റം", "body": "വേലിയേറ്റവും മീനും തമ്മിലുള്ള ബന്ധം."}}', 'new article') $$,
  '22023', null, 'English is required');
select lives_ok($$ select public.admin_save_article('tides-101', 'guide',
  '{"en": {"title": "Tides 101", "summary": "Read the tide", "body": "How tides move fish along the coast."},
    "ml": {"title": "വേലിയേറ്റം 101", "body": "വേലിയേറ്റവും മീനും തമ്മിലുള്ള ബന്ധം, തീരത്ത്."}}', 'new article') $$,
  'a curator saves a draft');
select is((select languages from public.admin_list_articles() where slug = 'tides-101'), array['en', 'ml'], 'the draft has two languages');
select lives_ok($$ select public.admin_article_transition('tides-101', 'submit', 'ready for review') $$, 'the author submits for review');
select throws_ok($$ select public.admin_article_transition('tides-101', 'publish', 'publishing it') $$,
  '42501', null, 'the last editor cannot publish');
reset role;

-- Drafts and reviews are not public.
select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select count(*)::int from public.list_articles('en')), 0, 'articles in review are not listed');
reset role;

-- Curator two publishes.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c2', 'aal2');
set local role authenticated;
select lives_ok($$ select public.admin_article_transition('tides-101', 'publish', 'checked the facts') $$,
  'a second curator publishes');
reset role;
select is((select count(*)::int from private.audit_log where action = 'article.publish'), 1, 'publishing is audited');

-- Guests read it in Malayalam, and in Hindi with English fallback.
select set_config('request.jwt.claims', '', true);
set local role anon;
select is((select title from public.list_articles('ml')), 'വേലിയേറ്റം 101', 'guests read the Malayalam title');
select is((select locale from public.get_article('tides-101', 'hi')), 'en', 'Hindi falls back to English');
select is((select body from public.get_article('tides-101', 'hi')), 'How tides move fish along the coast.', 'the fallback body is English');
select throws_ok($$ select public.admin_list_articles() $$, '42501', null, 'guests cannot list drafts');
reset role;

-- Editing a published article takes it off the site until reviewed again.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c2', 'aal2');
set local role authenticated;
select lives_ok($$ select public.admin_save_article('tides-101', 'guide',
  '{"en": {"title": "Tides 101 (updated)", "body": "How tides move fish along the coast, updated."}}', 'fix a typo') $$,
  'a curator edits the published article');
reset role;
set local role anon;
select is((select count(*)::int from public.list_articles('en')), 0, 'an edited article leaves the site until reviewed');
reset role;

select * from finish();
rollback;
