-- My Fish Collection (F01): which fish of a region the angler has caught.
-- Nothing is stored. The answer is worked out from the catches each time, so
-- a deleted, edited or restored catch is always counted correctly and the
-- same fish can never unlock twice. Only the caller's own catches are read
-- (row level security applies), and no position is returned.
--
-- p_region_code picks one of the returned regions: its list is the total, and
-- only catches made inside it count. Without a region every approved fish is
-- the total and every catch counts, wherever it was made. Regions come from
-- species_regions, so a new region appears once its fish are approved.
--
-- Off until the owner turns on diary.collection.
-- Rollback: drop function public.my_collection(text, text);
--           delete from public.feature_flags where key = 'diary.collection';

insert into public.feature_flags (key, enabled, description) values
  ('diary.collection', false, 'My Fish Collection in the diary: fish caught and still to catch, by region')
on conflict (key) do nothing;

create function public.my_collection(p_locale text default 'ml', p_region_code text default null)
returns jsonb
language plpgsql
stable
security invoker
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_uid uuid := auth.uid();
  v_region uuid;
  v_result jsonb;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.get_flags() f where f.key = 'diary.collection' and f.enabled) then
    raise exception 'the collection is switched off' using errcode = '55000';
  end if;
  if p_region_code is not null then
    select r.id into v_region from public.regions r
     where r.code = p_region_code and r.enabled
       and exists (select 1 from public.species_regions sr
                     join public.species s on s.id = sr.species_id and s.review_state = 'approved'
                    where sr.region_id = r.id);
    if v_region is null then
      raise exception 'no fish list for this region' using errcode = '22023';
    end if;
  end if;

  with recursive inside as (
    select v_region as id where v_region is not null
    union all
    select r.id from public.regions r join inside i on r.parent_id = i.id
  ),
  above as (
    select v_region as id where v_region is not null
    union all
    select r.parent_id from public.regions r join above a on r.id = a.id where r.parent_id is not null
  ),
  listed as (
    select s.* from public.species s
     where s.review_state = 'approved'
       and (v_region is null
            or exists (select 1 from public.species_regions sr
                        where sr.species_id = s.id
                          and (sr.region_id in (select id from inside) or sr.region_id in (select id from above))))
  ),
  mine as (
    select c.* from public.catches c
     where c.owner_id = v_uid and c.deleted_at is null and c.species_id is not null
  ),
  counted as (
    select m.* from mine m
     where v_region is null or m.public_locality_id in (select id from inside)
  ),
  progress as (
    select c.species_id, count(*) as n, min(c.caught_at) as first_at, max(c.caught_at) as last_at,
           max(c.weight_g) as best_g, max(c.length_mm) as best_mm
      from counted c group by c.species_id
  ),
  cards as (
    select l.slug, l.scientific_name, l.habitat, l.release_advised, l.sort_order,
           coalesce(t.common_name, en.common_name, ml.common_name, l.scientific_name) as name,
           ml.common_name as malayalam_name,
           p.n, p.first_at, p.last_at, p.best_g, p.best_mm,
           (select m.object_path from public.catch_media m join counted c on c.id = m.catch_id
             where c.species_id = l.id and m.upload_state in ('uploaded', 'processed')
             order by c.caught_at desc, m.created_at, m.id limit 1) as photo_path
      from listed l
      left join progress p on p.species_id = l.id
      left join public.species_translations t  on t.species_id  = l.id and t.locale  = p_locale
      left join public.species_translations en on en.species_id = l.id and en.locale = 'en'
      left join public.species_translations ml on ml.species_id = l.id and ml.locale = 'ml'
  )
  select jsonb_build_object(
    'region', p_region_code,
    'total', (select count(*) from cards),
    'caught', (select count(*) from cards where n > 0),
    -- Identified catches with no district: they count everywhere, in no region.
    'without_place', (select count(*) from mine where public_locality_id is null),
    'regions', coalesce((
      select jsonb_agg(jsonb_build_object('code', x.code, 'name', x.name) order by x.name, x.code)
        from (select r.code, coalesce(t.name, en.name, r.code) as name
                from public.regions r
                left join public.region_translations t  on t.region_id  = r.id and t.locale  = p_locale
                left join public.region_translations en on en.region_id = r.id and en.locale = 'en'
               where r.enabled
                 and exists (select 1 from public.species_regions sr
                               join public.species s on s.id = sr.species_id and s.review_state = 'approved'
                              where sr.region_id = r.id)) x), '[]'::jsonb),
    'species', coalesce((
      select jsonb_agg(jsonb_build_object(
               'slug', c.slug, 'name', c.name, 'malayalam_name', c.malayalam_name,
               'scientific_name', c.scientific_name, 'habitat', c.habitat,
               'release_advised', c.release_advised, 'count', coalesce(c.n, 0),
               'first_at', c.first_at, 'last_at', c.last_at,
               'best_g', c.best_g, 'best_mm', c.best_mm, 'photo_path', c.photo_path)
             order by c.sort_order, c.slug)
        from cards c), '[]'::jsonb)
  ) into v_result;
  return v_result;
end;
$$;

revoke all on function public.my_collection(text, text) from public, anon;
grant execute on function public.my_collection(text, text) to authenticated;
