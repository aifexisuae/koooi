-- C-01 Device location (FR-03, privacy rule: private GPS never stored or
-- exposed). The app sends its current position to get the district it is
-- in, to label Today ("Near Ernakulam"). The position is used for this
-- lookup only and never stored or logged. Outside any known district the
-- answer is empty, so the app shows a generic label. Anyone may call it.
create or replace function public.locate_district(
  p_lat double precision, p_lng double precision, p_locale text default 'ml')
returns table (code text, name text, time_zone text)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_region uuid;
begin
  if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'invalid position' using errcode = '22023';
  end if;
  v_region := private.locality_for(
    extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography);
  return query
  select r.code, coalesce(t.name, en.name, r.code), r.time_zone
    from public.regions r
    left join public.region_translations t  on t.region_id  = r.id and t.locale  = p_locale
    left join public.region_translations en on en.region_id = r.id and en.locale = 'en'
   where r.id = v_region;
end;
$$;

revoke all on function public.locate_district(double precision, double precision, text) from public;
grant execute on function public.locate_district(double precision, double precision, text) to anon, authenticated;
