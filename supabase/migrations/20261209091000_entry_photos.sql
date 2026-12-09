-- S9-07 (FR-09): club organisers can look at the photos of entries they
-- review. Originals keep their EXIF (often GPS), so organisers never get
-- them: the entry-photo Edge Function asks this function which originals it
-- may use, re-encodes one without metadata and returns the bytes. Nothing
-- new is stored. Organisers of the event's club only; withdrawn entries and
-- photos that were never uploaded are left out.
-- Rollback: drop function public.entry_photo_sources(uuid).

create or replace function public.entry_photo_sources(p_entry uuid)
returns table (media_id uuid, object_path text, mime_type text)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_entry public.event_entries;
  v_club uuid;
begin
  select * into v_entry from public.event_entries where id = p_entry;
  if v_entry.id is null then
    raise exception 'entry not found' using errcode = 'P0002';
  end if;
  select e.club_id into v_club from public.events e where e.id = v_entry.event_id;
  perform private.require_club(v_club, 'organiser');
  if v_entry.review_state = 'withdrawn' then
    return;
  end if;
  return query
  select m.id, m.object_path, m.mime_type
    from public.catch_media m
   where m.catch_id = v_entry.catch_id and m.owner_id = v_entry.user_id
     and m.upload_state in ('uploaded', 'processed')
   order by m.created_at
   limit 6;
end;
$$;

revoke all on function public.entry_photo_sources(uuid) from public, anon;
grant execute on function public.entry_photo_sources(uuid) to authenticated;
