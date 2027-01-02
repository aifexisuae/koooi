-- G1-02 Basic group trips (group expenses spec v1.1 FR02; phone only).
-- A trip a group plans together: name, dates, time zone and who is coming.
-- Being in the group does not put anyone on a trip. This is separate from
-- public.trips, which stays each angler's private diary record. Composite
-- foreign keys make sure a trip's people belong to the same group.
-- No place is stored: meeting points come in a later stage.
-- Rollback: switch groups.private off.

create table public.group_trips (
  id            uuid primary key default gen_random_uuid(),
  group_id      uuid not null references public.fishing_groups (id) on delete cascade,
  organiser_id  uuid not null,
  name          text not null check (char_length(btrim(name)) between 2 and 80),
  starts_at     timestamptz not null,
  ends_at       timestamptz,
  time_zone     text not null,
  state         text not null default 'planned' check (state in ('planned', 'cancelled')),
  client_key    uuid not null,
  version       integer not null default 1,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (group_id, id),
  unique (organiser_id, client_key),
  foreign key (group_id, organiser_id) references public.fishing_group_members (group_id, id),
  check (ends_at is null or ends_at >= starts_at),
  check (ends_at is null or ends_at <= starts_at + interval '31 days')
);

create table public.group_trip_members (
  group_id   uuid not null,
  trip_id    uuid not null,
  member_id  uuid not null,
  added_at   timestamptz not null default now(),
  primary key (trip_id, member_id),
  foreign key (group_id, trip_id) references public.group_trips (group_id, id) on delete cascade,
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) on delete cascade
);

create index group_trip_members_member on public.group_trip_members (group_id, member_id);

alter table public.group_trips enable row level security;
alter table public.group_trip_members enable row level security;

-- Replaces a trip's people. Newly added people must be active; people already
-- on the trip may stay after leaving the group.
create or replace function private.set_trip_people(p_group uuid, p_trip uuid, p_members uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(cardinality(p_members), 0) = 0 then
    raise exception 'choose who is coming' using errcode = '22023';
  end if;
  if exists (
    select 1 from unnest(p_members) as x(id)
     where not exists (select 1 from public.fishing_group_members m
                        where m.id = x.id and m.group_id = p_group and m.state = 'active')
       and not exists (select 1 from public.group_trip_members t where t.trip_id = p_trip and t.member_id = x.id)) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  delete from public.group_trip_members t where t.trip_id = p_trip and t.member_id <> all (p_members);
  insert into public.group_trip_members (group_id, trip_id, member_id)
  select distinct p_group, p_trip, x.id from unnest(p_members) as x(id)
  on conflict (trip_id, member_id) do nothing;
end;
$$;

create or replace function private.require_time_zone(p_time_zone text)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_time_zone is null or not exists (select 1 from pg_catalog.pg_timezone_names z where z.name = p_time_zone) then
    raise exception 'unknown time zone' using errcode = '22023';
  end if;
end;
$$;

revoke all on function private.set_trip_people(uuid, uuid, uuid[]) from public, anon, authenticated;
revoke all on function private.require_time_zone(text) from public, anon, authenticated;

-- Any member plans a trip and becomes its organiser. A retry with the same
-- key returns the same trip.
create or replace function public.create_group_trip(
  p_group uuid, p_client_key uuid, p_name text, p_starts_at timestamptz, p_ends_at timestamptz,
  p_time_zone text, p_members uuid[])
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
  insert into public.group_trips (group_id, organiser_id, name, starts_at, ends_at, time_zone, client_key)
  values (p_group, v_me.id, btrim(p_name), p_starts_at, p_ends_at, p_time_zone, p_client_key)
  returning id into v_id;
  perform private.set_trip_people(p_group, v_id, p_members);
  return v_id;
end;
$$;

-- The organiser or a group admin changes a trip. p_version must be the
-- version they were looking at, so nobody overwrites a newer change.
create or replace function private.require_trip_editor(p_trip uuid, p_version integer)
returns public.group_trips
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
  -- Read again under the group lock taken by require_group.
  select * into v_trip from public.group_trips where id = p_trip;
  if v_me.role <> 'admin' and v_trip.organiser_id <> v_me.id then
    raise exception 'trip organiser required' using errcode = '42501';
  end if;
  if v_trip.version is distinct from p_version then
    raise exception 'trip was changed by someone else' using errcode = '40001';
  end if;
  return v_trip;
end;
$$;

revoke all on function private.require_trip_editor(uuid, integer) from public, anon, authenticated;

create or replace function public.update_group_trip(
  p_trip uuid, p_version integer, p_name text, p_starts_at timestamptz, p_ends_at timestamptz,
  p_time_zone text, p_members uuid[])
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
         version = version + 1, updated_at = now()
   where id = p_trip;
  return v_trip.version + 1;
end;
$$;

create or replace function public.cancel_group_trip(p_trip uuid, p_version integer)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_trip_editor(p_trip, p_version);
  update public.group_trips set state = 'cancelled', version = version + 1, updated_at = now() where id = p_trip;
end;
$$;

-- Everything the group screen shows, in one call. Account ids are never
-- returned: people are known by their member id inside this group.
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
                           'organiser_id', t.organiser_id,
                           'member_ids', (select coalesce(jsonb_agg(x.member_id order by x.added_at, x.member_id), '[]'::jsonb)
                                            from public.group_trip_members x where x.trip_id = t.id))
                           order by t.starts_at desc, t.id)
                    from (select * from public.group_trips gt where gt.group_id = g.id
                           order by gt.starts_at desc limit 200) t), '[]'::jsonb))
      from public.fishing_groups g where g.id = p_group);
end;
$$;

revoke all on function public.create_group_trip(uuid, uuid, text, timestamptz, timestamptz, text, uuid[]) from public, anon;
revoke all on function public.update_group_trip(uuid, integer, text, timestamptz, timestamptz, text, uuid[]) from public, anon;
revoke all on function public.cancel_group_trip(uuid, integer) from public, anon;
revoke all on function public.get_fishing_group(uuid) from public, anon;
grant execute on function public.create_group_trip(uuid, uuid, text, timestamptz, timestamptz, text, uuid[]) to authenticated;
grant execute on function public.update_group_trip(uuid, integer, text, timestamptz, timestamptz, text, uuid[]) to authenticated;
grant execute on function public.cancel_group_trip(uuid, integer) to authenticated;
grant execute on function public.get_fishing_group(uuid) to authenticated;
