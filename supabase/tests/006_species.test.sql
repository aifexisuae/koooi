-- S4-01 species catalogue: names in four languages, public read of approved
-- species only, search, and curator-only audited changes (negative cases).
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(25);

-- Reference data ---------------------------------------------------------------------
select ok((select count(*) from public.species where review_state = 'approved') >= 38, 'at least 38 approved species');
select is_empty(
  $$ select s.slug, l.locale
       from public.species s
      cross join (values ('ml'), ('en'), ('hi'), ('ar')) l(locale)
      where s.review_state = 'approved'
        and not exists (select 1 from public.species_translations t where t.species_id = s.id and t.locale = l.locale) $$,
  'every approved species has a name in ml, en, hi and ar');
select ok(exists (select 1 from public.species where slug = 'denison-barb' and release_advised), 'Denison barb is marked release advised');

insert into public.species (slug, scientific_name, habitat, review_state) values ('test-draft', 'Testus draftus', 'marine', 'draft');
insert into public.species_translations (species_id, locale, common_name)
select id, 'en', 'Draft fish' from public.species where slug = 'test-draft';

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'angler@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000c', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-00000000000c', 'curator', 'test curator grant');

create function pg_temp.claims(p_sub uuid, p_aal text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- Anonymous ---------------------------------------------------------------------------
set local role anon;
select is((select count(*)::int from public.species where slug = 'test-draft'), 0, 'anon cannot see a draft species');
select is((select count(*)::int from public.species_translations t join public.species s on s.id = t.species_id where s.slug = 'test-draft'), 0,
  'anon cannot see names of a draft species');
select is((select common_name from public.list_species('ml') where slug = 'pearl-spot'), 'കരിമീൻ', 'list_species returns Malayalam names');
select is((select common_name from public.list_species('ar') where slug = 'pearl-spot'), 'سمكة البقعة اللؤلؤية', 'list_species returns Arabic names');
select is((select common_name from public.list_species('fr') where slug = 'pearl-spot'), 'Pearl spot', 'unknown locale falls back to English');
select is((select malayalam_name from public.list_species('en') where slug = 'pearl-spot'), 'കരിമീൻ', 'Malayalam name is always included');
select is((select slug from public.list_species('en', 'karimeen')), 'pearl-spot', 'search finds an alias');
select is((select slug from public.list_species('en', 'കരിമീ')), 'pearl-spot', 'search finds a Malayalam name');
select is((select slug from public.list_species('en', 'Lates')), 'asian-seabass', 'search finds a scientific name');
select is((select count(*)::int from public.list_species('en', 'Draft')), 0, 'search never returns a draft species');
select ok((select count(*) from public.list_species('en', null, 'marine')) > 0
  and not exists (select 1 from public.list_species('en', null, 'marine') where habitat <> 'marine'), 'habitat filter works');
select ok((select count(*) from public.list_species('en', null, null, 'IN-KL-EKM')) >= 38, 'Kerala species listed for a Kerala district');
select is((select names ->> 'hi' from public.get_species('rohu', 'en')), 'रोहू', 'get_species returns all names');
select is((select count(*)::int from public.get_species('test-draft', 'en')), 0, 'get_species hides a draft species');
select throws_ok($$ insert into public.species (slug, scientific_name, habitat) values ('x-y', 'X y', 'marine') $$, '42501', null, 'anon cannot insert species');
select throws_ok($$ select public.set_species_review_state('rohu', 'retired', 'no reason here') $$, '42501', null, 'anon cannot curate');

-- Signed-in angler ------------------------------------------------------------------
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000a', 'aal2');
set local role authenticated;
select throws_ok($$ update public.species set review_state = 'retired' $$, '42501', null, 'angler cannot update species directly');
select throws_ok($$ select public.set_species_review_state('rohu', 'retired', 'not a curator') $$, '42501', null, 'angler cannot curate');

-- Curator without MFA, then with MFA -------------------------------------------------
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c', 'aal1');
set local role authenticated;
select throws_ok($$ select public.set_species_review_state('rohu', 'retired', 'needs mfa first') $$, '42501', null, 'curator needs an MFA session');

reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000c', 'aal2');
set local role authenticated;
select lives_ok($$ select public.set_species_review_state('rohu', 'retired', 'duplicate entry test') $$, 'curator with MFA can retire a species');
select lives_ok($$ select public.set_species_name('catla', 'hi', 'कतला मछली', 'native review fix') $$, 'curator can fix a name');
select is((select count(*)::int from public.list_species('en') where slug = 'rohu'), 0, 'a retired species leaves the public list');

select * from finish();
rollback;
