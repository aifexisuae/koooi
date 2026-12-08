-- S4-06 conditions: flags off by default, coarse grid cells, cache hidden
-- from clients, service-role-only access, kill switch and cache expiry.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(11);

select is((select enabled from public.feature_flags where key = 'map.osm_tiles'), false, 'map tiles flag off by default');
select is((select enabled from public.feature_flags where key = 'conditions.open_meteo'), false, 'forecast flag off by default');
select is(private.conditions_cell(9.5851, 76.5229), '9.6,76.5', 'positions are rounded to a 0.1 degree cell');
select is(private.conditions_cell(-0.04, -0.06), '0.0,-0.1', 'cells near zero keep their format');
select throws_ok($$ select private.conditions_cell(95, 10) $$, '22023', null, 'invalid coordinates rejected');

set local role authenticated;
select throws_ok($$ select * from public.conditions_cache $$, '42501', null, 'anglers cannot read the cache');
select throws_ok($$ select * from public.begin_conditions(9.5, 76.5) $$, '42501', null, 'anglers cannot call the service function');
reset role;

set local role service_role;
select throws_ok($$ select * from public.begin_conditions(9.5, 76.5) $$, 'P0001', 'conditions disabled', 'kill switch stops forecasts');
reset role;
update public.feature_flags set enabled = true where key = 'conditions.open_meteo';

set local role service_role;
select is((select payload from public.begin_conditions(9.58, 76.52)), null, 'no cached forecast yet');
select public.store_conditions('9.6,76.5', '{"source": "open-meteo"}');
select is((select payload ->> 'source' from public.begin_conditions(9.61, 76.54)), 'open-meteo', 'nearby request reuses the cached cell');
reset role;

update public.conditions_cache set fetched_at = now() - interval '2 hours';
set local role service_role;
select is((select payload from public.begin_conditions(9.6, 76.5)), null, 'stale forecasts are fetched again');
reset role;

select * from finish();
rollback;
