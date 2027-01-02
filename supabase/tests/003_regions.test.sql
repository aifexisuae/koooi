-- S2-04 regions: hierarchy, localized names, public read of enabled regions only.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(26);

-- Reference data ---------------------------------------------------------------------
select is((select count(*)::int from public.regions where level = 'district' and code like 'IN-KL-%'), 14, 'Kerala has 14 districts');
select is_empty(
  $$ select r.code, l.locale
       from public.regions r
      cross join (values ('ml'), ('en'), ('hi'), ('ar')) l(locale)
      where r.enabled
        and not exists (select 1 from public.region_translations t where t.region_id = r.id and t.locale = l.locale) $$,
  'every enabled region has a name in ml, en, hi and ar');
select throws_ok($$ insert into public.regions (code, level) values ('IN-XX', 'state') $$, '23514', null, 'a state must have a parent');
select throws_ok($$ insert into public.regions (code, level, parent_id) select 'OM', 'country', id from public.regions where code = 'IN' $$,
  '23514', null, 'a country cannot have a parent');

select is((select p.code || '/' || c.code from public.regions r join public.regions p on p.id = r.parent_id join public.regions c on c.id = p.parent_id
            where r.code = 'AE-AZ-AUH'), 'AE-AZ/AE', 'Abu Dhabi sits under its emirate and the UAE');
select is((select array_agg(distinct time_zone) from public.regions where code like 'AE%'), array['Asia/Dubai'], 'UAE regions use UAE time');
select is((select count(*)::int from public.regions where code like 'AE-%' and level = 'district' and boundary is not null and extensions.st_isvalid(boundary)), 7,
  'all seven emirates have a district with a valid border');
select is((select name from public.list_regions('ar') where code = 'AE-DU-DXB'), 'دبي', 'the district picker offers Dubai in Arabic');

-- A disabled synthetic test region, enabled later by data only (T24).
insert into public.regions (code, level, parent_id, enabled, sort_order)
select 'IN-KL-ZZZ', 'district', id, false, 99 from public.regions where code = 'IN-KL';
insert into public.region_translations (region_id, locale, name)
select id, 'en', 'Test District' from public.regions where code = 'IN-KL-ZZZ';

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'a@example.test', 'authenticated', 'authenticated');

-- Anonymous ---------------------------------------------------------------------------
set local role anon;
select is((select count(*)::int from public.regions), 31, 'anon sees the 31 enabled regions');
select is((select count(*)::int from public.regions where code = 'IN-KL-ZZZ'), 0, 'anon cannot see a disabled region');
select is((select count(*)::int from public.region_translations t join public.regions r on r.id = t.region_id where r.code = 'IN-KL-ZZZ'), 0,
  'anon cannot see names of a disabled region');
select is((select name from public.list_regions('ml') where code = 'IN-KL-EKM'), 'എറണാകുളം', 'list_regions returns Malayalam names');
select is((select name from public.list_regions('ar') where code = 'IN-KL'), 'كيرالا', 'list_regions returns Arabic names');
select is((select name from public.list_regions('en') where code = 'AE-AZ-AUH' and level = 'district'), 'Abu Dhabi', 'the district picker offers Abu Dhabi');
select is((select name from public.list_regions('fr') where code = 'IN-KL'), 'Kerala', 'unknown locale falls back to English');
select throws_ok($$ insert into public.regions (code, level) values ('OM', 'country') $$, '42501', null, 'anon cannot insert regions');
select throws_ok($$ update public.regions set enabled = false $$, '42501', null, 'anon cannot update regions');
select throws_ok($$ insert into public.region_translations (region_id, locale, name) select id, 'ml', 'x' from public.regions limit 1 $$,
  '42501', null, 'anon cannot write region names');
reset role;

-- Signed-in user ---------------------------------------------------------------------
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-a000-00000000000a","role":"authenticated"}', true);
set local role authenticated;
select throws_ok($$ delete from public.regions $$, '42501', null, 'user cannot delete regions');
select lives_ok($$ update public.profiles set region_id = (select id from public.regions where code = 'AE-AZ-AUH') $$, 'user sets Abu Dhabi as home district');
select is((select r.code from public.profiles p join public.regions r on r.id = p.region_id), 'AE-AZ-AUH', 'Abu Dhabi saved on the profile');
select lives_ok($$ update public.profiles set region_id = (select id from public.regions where code = 'IN-KL-TSR') $$, 'user sets home district');
select throws_ok($$ update public.profiles set region_id = gen_random_uuid() $$, '23503', null, 'unknown region id is rejected');
reset role;

select is((select r.code from public.profiles p join public.regions r on r.id = p.region_id
            where p.id = '00000000-0000-4000-a000-00000000000a'), 'IN-KL-TSR', 'profile region saved');

-- Enabling the test region by data makes it visible without code changes (T24).
update public.regions set enabled = true where code = 'IN-KL-ZZZ';
set local role anon;
select is((select count(*)::int from public.list_regions('ml') where code = 'IN-KL-ZZZ'), 1, 'region enabled by data appears in the list');
select is((select name from public.list_regions('ml') where code = 'IN-KL-ZZZ'), 'Test District', 'missing Malayalam name falls back to English');
reset role;

select * from finish();
rollback;
