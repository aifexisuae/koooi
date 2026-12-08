-- S5-01 Diary insights (FR-17): extends my_diary_stats with species count,
-- personal bests, zero-catch trips and breakdowns by moon phase, spot and
-- time of day. Same signature and grants; still owner-only (security
-- invoker over RLS-protected tables plus an explicit owner filter).

-- Moon phase index 0-7 (new, waxing crescent, first quarter, waxing gibbous,
-- full, waning gibbous, last quarter, waning crescent) uses the same
-- approximation as the mobile app: synodic month 29.530588853 days from a
-- reference new moon (6 Jan 2000 18:14 UTC). Time-of-day bands use the pilot
-- region's clock (Asia/Kolkata): dawn 04-08, day 08-16, dusk 16-20, night.
-- Both are computed inline so callers need nothing from the private schema.

create or replace function public.my_diary_stats(p_locale text default 'ml', p_from timestamptz default null)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  with mine as (
    select c.* from public.catches c
     where c.owner_id = (select auth.uid()) and c.deleted_at is null
       and (p_from is null or c.caught_at >= p_from)
  ),
  tagged as (
    select m.caught_at,
           (floor(mod((extract(epoch from m.caught_at) - 947182440) / 86400.0, 29.530588853)
                  / 29.530588853 * 8 + 0.5)::int % 8) as phase,
           extract(hour from m.caught_at at time zone 'Asia/Kolkata')::int as h
      from mine m
  ),
  named as (
    select s.id, s.slug, coalesce(t.common_name, en.common_name) as name
      from public.species s
      left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
      left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
  )
  select jsonb_build_object(
    'catches', (select count(*) from mine),
    'released', (select count(*) from mine where released),
    'heaviest_g', (select max(weight_g) from mine),
    'species', (select count(distinct species_id) from mine),
    'zero_catch_trips', (
      select count(*) from public.trips t
       where t.owner_id = (select auth.uid()) and t.deleted_at is null
         and (p_from is null or t.started_at >= p_from)
         and (t.zero_catch or not exists (
               select 1 from public.catches c where c.trip_id = t.id and c.deleted_at is null))),
    'by_species', coalesce((
      select jsonb_agg(jsonb_build_object('slug', x.slug, 'name', x.name, 'count', x.n, 'best_g', x.best)
                       order by x.n desc, x.slug)
        from (select n.slug, n.name, count(*) as n, max(m.weight_g) as best
                from mine m join named n on n.id = m.species_id
               group by n.slug, n.name) x), '[]'::jsonb),
    'by_month', coalesce((
      select jsonb_agg(jsonb_build_object('month', x.m, 'count', x.n) order by x.m)
        from (select to_char(caught_at at time zone 'Asia/Kolkata', 'YYYY-MM') as m, count(*) as n
                from mine group by 1) x), '[]'::jsonb),
    'by_moon', coalesce((
      select jsonb_agg(jsonb_build_object('phase', x.p, 'count', x.n) order by x.p)
        from (select phase as p, count(*) as n from tagged group by 1) x), '[]'::jsonb),
    'by_time', coalesce((
      select jsonb_agg(jsonb_build_object('band', x.b, 'count', x.n)
                       order by array_position(array['dawn', 'day', 'dusk', 'night'], x.b))
        from (select case when h >= 4 and h < 8 then 'dawn' when h >= 8 and h < 16 then 'day'
                     when h >= 16 and h < 20 then 'dusk' else 'night' end as b, count(*) as n
                from tagged group by 1) x), '[]'::jsonb),
    'by_spot', coalesce((
      select jsonb_agg(jsonb_build_object('spot_id', x.id, 'label', x.label, 'count', x.n)
                       order by x.n desc, x.label)
        from (select p.id, p.label, count(*) as n
                from mine m join public.private_spots p
                  on p.id = m.spot_id and p.owner_id = (select auth.uid()) and p.deleted_at is null
               group by p.id, p.label) x), '[]'::jsonb)
  );
$$;

