-- S4-03 Catch diary: trips, catches and catch photos (FR-06, FR-07, FR-17, SEC).
-- Everything here is private to its owner. Rows sync from devices through
-- idempotent save functions (client_uuid per owner) with version checks and
-- soft deletes. Catch coordinates stay private; only a server-derived
-- district is kept for later publication. Photos go to a private storage
-- bucket under the owner's folder; publication (Phase 4A) makes re-encoded
-- public variants, never the original.

create table public.trips (
  id            uuid primary key default gen_random_uuid(),
  owner_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  client_uuid   uuid not null,
  spot_id       uuid references public.private_spots (id) on delete set null,
  started_at    timestamptz not null,
  ended_at      timestamptz,
  zero_catch    boolean not null default false,
  notes         text check (notes is null or char_length(notes) <= 2000),
  version       integer not null default 1,
  deleted_at    timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (owner_id, client_uuid),
  check (ended_at is null or ended_at >= started_at)
);

create index trips_owner on public.trips (owner_id, updated_at);

create table public.catches (
  id                  uuid primary key default gen_random_uuid(),
  owner_id            uuid not null default auth.uid() references auth.users (id) on delete cascade,
  client_uuid         uuid not null,
  trip_id             uuid references public.trips (id) on delete set null,
  spot_id             uuid references public.private_spots (id) on delete set null,
  caught_at           timestamptz not null,
  species_id          uuid references public.species (id) on delete set null,
  species_note        text check (species_note is null or char_length(species_note) <= 80),
  weight_g            integer check (weight_g is null or weight_g between 1 and 500000),
  length_mm           integer check (length_mm is null or length_mm between 1 and 5000),
  water_type          text check (water_type is null or water_type in ('backwater', 'river', 'sea', 'reservoir', 'pond', 'lake', 'canal')),
  bait                text check (bait is null or char_length(bait) <= 80),
  story               text check (story is null or char_length(story) <= 2000),
  released            boolean not null default false,
  private_point       extensions.geography(Point, 4326),
  public_locality_id  uuid references public.regions (id) on delete set null,
  version             integer not null default 1,
  deleted_at          timestamptz,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (owner_id, client_uuid),
  check (caught_at <= created_at + interval '1 day')
);

create index catches_owner on public.catches (owner_id, updated_at);
create index catches_owner_caught on public.catches (owner_id, caught_at desc);
create index catches_species on public.catches (species_id);

create table public.catch_media (
  id            uuid primary key default gen_random_uuid(),
  owner_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  catch_id      uuid not null references public.catches (id) on delete cascade,
  client_uuid   uuid not null,
  object_path   text not null unique,
  mime_type     text not null check (mime_type in ('image/jpeg', 'image/png', 'image/webp', 'image/heic')),
  byte_size     integer check (byte_size is null or byte_size between 1 and 15728640),
  checksum      text check (checksum is null or checksum ~ '^[0-9a-f]{64}$'),
  upload_state  text not null default 'pending' check (upload_state in ('pending', 'uploaded', 'processed', 'failed')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (owner_id, client_uuid)
);

create index catch_media_catch on public.catch_media (catch_id);

-- Server-owned fields: owner (always the caller) and catch locality.
create or replace function private.diary_owner_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.owner_id := auth.uid();
  else
    new.owner_id := old.owner_id;
  end if;
  return new;
end;
$$;

create or replace function private.catch_derive()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_point extensions.geography := new.private_point;
begin
  if v_point is null and new.spot_id is not null then
    select s.point into v_point from public.private_spots s
     where s.id = new.spot_id and s.owner_id = new.owner_id;
  end if;
  new.public_locality_id := case when v_point is null then null else private.locality_for(v_point) end;
  return new;
end;
$$;

-- A trip, spot or catch referenced by a row must belong to the same owner.
create or replace function private.diary_refs_owned()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_table_name in ('trips', 'catches') and new.spot_id is not null
     and not exists (select 1 from public.private_spots s where s.id = new.spot_id and s.owner_id = new.owner_id) then
    raise exception 'spot not found' using errcode = '23503';
  end if;
  if tg_table_name = 'catches' then
    if new.trip_id is not null
       and not exists (select 1 from public.trips t where t.id = new.trip_id and t.owner_id = new.owner_id) then
      raise exception 'trip not found' using errcode = '23503';
    end if;
  end if;
  return new;
end;
$$;

revoke all on function private.diary_owner_guard() from public, anon, authenticated;
revoke all on function private.catch_derive() from public, anon, authenticated;
revoke all on function private.diary_refs_owned() from public, anon, authenticated;

create trigger trips_a_owner before insert or update on public.trips
  for each row execute function private.diary_owner_guard();
create trigger trips_b_refs before insert or update on public.trips
  for each row execute function private.diary_refs_owned();
create trigger trips_set_updated_at before update on public.trips
  for each row execute function private.set_updated_at();
create trigger trips_bump_version before update on public.trips
  for each row execute function private.bump_version();

create trigger catches_a_owner before insert or update on public.catches
  for each row execute function private.diary_owner_guard();
create trigger catches_b_refs before insert or update on public.catches
  for each row execute function private.diary_refs_owned();
create trigger catches_c_derive before insert or update on public.catches
  for each row execute function private.catch_derive();
create trigger catches_set_updated_at before update on public.catches
  for each row execute function private.set_updated_at();
create trigger catches_bump_version before update on public.catches
  for each row execute function private.bump_version();

create trigger catch_media_a_owner before insert or update on public.catch_media
  for each row execute function private.diary_owner_guard();
create trigger catch_media_set_updated_at before update on public.catch_media
  for each row execute function private.set_updated_at();

alter table public.trips enable row level security;
alter table public.catches enable row level security;
alter table public.catch_media enable row level security;

grant select, insert, update on public.trips, public.catches to authenticated;
grant select on public.catch_media to authenticated;

create policy trips_owner_select on public.trips for select to authenticated
  using (owner_id = (select auth.uid()));
create policy trips_owner_insert on public.trips for insert to authenticated
  with check (owner_id = (select auth.uid()));
create policy trips_owner_update on public.trips for update to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create policy catches_owner_select on public.catches for select to authenticated
  using (owner_id = (select auth.uid()));
create policy catches_owner_insert on public.catches for insert to authenticated
  with check (owner_id = (select auth.uid()));
create policy catches_owner_update on public.catches for update to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create policy catch_media_owner_select on public.catch_media for select to authenticated
  using (owner_id = (select auth.uid()));
-- Media rows are written by register/confirm functions only.

-- Save functions (offline sync) ----------------------------------------------------------
create or replace function public.save_trip(
  p_client_uuid uuid, p_started_at timestamptz, p_ended_at timestamptz default null,
  p_spot_id uuid default null, p_zero_catch boolean default false, p_notes text default null,
  p_base_version integer default null)
returns table (id uuid, version integer)
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.trips;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  select * into v_row from public.trips t where t.owner_id = v_uid and t.client_uuid = p_client_uuid for update;
  if not found then
    insert into public.trips (client_uuid, started_at, ended_at, spot_id, zero_catch, notes)
    values (p_client_uuid, p_started_at, p_ended_at, p_spot_id, coalesce(p_zero_catch, false), p_notes)
    returning * into v_row;
  else
    if p_base_version is not null and p_base_version <> v_row.version then
      raise exception 'version conflict' using errcode = '40001', detail = format('server version %s', v_row.version);
    end if;
    update public.trips t
       set started_at = p_started_at, ended_at = p_ended_at, spot_id = p_spot_id,
           zero_catch = coalesce(p_zero_catch, false), notes = p_notes, deleted_at = null
     where t.id = v_row.id
    returning * into v_row;
  end if;
  return query select v_row.id, v_row.version;
end;
$$;

create or replace function public.save_catch(
  p_client_uuid uuid, p_caught_at timestamptz,
  p_species_slug text default null, p_species_note text default null,
  p_weight_g integer default null, p_length_mm integer default null,
  p_water_type text default null, p_bait text default null, p_story text default null,
  p_released boolean default false, p_lat double precision default null, p_lng double precision default null,
  p_spot_id uuid default null, p_trip_id uuid default null, p_base_version integer default null)
returns table (id uuid, version integer, public_locality_id uuid)
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.catches;
  v_species uuid;
  v_point extensions.geography;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if (p_lat is null) <> (p_lng is null)
     or (p_lat is not null and (p_lat not between -90 and 90 or p_lng not between -180 and 180)) then
    raise exception 'invalid coordinates' using errcode = '22023';
  end if;
  if p_species_slug is not null then
    select s.id into v_species from public.species s where s.slug = p_species_slug and s.review_state = 'approved';
    if v_species is null then
      raise exception 'unknown species' using errcode = '22023';
    end if;
  end if;
  if p_lat is not null then
    v_point := extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography;
  end if;
  select * into v_row from public.catches c where c.owner_id = v_uid and c.client_uuid = p_client_uuid for update;
  if not found then
    insert into public.catches (client_uuid, caught_at, species_id, species_note, weight_g, length_mm, water_type,
                                bait, story, released, private_point, spot_id, trip_id)
    values (p_client_uuid, p_caught_at, v_species, p_species_note, p_weight_g, p_length_mm, p_water_type,
            p_bait, p_story, coalesce(p_released, false), v_point, p_spot_id, p_trip_id)
    returning * into v_row;
  else
    if p_base_version is not null and p_base_version <> v_row.version then
      raise exception 'version conflict' using errcode = '40001', detail = format('server version %s', v_row.version);
    end if;
    update public.catches c
       set caught_at = p_caught_at, species_id = v_species, species_note = p_species_note,
           weight_g = p_weight_g, length_mm = p_length_mm, water_type = p_water_type, bait = p_bait,
           story = p_story, released = coalesce(p_released, false), private_point = v_point,
           spot_id = p_spot_id, trip_id = p_trip_id, deleted_at = null
     where c.id = v_row.id
    returning * into v_row;
  end if;
  return query select v_row.id, v_row.version, v_row.public_locality_id;
end;
$$;

create or replace function public.delete_catch(p_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  update public.catches set deleted_at = now() where id = p_id and deleted_at is null;
$$;

create or replace function public.delete_trip(p_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  update public.trips set deleted_at = now() where id = p_id and deleted_at is null;
$$;

-- Owner's catches for the diary and for sync (since = changes after a time).
create or replace function public.list_my_catches(p_locale text default 'ml', p_since timestamptz default null)
returns table (
  id uuid, client_uuid uuid, caught_at timestamptz, species_slug text, species_name text,
  species_note text, weight_g integer, length_mm integer, water_type text, bait text, story text,
  released boolean, lat double precision, lng double precision, spot_id uuid, trip_id uuid,
  locality_code text, photo_count integer, version integer, deleted boolean, updated_at timestamptz)
language sql
stable
security invoker
set search_path = ''
as $$
  select c.id, c.client_uuid, c.caught_at, s.slug,
         coalesce(t.common_name, en.common_name), c.species_note, c.weight_g, c.length_mm,
         c.water_type, c.bait, c.story, c.released,
         extensions.st_y(c.private_point::extensions.geometry), extensions.st_x(c.private_point::extensions.geometry),
         c.spot_id, c.trip_id, r.code,
         (select count(*)::int from public.catch_media m where m.catch_id = c.id and m.upload_state <> 'failed'),
         c.version, c.deleted_at is not null, c.updated_at
    from public.catches c
    left join public.species s on s.id = c.species_id
    left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
    left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
    left join public.regions r on r.id = c.public_locality_id
   where c.owner_id = (select auth.uid())
     and (p_since is null or c.updated_at > p_since)
     and (p_since is not null or c.deleted_at is null)
   order by case when p_since is null then c.caught_at end desc, c.updated_at;
$$;

create or replace function public.list_my_trips(p_since timestamptz default null)
returns table (
  id uuid, client_uuid uuid, spot_id uuid, started_at timestamptz, ended_at timestamptz,
  zero_catch boolean, notes text, catch_count integer, version integer, deleted boolean, updated_at timestamptz)
language sql
stable
security invoker
set search_path = ''
as $$
  select t.id, t.client_uuid, t.spot_id, t.started_at, t.ended_at, t.zero_catch, t.notes,
         (select count(*)::int from public.catches c where c.trip_id = t.id and c.deleted_at is null),
         t.version, t.deleted_at is not null, t.updated_at
    from public.trips t
   where t.owner_id = (select auth.uid())
     and (p_since is null or t.updated_at > p_since)
     and (p_since is not null or t.deleted_at is null)
   order by t.started_at desc;
$$;

-- Diary analytics (FR-17): totals, by species and by month, for the owner.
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
  )
  select jsonb_build_object(
    'catches', (select count(*) from mine),
    'released', (select count(*) from mine where released),
    'heaviest_g', (select max(weight_g) from mine),
    'by_species', coalesce((
      select jsonb_agg(jsonb_build_object('slug', x.slug, 'name', x.name, 'count', x.n) order by x.n desc, x.slug)
        from (select s.slug, coalesce(t.common_name, en.common_name) as name, count(*) as n
                from mine m
                join public.species s on s.id = m.species_id
                left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
                left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
               group by s.slug, t.common_name, en.common_name) x), '[]'::jsonb),
    'by_month', coalesce((
      select jsonb_agg(jsonb_build_object('month', x.m, 'count', x.n) order by x.m)
        from (select to_char(caught_at at time zone 'Asia/Kolkata', 'YYYY-MM') as m, count(*) as n
                from mine group by 1) x), '[]'::jsonb)
  );
$$;

-- Photos --------------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('catch-originals', 'catch-originals', false, 15728640,
        array['image/jpeg', 'image/png', 'image/webp', 'image/heic'])
on conflict (id) do nothing;

-- Owners read and upload only inside their own folder; no updates; deletes
-- go through delete_catch (cleanup job later).
create policy catch_originals_owner_read on storage.objects for select to authenticated
  using (bucket_id = 'catch-originals' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy catch_originals_owner_upload on storage.objects for insert to authenticated
  with check (
    bucket_id = 'catch-originals'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (select 1 from public.catch_media m
                 where m.object_path = name and m.owner_id = (select auth.uid()) and m.upload_state = 'pending'));

-- Reserves a random object path for a catch photo (idempotent per client id).
create or replace function public.register_catch_photo(
  p_catch_id uuid, p_client_uuid uuid, p_mime_type text, p_byte_size integer default null, p_checksum text default null)
returns table (id uuid, object_path text, upload_state text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.catch_media;
  v_ext text;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.catches c where c.id = p_catch_id and c.owner_id = v_uid and c.deleted_at is null) then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;
  select * into v_row from public.catch_media m where m.owner_id = v_uid and m.client_uuid = p_client_uuid;
  if not found then
    if (select count(*) from public.catch_media m where m.catch_id = p_catch_id) >= 6 then
      raise exception 'at most 6 photos per catch' using errcode = '54000';
    end if;
    v_ext := case p_mime_type when 'image/png' then 'png' when 'image/webp' then 'webp' when 'image/heic' then 'heic' else 'jpg' end;
    insert into public.catch_media (owner_id, catch_id, client_uuid, object_path, mime_type, byte_size, checksum)
    values (v_uid, p_catch_id, p_client_uuid,
            v_uid::text || '/' || gen_random_uuid()::text || '.' || v_ext, p_mime_type, p_byte_size, p_checksum)
    returning * into v_row;
  end if;
  return query select v_row.id, v_row.object_path, v_row.upload_state;
end;
$$;

-- Marks a photo uploaded once the object exists in storage.
create or replace function public.confirm_catch_photo(p_media_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.catch_media;
begin
  select * into v_row from public.catch_media m where m.id = p_media_id and m.owner_id = auth.uid() for update;
  if not found then
    raise exception 'photo not found' using errcode = 'P0002';
  end if;
  if v_row.upload_state = 'pending'
     and exists (select 1 from storage.objects o where o.bucket_id = 'catch-originals' and o.name = v_row.object_path) then
    update public.catch_media set upload_state = 'uploaded' where id = v_row.id;
    return 'uploaded';
  end if;
  return v_row.upload_state;
end;
$$;

revoke all on function public.save_trip(uuid, timestamptz, timestamptz, uuid, boolean, text, integer) from public, anon;
revoke all on function public.save_catch(uuid, timestamptz, text, text, integer, integer, text, text, text, boolean, double precision, double precision, uuid, uuid, integer) from public, anon;
revoke all on function public.delete_catch(uuid) from public, anon;
revoke all on function public.delete_trip(uuid) from public, anon;
revoke all on function public.list_my_catches(text, timestamptz) from public, anon;
revoke all on function public.list_my_trips(timestamptz) from public, anon;
revoke all on function public.my_diary_stats(text, timestamptz) from public, anon;
revoke all on function public.register_catch_photo(uuid, uuid, text, integer, text) from public, anon;
revoke all on function public.confirm_catch_photo(uuid) from public, anon;
grant execute on function public.save_trip(uuid, timestamptz, timestamptz, uuid, boolean, text, integer) to authenticated;
grant execute on function public.save_catch(uuid, timestamptz, text, text, integer, integer, text, text, text, boolean, double precision, double precision, uuid, uuid, integer) to authenticated;
grant execute on function public.delete_catch(uuid) to authenticated;
grant execute on function public.delete_trip(uuid) to authenticated;
grant execute on function public.list_my_catches(text, timestamptz) to authenticated;
grant execute on function public.list_my_trips(timestamptz) to authenticated;
grant execute on function public.my_diary_stats(text, timestamptz) to authenticated;
grant execute on function public.register_catch_photo(uuid, uuid, text, integer, text) to authenticated;
grant execute on function public.confirm_catch_photo(uuid) to authenticated;
