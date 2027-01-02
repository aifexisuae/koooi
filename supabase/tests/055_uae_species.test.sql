-- The UAE fish list: complete names, linked to the country, found from every
-- emirate, and no wider access than before.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(15);

select is((select count(*)::int from public.species where source like 'Koooi UAE list%' and review_state = 'approved'), 33, '33 new fish');
select is((select count(*)::int from public.species_regions sr join public.regions r on r.id = sr.region_id where r.code = 'AE'), 49, '49 fish on the UAE list');
select is_empty($$ select t.locale, t.common_name from public.species_translations t
                     join public.species s on s.id = t.species_id where s.review_state = 'approved'
                    group by 1, 2 having count(*) > 1 $$, 'no two fish share a name in any language');
select is_empty($$ select t.species_id from public.species_translations t join public.species s on s.id = t.species_id
                    where s.source like 'Koooi UAE list%'
                      and ((t.locale = 'ar' and t.common_name !~ '[؀-ۿ]') or (t.locale = 'ml' and t.common_name !~ '[ഀ-ൿ]')
                        or (t.locale = 'hi' and t.common_name !~ '[ऀ-ॿ]') or (t.locale = 'en' and t.common_name !~ '^[A-Za-z -]+$')) $$,
  'every name is in its own script');

set local role anon;
select is((select count(*)::int from public.list_species('en', null, null, 'AE')), 49, 'the country');
select is((select count(*)::int from public.list_species('en', null, null, 'AE-DU')), 49, 'an emirate');
select is((select count(*)::int from public.list_species('en', null, null, 'AE-DU-DXB')), 49, 'a district');
select is((select count(*)::int from public.list_species('en', null, null, 'IN-KL-EKM')), 38, 'Kerala is unchanged');
select is((select slug from public.list_species('en', 'hamour')), 'orange-spotted-grouper', 'found by its local name');
select is((select slug from public.list_species('ar', 'كنعد', null, 'AE')), 'seer-fish', 'a fish Kerala shares is found by its UAE name');
select is((select slug from public.list_species('en', 'Acanthopagrus latus')), 'arabian-yellowfin-seabream', 'the older scientific name still finds it');
select throws_ok($$ insert into public.species_regions (species_id, region_id) select s.id, r.id from public.species s, public.regions r limit 1 $$, '42501', null, 'guests cannot change a list');
reset role;

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated');
update public.feature_flags set enabled = true where key = 'diary.collection';
do $do$ begin perform set_config('request.jwt.claims',
  '{"sub":"00000000-0000-4000-a000-00000000000a","role":"authenticated","aal":"aal1"}', true); end $do$;
set local role authenticated;
select throws_ok($$ update public.species set review_state = 'retired' $$, '42501', null, 'nor can a signed-in angler');
do $do$ begin
  perform * from public.save_catch('a1111111-1111-4111-8111-111111111111', '2026-12-05T06:00Z', 'orange-spotted-grouper', p_weight_g => 2000, p_lat => 25.2, p_lng => 55.3);
end $do$;
select is((public.my_collection('en', 'AE') ->> 'total')::int, 49, 'the collection offers the UAE list');
select is((public.my_collection('en', 'AE') ->> 'caught')::int, 1, 'and a Dubai hamour unlocks its card');
reset role;

select * from finish();
rollback;
