-- Carry catch edits and deletions to what was made from the catch (FR-05,
-- FR-08, FR-09). Posts and event entries hold a copy of the catch's public
-- fields, taken when they were made, so until now a deleted catch stayed in
-- the feed and a corrected weight never reached the organiser.
--
-- Community post: follows the catch, and goes when the catch goes.
-- Event entry, while results are not published: goes (withdrawn) when the
-- catch goes; an edit to what the event judges updates the entry, marks it
-- edited and puts an accepted entry back to pending. Rejected entries stay
-- rejected. Once results are published nothing changes: they are frozen.
--
-- Rollback: drop trigger catches_z_carry on public.catches; drop function
-- private.catch_carry(), private.entry_eligible(uuid); recreate
-- event_review_queue and review_entry from 20261208121000_events.sql; drop
-- column event_entries.edited_at.

alter table public.event_entries add column edited_at timestamptz;

create or replace function private.catch_carry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event uuid;
  v_gone boolean := new.deleted_at is not null and old.deleted_at is null;
begin
  if new.deleted_at is not null and not v_gone then
    return null;
  end if;

  if v_gone then
    update public.posts set deleted_at = now() where catch_id = new.id and deleted_at is null;
  else
    update public.posts p
       set species_id = new.species_id, weight_g = new.weight_g, length_mm = new.length_mm,
           released = new.released, water_type = new.water_type,
           -- A district the angler chose by hand stays until the catch has one.
           region_id = r.id,
           caught_on = (new.caught_at at time zone coalesce(r.time_zone, 'Asia/Kolkata'))::date
      from public.posts mine
      join public.regions r on r.id = case
        when new.public_locality_id is distinct from old.public_locality_id
        then coalesce(new.public_locality_id, mine.region_id) else mine.region_id end
     where p.id = mine.id and p.catch_id = new.id and p.deleted_at is null;
  end if;

  for v_event in select x.event_id from public.event_entries x where x.catch_id = new.id order by x.event_id loop
    -- Waits for results that are being published right now, then sees them.
    perform 1 from public.events e where e.id = v_event for share;
    if not exists (select 1 from public.events e where e.id = v_event and e.state = 'published') then
      continue;
    end if;
    if v_gone then
      update public.event_entries set review_state = 'withdrawn'
       where event_id = v_event and catch_id = new.id and review_state in ('pending', 'accepted');
    elsif (new.species_id, new.weight_g, new.length_mm, new.caught_at, new.water_type)
          is distinct from (old.species_id, old.weight_g, old.length_mm, old.caught_at, old.water_type) then
      update public.event_entries x
         set species_id = new.species_id, weight_g = new.weight_g, length_mm = new.length_mm,
             caught_at = new.caught_at,
             flag_outside = new.caught_at < e.starts_at or new.caught_at > e.ends_at,
             edited_at = now(),
             review_state = case when x.review_state = 'accepted' then 'pending' else x.review_state end,
             review_reason = case when x.review_state = 'accepted' then null else x.review_reason end,
             reviewed_by = case when x.review_state = 'accepted' then null else x.reviewed_by end,
             reviewed_at = case when x.review_state = 'accepted' then null else x.reviewed_at end
        from public.events e
       where e.id = x.event_id and x.event_id = v_event and x.catch_id = new.id and x.review_state <> 'withdrawn';
    end if;
  end loop;
  return null;
end;
$$;

revoke all on function private.catch_carry() from public, anon, authenticated;

-- Only when something a post or an entry copies has changed.
create trigger catches_z_carry after update on public.catches
  for each row
  when ((old.species_id, old.weight_g, old.length_mm, old.caught_at, old.water_type, old.released,
         old.public_locality_id, old.deleted_at)
        is distinct from
        (new.species_id, new.weight_g, new.length_mm, new.caught_at, new.water_type, new.released,
         new.public_locality_id, new.deleted_at))
  execute function private.catch_carry();

-- The same rules submit_entry applies. An edit can take an entry outside
-- them (no weight left, another species), and it must not be accepted then.
create or replace function private.entry_eligible(p_entry uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (cardinality(e.species_ids) = 0 or coalesce(x.species_id = any (e.species_ids), false))
     and (cardinality(e.water_types) = 0 or coalesce(c.water_type = any (e.water_types), false))
     and (e.scoring <> 'heaviest' or x.weight_g is not null)
     and (e.scoring <> 'longest' or x.length_mm is not null)
    from public.event_entries x
    join public.events e on e.id = x.event_id
    join public.catches c on c.id = x.catch_id
   where x.id = p_entry;
$$;

revoke all on function private.entry_eligible(uuid) from public, anon, authenticated;

-- As before, plus: an entry that was edited out of the rules is not accepted.
create or replace function public.review_entry(p_entry uuid, p_state text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_entry public.event_entries;
  v_event public.events;
  v_uid uuid;
begin
  select * into v_entry from public.event_entries where id = p_entry for update;
  if v_entry.id is null then
    raise exception 'entry not found' using errcode = 'P0002';
  end if;
  select * into v_event from public.events where id = v_entry.event_id;
  v_uid := private.require_club(v_event.club_id, 'organiser');
  if v_entry.user_id = v_uid then
    raise exception 'another organiser must review your entry' using errcode = '42501';
  end if;
  if v_event.state <> 'published' or v_entry.review_state = 'withdrawn' then
    raise exception 'entry cannot be reviewed now' using errcode = '55000';
  end if;
  if p_state not in ('accepted', 'rejected') then
    raise exception 'state must be accepted or rejected' using errcode = '22023';
  end if;
  if p_state = 'rejected' and char_length(btrim(coalesce(p_reason, ''))) < 5 then
    raise exception 'give a reason' using errcode = '22023';
  end if;
  if p_state = 'accepted' and v_entry.edited_at is not null and not private.entry_eligible(p_entry) then
    raise exception 'the edited catch no longer meets the event rules' using errcode = '23514';
  end if;
  update public.event_entries
     set review_state = p_state, review_reason = nullif(btrim(p_reason), ''), reviewed_by = v_uid, reviewed_at = now()
   where id = p_entry;
end;
$$;

-- As before, plus when the catch was last edited after it was entered. The
-- return type changes, so the function is dropped and granted again.
drop function public.event_review_queue(uuid);
create function public.event_review_queue(p_event uuid)
returns table (id uuid, entrant_name text, is_mine boolean, species_name text, weight_g integer, length_mm integer,
               caught_at timestamptz, submitted_at timestamptz, flag_outside boolean, flag_late_log boolean,
               flag_duplicate boolean, photos integer, review_state text, review_reason text, edited_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_club uuid := (select e.club_id from public.events e where e.id = p_event);
begin
  perform private.require_club(v_club, 'organiser');
  return query
  select x.id, p.display_name, x.user_id = auth.uid(),
         (select en.common_name from public.species_translations en where en.species_id = x.species_id and en.locale = 'en'),
         x.weight_g, x.length_mm, x.caught_at, x.submitted_at, x.flag_outside, x.flag_late_log, x.flag_duplicate,
         (select count(*)::int from public.catch_media m where m.catch_id = x.catch_id and m.upload_state in ('uploaded', 'processed')),
         x.review_state, x.review_reason, x.edited_at
    from public.event_entries x left join public.profiles p on p.id = x.user_id
   where x.event_id = p_event and x.review_state <> 'withdrawn'
   order by (x.review_state = 'pending') desc, x.submitted_at;
end;
$$;

revoke all on function public.event_review_queue(uuid) from public, anon;
grant execute on function public.event_review_queue(uuid) to authenticated;
