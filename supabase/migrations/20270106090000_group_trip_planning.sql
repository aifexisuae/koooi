-- G4-01 Planning a group trip together (group expenses spec v1.1 FR02, FR03;
-- phone only): who is coming, where to meet, what to bring, and saved ways to
-- share a cost.
-- * The meeting point is text the organiser writes. No position is stored.
-- * Each person answers for themselves; the organiser or an admin answers for
--   friends without an account. An answer changes nothing about expenses.
-- * create_group_trip, update_group_trip and get_fishing_group are recreated
--   with these additions. An older app keeps working: both new values are
--   optional.
-- Tables stay closed. Rollback: switch groups.private off.

alter table public.group_trips
  add column meeting_point text check (char_length(meeting_point) <= 200),
  add column notes text check (char_length(notes) <= 500);

alter table public.group_trip_members
  add column answer text check (answer in ('going', 'maybe', 'declined'));

create table public.group_trip_items (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null,
  trip_id     uuid not null,
  label       text not null check (char_length(btrim(label)) between 1 and 80),
  -- Who brings it.
  member_id   uuid,
  done        boolean not null default false,
  created_at  timestamptz not null default now(),
  foreign key (group_id, trip_id) references public.group_trips (group_id, id) on delete cascade,
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_trip_items_trip on public.group_trip_items (trip_id);

create table public.group_split_presets (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null references public.fishing_groups (id) on delete cascade,
  name        text not null check (char_length(btrim(name)) between 1 and 40),
  method      text not null check (method in ('equal', 'percent', 'shares')),
  splits      jsonb not null,
  created_at  timestamptz not null default now()
);

create unique index group_split_presets_name on public.group_split_presets (group_id, lower(name));

alter table public.group_trip_items enable row level security;
alter table public.group_split_presets enable row level security;

drop function public.create_group_trip(uuid, uuid, text, timestamptz, timestamptz, text, uuid[]);
drop function public.update_group_trip(uuid, integer, text, timestamptz, timestamptz, text, uuid[]);

create or replace function public.create_group_trip(
  p_group uuid, p_client_key uuid, p_name text, p_starts_at timestamptz, p_ends_at timestamptz,
  p_time_zone text, p_members uuid[],
  p_meeting_point text default null, p_notes text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_group(p_group, 'member', true);
  v_id uuid;
begin
  select t.id into v_id from public.group_trips t where t.organiser_id = v_me.id and t.client_key = p_client_key;
  if v_id is not null then
    return v_id;
  end if;
  perform private.require_time_zone(p_time_zone);
  if (select count(*) from public.group_trips t
       where t.group_id = p_group and t.created_at > now() - interval '1 day') >= 30 then
    raise exception 'too many trips today' using errcode = '54000';
  end if;
  insert into public.group_trips (group_id, organiser_id, name, starts_at, ends_at, time_zone, client_key, meeting_point, notes)
  values (p_group, v_me.id, btrim(p_name), p_starts_at, p_ends_at, p_time_zone, p_client_key,
          nullif(btrim(p_meeting_point), ''), nullif(btrim(p_notes), ''))
  returning id into v_id;
  perform private.set_trip_people(p_group, v_id, p_members);
  return v_id;
end;
$$;

create or replace function public.update_group_trip(
  p_trip uuid, p_version integer, p_name text, p_starts_at timestamptz, p_ends_at timestamptz,
  p_time_zone text, p_members uuid[],
  p_meeting_point text default null, p_notes text default null)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_trip public.group_trips := private.require_trip_editor(p_trip, p_version);
begin
  if v_trip.state = 'cancelled' then
    raise exception 'trip is cancelled' using errcode = '55000';
  end if;
  perform private.require_time_zone(p_time_zone);
  perform private.set_trip_people(v_trip.group_id, p_trip, p_members);
  update public.group_trips
     set name = btrim(p_name), starts_at = p_starts_at, ends_at = p_ends_at, time_zone = p_time_zone,
         meeting_point = nullif(btrim(p_meeting_point), ''), notes = nullif(btrim(p_notes), ''),
         version = version + 1, updated_at = now()
   where id = p_trip;
  return v_trip.version + 1;
end;
$$;

create or replace function public.get_fishing_group(p_group uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_group(p_group, 'member', false);
begin
  return (
    select jsonb_build_object(
      'id', g.id, 'name', g.name, 'about', g.about, 'currency', g.currency, 'state', g.state,
      'my_member_id', v_me.id, 'my_role', v_me.role,
      'members', (select jsonb_agg(jsonb_build_object(
                           'id', m.id, 'name', m.name, 'kind', m.kind, 'role', m.role, 'state', m.state)
                           order by (m.state = 'active') desc, (m.role = 'admin') desc, lower(m.name), m.id)
                    from public.fishing_group_members m where m.group_id = g.id),
      'trips', coalesce((select jsonb_agg(jsonb_build_object(
                           'id', t.id, 'name', t.name, 'starts_at', t.starts_at, 'ends_at', t.ends_at,
                           'time_zone', t.time_zone, 'state', t.state, 'version', t.version,
                           'organiser_id', t.organiser_id, 'meeting_point', t.meeting_point, 'notes', t.notes,
                           'answers', (select coalesce(jsonb_object_agg(x.member_id, x.answer), '{}'::jsonb)
                                         from public.group_trip_members x where x.trip_id = t.id and x.answer is not null),
                           'member_ids', (select coalesce(jsonb_agg(x.member_id order by x.added_at, x.member_id), '[]'::jsonb)
                                            from public.group_trip_members x where x.trip_id = t.id))
                           order by t.starts_at desc, t.id)
                    from (select * from public.group_trips gt where gt.group_id = g.id
                           order by gt.starts_at desc limit 200) t), '[]'::jsonb),
      'splits', coalesce((select jsonb_agg(jsonb_build_object(
                            'id', s.id, 'name', s.name, 'method', s.method, 'splits', s.splits) order by lower(s.name))
                            from public.group_split_presets s where s.group_id = g.id), '[]'::jsonb))
      from public.fishing_groups g where g.id = p_group);
end;
$$;

-- A trip that somebody on it, its organiser or an admin wants to change
-- something about. Returns the caller.
create or replace function private.require_on_trip(p_trip uuid)
returns public.fishing_group_members
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_trip public.group_trips;
  v_me public.fishing_group_members;
begin
  select * into v_trip from public.group_trips where id = p_trip;
  if v_trip.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  v_me := private.require_group(v_trip.group_id, 'member', true);
  select * into v_trip from public.group_trips where id = p_trip;
  if v_me.role <> 'admin' and v_trip.organiser_id <> v_me.id
     and not exists (select 1 from public.group_trip_members t where t.trip_id = p_trip and t.member_id = v_me.id) then
    raise exception 'not on this trip' using errcode = '42501';
  end if;
  if v_trip.state = 'cancelled' then
    raise exception 'trip is cancelled' using errcode = '55000';
  end if;
  return v_me;
end;
$$;

revoke all on function private.require_on_trip(uuid) from public, anon, authenticated;

create or replace function public.answer_group_trip(p_trip uuid, p_answer text, p_member uuid default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_on_trip(p_trip);
  v_who uuid := coalesce(p_member, v_me.id);
begin
  if p_answer is null or p_answer not in ('going', 'maybe', 'declined') then
    raise exception 'unknown answer' using errcode = '22023';
  end if;
  if v_who <> v_me.id and not (
       (v_me.role = 'admin' or exists (select 1 from public.group_trips t where t.id = p_trip and t.organiser_id = v_me.id))
       and exists (select 1 from public.fishing_group_members m
                    where m.id = v_who and m.group_id = v_me.group_id and m.user_id is null)) then
    raise exception 'everyone answers for themselves' using errcode = '42501';
  end if;
  update public.group_trip_members set answer = p_answer where trip_id = p_trip and member_id = v_who;
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
end;
$$;

-- What to bring. Anyone on the trip adds, ticks and removes.
create or replace function public.get_group_trip_items(p_trip uuid)
returns table (id uuid, label text, member_id uuid, done boolean)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_group((select t.group_id from public.group_trips t where t.id = p_trip), 'member', false);
  return query select i.id, i.label, i.member_id, i.done
    from public.group_trip_items i where i.trip_id = p_trip order by i.done, i.created_at, i.id;
end;
$$;

-- Adds an item, or changes p_item when given.
create or replace function public.save_group_trip_item(
  p_trip uuid, p_item uuid, p_label text, p_member uuid, p_done boolean)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_on_trip(p_trip);
  v_id uuid;
begin
  if p_member is not null and not exists (
       select 1 from public.group_trip_members t where t.trip_id = p_trip and t.member_id = p_member) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  if p_item is null then
    if (select count(*) from public.group_trip_items i where i.trip_id = p_trip) >= 60 then
      raise exception 'too many items' using errcode = '54000';
    end if;
    insert into public.group_trip_items (group_id, trip_id, label, member_id, done)
    values (v_me.group_id, p_trip, btrim(p_label), p_member, coalesce(p_done, false)) returning id into v_id;
  else
    update public.group_trip_items i set label = btrim(p_label), member_id = p_member, done = coalesce(p_done, false)
     where i.id = p_item and i.trip_id = p_trip returning i.id into v_id;
    if v_id is null then
      raise exception 'item not found' using errcode = 'P0002';
    end if;
  end if;
  return v_id;
end;
$$;

create or replace function public.delete_group_trip_item(p_trip uuid, p_item uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_on_trip(p_trip);
  delete from public.group_trip_items where id = p_item and trip_id = p_trip;
end;
$$;

-- A way to share a cost that the group uses often. The same name replaces it.
create or replace function public.save_group_split(p_group uuid, p_name text, p_method text, p_splits jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_name text := btrim(p_name);
begin
  perform private.require_group(p_group, 'member', true);
  if p_method is null or p_method not in ('equal', 'percent', 'shares') then
    raise exception 'unknown split' using errcode = '22023';
  end if;
  -- Checks people and values the way an expense does.
  perform private.split_amounts(10000, p_method, p_splits);
  if exists (select 1 from jsonb_to_recordset(p_splits) as x(member uuid)
              where not exists (select 1 from public.fishing_group_members m
                                 where m.id = x.member and m.group_id = p_group and m.state = 'active')) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  select s.id into v_id from public.group_split_presets s where s.group_id = p_group and lower(s.name) = lower(v_name);
  if v_id is null and (select count(*) from public.group_split_presets s where s.group_id = p_group) >= 20 then
    raise exception 'too many saved splits' using errcode = '54000';
  end if;
  insert into public.group_split_presets (id, group_id, name, method, splits)
  values (coalesce(v_id, gen_random_uuid()), p_group, v_name, p_method,
          (select jsonb_agg(jsonb_build_object('member', x.member, 'value', coalesce(x.value, 1)))
             from jsonb_to_recordset(p_splits) as x(member uuid, value bigint)))
  on conflict (id) do update set name = excluded.name, method = excluded.method, splits = excluded.splits
  returning id into v_id;
  return v_id;
end;
$$;

create or replace function public.delete_group_split(p_group uuid, p_split uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_group(p_group, 'member', true);
  delete from public.group_split_presets where id = p_split and group_id = p_group;
end;
$$;

revoke all on function public.create_group_trip(uuid, uuid, text, timestamptz, timestamptz, text, uuid[], text, text) from public, anon;
revoke all on function public.update_group_trip(uuid, integer, text, timestamptz, timestamptz, text, uuid[], text, text) from public, anon;
revoke all on function public.answer_group_trip(uuid, text, uuid) from public, anon;
revoke all on function public.get_group_trip_items(uuid) from public, anon;
revoke all on function public.save_group_trip_item(uuid, uuid, text, uuid, boolean) from public, anon;
revoke all on function public.delete_group_trip_item(uuid, uuid) from public, anon;
revoke all on function public.save_group_split(uuid, text, text, jsonb) from public, anon;
revoke all on function public.delete_group_split(uuid, uuid) from public, anon;
grant execute on function public.create_group_trip(uuid, uuid, text, timestamptz, timestamptz, text, uuid[], text, text) to authenticated;
grant execute on function public.update_group_trip(uuid, integer, text, timestamptz, timestamptz, text, uuid[], text, text) to authenticated;
grant execute on function public.answer_group_trip(uuid, text, uuid) to authenticated;
grant execute on function public.get_group_trip_items(uuid) to authenticated;
grant execute on function public.save_group_trip_item(uuid, uuid, text, uuid, boolean) to authenticated;
grant execute on function public.delete_group_trip_item(uuid, uuid) to authenticated;
grant execute on function public.save_group_split(uuid, text, text, jsonb) to authenticated;
grant execute on function public.delete_group_split(uuid, uuid) to authenticated;
