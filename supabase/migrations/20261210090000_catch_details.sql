-- Catch details (diary, FR-06): tackle, water and the weather when the fish
-- was caught. Owner-only like the rest of the catch row: these fields never
-- appear in share links or community posts, which list their public fields
-- one by one. The weather is a copy of the forecast the phone showed; the
-- server does not fetch it.
--
-- Sync is behind the diary.catch_details flag (off by default) so phones
-- keep the details local until the owner turns it on.

alter table public.catches
  add column hook_size    text check (hook_size is null or char_length(hook_size) <= 20),
  add column technique    text check (technique is null or technique in
                            ('trolling', 'jigging', 'bottom', 'popping', 'casting',
                             'liveBait', 'handline', 'spinning', 'fly', 'other')),
  add column depth_m      numeric(6, 1) check (depth_m is null or depth_m between 0 and 11000),
  add column water_temp_c numeric(4, 1) check (water_temp_c is null or water_temp_c between -2 and 40),
  add column tide_state   text check (tide_state is null or tide_state in ('rising', 'falling', 'high', 'low')),
  add column weather_code smallint check (weather_code is null or weather_code between 0 and 99),
  add column air_temp_c   numeric(4, 1) check (air_temp_c is null or air_temp_c between -60 and 60),
  add column wind_kmh     numeric(5, 1) check (wind_kmh is null or wind_kmh between 0 and 400),
  add column wind_dir_deg smallint check (wind_dir_deg is null or wind_dir_deg between 0 and 360),
  add column wave_m       numeric(4, 1) check (wave_m is null or wave_m between 0 and 30);

insert into public.feature_flags (key, enabled, description) values
  ('diary.catch_details', false,
   'Sync catch details (tackle, depth, water temperature, tide, weather) to the account')
on conflict (key) do nothing;

create or replace function private.catch_details_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'diary.catch_details'), false);
$$;

revoke all on function private.catch_details_on() from public, anon, authenticated;

-- Both functions run as definer because anglers cannot read the flags table;
-- each one filters on the caller's own rows.

-- Replaces the details of one of my catches (null clears a field). Uses the
-- same optimistic version as save_catch; returns the new version.
create or replace function public.save_catch_details(
  p_catch_id uuid, p_base_version integer,
  p_hook_size text default null, p_technique text default null,
  p_depth_m numeric default null, p_water_temp_c numeric default null,
  p_tide_state text default null, p_weather_code integer default null,
  p_air_temp_c numeric default null, p_wind_kmh numeric default null,
  p_wind_dir_deg integer default null, p_wave_m numeric default null)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_version integer;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if not private.catch_details_on() then
    raise exception 'catch details disabled' using errcode = '55000';
  end if;
  select c.version into v_version from public.catches c
   where c.id = p_catch_id and c.owner_id = v_uid and c.deleted_at is null
   for update;
  if not found then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;
  if p_base_version is not null and p_base_version <> v_version then
    raise exception 'version conflict' using errcode = '40001', detail = format('server version %s', v_version);
  end if;
  update public.catches c
     set hook_size = nullif(btrim(p_hook_size), ''), technique = p_technique,
         depth_m = p_depth_m, water_temp_c = p_water_temp_c, tide_state = p_tide_state,
         weather_code = p_weather_code, air_temp_c = p_air_temp_c, wind_kmh = p_wind_kmh,
         wind_dir_deg = p_wind_dir_deg, wave_m = p_wave_m
   where c.id = p_catch_id and c.owner_id = v_uid
  returning c.version into v_version;
  return v_version;
end;
$$;

-- Details of my catches changed since a time, for other phones.
create or replace function public.list_my_catch_details(p_since timestamptz default null)
returns table (
  client_uuid uuid, hook_size text, technique text, depth_m numeric, water_temp_c numeric,
  tide_state text, weather_code integer, air_temp_c numeric, wind_kmh numeric,
  wind_dir_deg integer, wave_m numeric, version integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.catch_details_on() then
    raise exception 'catch details disabled' using errcode = '55000';
  end if;
  if (select auth.uid()) is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  return query
    select c.client_uuid, c.hook_size, c.technique, c.depth_m, c.water_temp_c, c.tide_state,
           c.weather_code::integer, c.air_temp_c, c.wind_kmh, c.wind_dir_deg::integer, c.wave_m, c.version
      from public.catches c
     where c.owner_id = (select auth.uid())
       and c.deleted_at is null
       and (p_since is null or c.updated_at > p_since);
end;
$$;

revoke all on function public.save_catch_details(uuid, integer, text, text, numeric, numeric, text, integer, numeric, numeric, integer, numeric) from public, anon;
revoke all on function public.list_my_catch_details(timestamptz) from public, anon;
grant execute on function public.save_catch_details(uuid, integer, text, text, numeric, numeric, text, integer, numeric, numeric, integer, numeric) to authenticated;
grant execute on function public.list_my_catch_details(timestamptz) to authenticated;
