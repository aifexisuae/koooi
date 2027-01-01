-- FR-01, FR-23: the home location can be any town in the world (owner
-- request, 1 Jan 2027), not one of a fixed list of districts.
-- Kept at town level: a name, the country and a position rounded to 0.1
-- degree (about 11 km), never the exact GPS position. Only the owner reads
-- it (profiles RLS). The known region, if any, is still worked out here so
-- region-scoped content, flags and rules keep working; it is empty elsewhere.
alter table public.profiles
  add column home_name         text check (char_length(btrim(home_name)) between 1 and 120),
  add column home_country_code text check (home_country_code ~ '^[A-Z]{2}$'),
  add column home_lat          numeric(3, 1) check (home_lat between -90 and 90),
  add column home_lng          numeric(4, 1) check (home_lng between -180 and 180),
  add constraint profiles_home_complete
    check (num_nonnulls(home_name, home_country_code, home_lat, home_lng) in (0, 4));

comment on column public.profiles.home_lat is 'Town level: rounded to 0.1 degree. Written by set_home_place only.';

create or replace function public.set_home_place(
  p_name text, p_country_code text, p_lat double precision, p_lng double precision)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_lat numeric;
  v_lng numeric;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if char_length(btrim(coalesce(p_name, ''))) not between 1 and 120
     or upper(coalesce(p_country_code, '')) !~ '^[A-Z]{2}$'
     or p_lat is null or p_lng is null
     or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'invalid place' using errcode = '22023';
  end if;
  v_lat := round(p_lat::numeric, 1);
  v_lng := round(p_lng::numeric, 1);
  update public.profiles
     set home_name = btrim(p_name),
         home_country_code = upper(p_country_code),
         home_lat = v_lat,
         home_lng = v_lng,
         region_id = private.locality_for(
           extensions.st_setsrid(extensions.st_makepoint(v_lng::double precision, v_lat::double precision), 4326)::extensions.geography)
   where id = v_uid;
end;
$$;

revoke all on function public.set_home_place(text, text, double precision, double precision) from public, anon;
grant execute on function public.set_home_place(text, text, double precision, double precision) to authenticated;

-- App versions from before this change still pick a district directly. Their
-- choice replaces the home place, so the two never disagree.
create or replace function private.clear_replaced_home()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.region_id is distinct from old.region_id
     and (new.home_name, new.home_country_code, new.home_lat, new.home_lng)
         is not distinct from (old.home_name, old.home_country_code, old.home_lat, old.home_lng) then
    new.home_name := null;
    new.home_country_code := null;
    new.home_lat := null;
    new.home_lng := null;
  end if;
  return new;
end;
$$;

revoke all on function private.clear_replaced_home() from public, anon, authenticated;

create trigger profiles_clear_replaced_home
  before update of region_id on public.profiles
  for each row execute function private.clear_replaced_home();

-- Town search (search-places Edge Function) has its own off switch.
insert into public.feature_flags (key, enabled, description) values
  ('places.search', true,
   'Worldwide town search for the home location (Open-Meteo geocoding; free tier is non-commercial)')
on conflict (key) do nothing;
