-- S4-06 conditions: real map tiles and weather / marine forecasts from free
-- sources, each behind its own flag (off by default).
--
-- Forecasts are fetched by the get-conditions Edge Function and cached per
-- 0.1 degree grid cell (about 11 km), so exact angler positions are never
-- sent to the weather provider and repeat requests cost nothing.

insert into public.feature_flags (key, enabled, description) values
  ('map.osm_tiles', false,
   'Real map tiles from OpenStreetMap (attribution shown; heavy use needs a tile provider)'),
  ('conditions.open_meteo', false,
   'Weather and marine forecasts from Open-Meteo (free tier is non-commercial; paid plan before launch)')
on conflict (key) do nothing;

insert into public.app_config (key, value, value_type, is_public, description) values
  ('conditions.cache_minutes', '60', 'integer', false, 'Minutes a forecast for one grid cell is reused')
on conflict (key) do nothing;

create table public.conditions_cache (
  cell        text primary key check (cell ~ '^-?[0-9]{1,2}\.[0-9],-?[0-9]{1,3}\.[0-9]$'),
  payload     jsonb not null check (jsonb_typeof(payload) = 'object'),
  fetched_at  timestamptz not null default now()
);

alter table public.conditions_cache enable row level security;
-- No policies and no grants: only the functions below touch it.

-- Grid cell for a position, rounded to 0.1 degree.
create or replace function private.conditions_cell(p_lat double precision, p_lng double precision)
returns text
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'invalid coordinates' using errcode = '22023';
  end if;
  return to_char(round(p_lat::numeric, 1), 'FM990.0') || ',' || to_char(round(p_lng::numeric, 1), 'FM9990.0');
end;
$$;

revoke all on function private.conditions_cell(double precision, double precision) from public, anon, authenticated;

-- Service role (the Edge Function): checks the kill switch and returns the
-- grid cell, its centre and any fresh cached forecast.
create or replace function public.begin_conditions(p_lat double precision, p_lng double precision)
returns table (cell text, lat double precision, lng double precision, payload jsonb)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_cell text := private.conditions_cell(p_lat, p_lng);
  v_minutes integer;
begin
  if not coalesce((select f.enabled from public.feature_flags f where f.key = 'conditions.open_meteo'), false) then
    raise exception 'conditions disabled' using errcode = 'P0001', hint = 'conditions_disabled';
  end if;
  select (c.value #>> '{}')::integer into v_minutes from public.app_config c where c.key = 'conditions.cache_minutes';
  return query
    select v_cell,
           round(p_lat::numeric, 1)::double precision,
           round(p_lng::numeric, 1)::double precision,
           (select k.payload from public.conditions_cache k
             where k.cell = v_cell
               and k.fetched_at > now() - make_interval(mins => coalesce(v_minutes, 60)));
end;
$$;

create or replace function public.store_conditions(p_cell text, p_payload jsonb)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.conditions_cache (cell, payload, fetched_at)
  values (p_cell, p_payload, now())
  on conflict (cell) do update set payload = excluded.payload, fetched_at = excluded.fetched_at;
$$;

revoke all on function public.begin_conditions(double precision, double precision) from public, anon, authenticated;
revoke all on function public.store_conditions(text, jsonb) from public, anon, authenticated;
grant execute on function public.begin_conditions(double precision, double precision) to service_role;
grant execute on function public.store_conditions(text, jsonb) to service_role;
