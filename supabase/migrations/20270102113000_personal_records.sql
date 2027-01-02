-- Personal records (F03): the longest and the heaviest catch of each fish,
-- each with the catch it came from. The two are independent. Nothing is
-- stored: like my_collection, the answer is worked out from the caller's own
-- live catches (row level security applies), so editing or deleting the
-- record catch hands the record to the next best at once.
--
-- Equal catches: the earliest keeps the record, then the lowest id.
-- Sizes are the angler's own. Checked records for public boards come later.
-- No position is returned.
--
-- Off until the owner turns on diary.records.
-- Rollback: drop function public.my_records(text);
--           delete from public.feature_flags where key = 'diary.records';

insert into public.feature_flags (key, enabled, description) values
  ('diary.records', false, 'Personal records in the diary: longest and heaviest of each fish, with its catch')
on conflict (key) do nothing;

create function public.my_records(p_locale text default 'ml')
returns jsonb
language plpgsql
stable
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.get_flags() f where f.key = 'diary.records' and f.enabled) then
    raise exception 'personal records are switched off' using errcode = '55000';
  end if;
  return (
    with mine as (
      select c.id, c.species_id, c.caught_at, c.length_mm, c.weight_g
        from public.catches c
       where c.owner_id = v_uid and c.deleted_at is null and c.species_id is not null
    ),
    longest as (
      select distinct on (m.species_id) m.species_id,
             jsonb_build_object('catch_id', m.id, 'value', m.length_mm, 'caught_at', m.caught_at) as best
        from mine m where m.length_mm is not null
       order by m.species_id, m.length_mm desc, m.caught_at, m.id
    ),
    heaviest as (
      select distinct on (m.species_id) m.species_id,
             jsonb_build_object('catch_id', m.id, 'value', m.weight_g, 'caught_at', m.caught_at) as best
        from mine m where m.weight_g is not null
       order by m.species_id, m.weight_g desc, m.caught_at, m.id
    )
    select jsonb_build_object('records', coalesce(jsonb_agg(
             jsonb_build_object(
               'slug', s.slug,
               'name', coalesce(t.common_name, en.common_name, s.scientific_name),
               'longest', l.best,
               'heaviest', h.best)
             order by s.sort_order, s.slug), '[]'::jsonb))
      from public.species s
      left join longest l on l.species_id = s.id
      left join heaviest h on h.species_id = s.id
      left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
      left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
     where s.review_state = 'approved' and (l.best is not null or h.best is not null)
  );
end;
$$;

revoke all on function public.my_records(text) from public, anon;
grant execute on function public.my_records(text) to authenticated;
