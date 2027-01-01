-- FR-01 / FR-23 home place: any town in the world, kept at town level, set
-- only by its owner; known regions are still derived on the server.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(18);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'b@example.test', 'authenticated', 'authenticated');

set local role anon;
select throws_ok($$ select public.set_home_place('Lisbon', 'PT', 38.72, -9.14) $$, '42501', null, 'guests cannot set a home');
reset role;

select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-a000-00000000000a","role":"authenticated"}', true);
set local role authenticated;

select lives_ok($$ select public.set_home_place(' Lisbon, Portugal ', 'pt', 38.7223, -9.1393) $$, 'a town outside every known region');
select results_eq($$ select home_name, home_country_code, home_lat, home_lng, region_id from public.profiles $$,
  $$ values ('Lisbon, Portugal'::text, 'PT'::text, 38.7, -9.1, null::uuid) $$, 'stored at town level, with no region');

select lives_ok($$ select public.set_home_place('Auckland, New Zealand', 'NZ', -36.85, 174.76) $$, 'southern and eastern hemisphere');
select results_eq($$ select home_lat, home_lng from public.profiles $$, $$ values (-36.9, 174.8) $$, 'rounded to 0.1 degree');

select lives_ok($$ select public.set_home_place('Abu Dhabi, United Arab Emirates', 'AE', 24.47, 54.37) $$, 'a town in a known region');
select is((select r.code from public.profiles p join public.regions r on r.id = p.region_id), 'AE-AZ-AUH', 'its region is worked out');
select lives_ok($$ select public.set_home_place('Kochi, India', 'IN', 9.93, 76.26) $$, 'and for Kerala');
select is((select r.code from public.profiles p join public.regions r on r.id = p.region_id), 'IN-KL-EKM', 'Kochi is in Ernakulam');

select throws_ok($$ select public.set_home_place('  ', 'PT', 38.7, -9.1) $$, '22023', null, 'a name is needed');
select throws_ok($$ select public.set_home_place('X', 'Portugal', 38.7, -9.1) $$, '22023', null, 'a country code is needed');
select throws_ok($$ select public.set_home_place('X', 'PT', 91, 0) $$, '22023', null, 'the position must exist');
select throws_ok($$ select public.set_home_place('X', 'PT', null, 0) $$, '22023', null, 'the position is needed');
select throws_ok($$ update public.profiles set home_lat = 38.7223 $$, '42501', null, 'the columns cannot be written directly');

-- An older app picks a district: the home place gives way.
select lives_ok($$ update public.profiles set region_id = (select id from public.regions where code = 'IN-KL-TSR') $$, 'older apps can still pick a district');
select is((select home_name from public.profiles), null, 'the replaced home place is cleared');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-a000-00000000000b","role":"authenticated"}', true);
select is_empty($$ select 1 from public.profiles where id = '00000000-0000-4000-a000-00000000000a' $$, 'another user cannot read it');
reset role;
select is((select home_name from public.profiles where id = '00000000-0000-4000-a000-00000000000b'), null, 'setting a home changed only its owner');

select * from finish();
rollback;
