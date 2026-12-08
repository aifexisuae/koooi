-- S6-01 Community posts (FR-08, FR-07). An angler explicitly publishes a
-- catch or a story to the community feeds (district, water type, species).
-- A post carries a snapshot of public fields only: species, date, size,
-- released, district and water type. Never coordinates, spot, bait, trip,
-- time of day or notes. Authors show by display name only when their
-- profile is public. Photos are re-encoded copies (publish-post-photo Edge
-- Function) in a private bucket readable only while the post is visible,
-- so unpublishing revokes access. Everything is off until the
-- community.posts flag is switched on.

insert into public.feature_flags (key, enabled, description) values
  ('community.posts', false, 'Community feeds: publish catches and stories, read district/water/species feeds')
on conflict (key) do nothing;

create or replace function private.community_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'community.posts'), false);
$$;

revoke all on function private.community_on() from public, anon, authenticated;

create table public.posts (
  id                uuid primary key default gen_random_uuid(),
  author_id         uuid not null references auth.users (id) on delete cascade,
  kind              text not null check (kind in ('catch', 'story')),
  catch_id          uuid references public.catches (id) on delete set null,
  region_id         uuid not null references public.regions (id) on delete restrict,
  water_type        text check (water_type is null or water_type in ('backwater', 'river', 'sea', 'reservoir', 'pond', 'lake', 'canal')),
  species_id        uuid references public.species (id) on delete set null,
  body              text check (body is null or char_length(body) <= 2000),
  locale            text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  caught_on         date,
  weight_g          integer check (weight_g is null or weight_g between 1 and 500000),
  length_mm         integer check (length_mm is null or length_mm between 1 and 5000),
  released          boolean,
  moderation_state  text not null default 'visible' check (moderation_state in ('visible', 'hidden', 'removed')),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  deleted_at        timestamptz,
  check (kind = 'catch' or catch_id is null),
  check (kind = 'catch' or (body is not null and char_length(btrim(body)) >= 3))
);

-- One live post per catch.
create unique index posts_one_per_catch on public.posts (catch_id) where deleted_at is null and catch_id is not null;
create index posts_feed on public.posts (created_at desc) where deleted_at is null and moderation_state = 'visible';
create index posts_region on public.posts (region_id, created_at desc);
create index posts_species on public.posts (species_id, created_at desc);
create index posts_author on public.posts (author_id, created_at desc);

create trigger posts_set_updated_at before update on public.posts
  for each row execute function private.set_updated_at();

create table public.post_photos (
  id           uuid primary key default gen_random_uuid(),
  post_id      uuid not null references public.posts (id) on delete cascade,
  object_path  text not null unique,
  width        integer check (width between 1 and 4096),
  height       integer check (height between 1 and 4096),
  sort_order   integer not null default 0,
  created_at   timestamptz not null default now()
);

create index post_photos_post on public.post_photos (post_id, sort_order);

alter table public.posts enable row level security;
alter table public.post_photos enable row level security;
-- No client grants: read through get_feed/get_post, written by RPCs below.

-- True when the post is readable by anyone: flag on, not deleted, visible.
create or replace function private.post_is_public(p_post uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.community_on() and exists (
    select 1 from public.posts p
     where p.id = p_post and p.deleted_at is null and p.moderation_state = 'visible');
$$;

revoke all on function private.post_is_public(uuid) from public, anon, authenticated;

-- Publish one of my catches. Public fields are copied from the catch at
-- publish time; the district comes from the server-derived locality, or
-- the caller's choice of district when the catch has none.
create or replace function public.publish_catch(
  p_catch_id uuid, p_body text default null, p_locale text default 'ml', p_region_code text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_catch public.catches;
  v_region uuid;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.community_on() then
    raise exception 'community posts are switched off' using errcode = '55000', hint = 'community_off';
  end if;
  select * into v_catch from public.catches c where c.id = p_catch_id and c.owner_id = v_uid and c.deleted_at is null;
  if not found then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;
  select p.id into v_id from public.posts p where p.catch_id = p_catch_id and p.deleted_at is null;
  if v_id is not null then
    return v_id;
  end if;
  if (select count(*) from public.posts p where p.author_id = v_uid and p.created_at > now() - interval '1 day') >= 10 then
    raise exception 'too many posts today' using errcode = '54000';
  end if;
  v_region := coalesce(v_catch.public_locality_id,
    (select r.id from public.regions r where r.code = p_region_code and r.level = 'district' and r.enabled));
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023', hint = 'district_required';
  end if;
  insert into public.posts (author_id, kind, catch_id, region_id, water_type, species_id, body, locale,
                            caught_on, weight_g, length_mm, released)
  values (v_uid, 'catch', v_catch.id, v_region, v_catch.water_type, v_catch.species_id,
          nullif(btrim(p_body), ''), p_locale,
          (v_catch.caught_at at time zone coalesce((select r.time_zone from public.regions r where r.id = v_region), 'Asia/Kolkata'))::date,
          v_catch.weight_g, v_catch.length_mm, v_catch.released)
  returning id into v_id;
  return v_id;
end;
$$;

-- Publish a story (text only) to a district feed.
create or replace function public.publish_story(
  p_body text, p_region_code text, p_locale text default 'ml',
  p_water_type text default null, p_species_slug text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_region uuid;
  v_species uuid;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.community_on() then
    raise exception 'community posts are switched off' using errcode = '55000', hint = 'community_off';
  end if;
  if (select count(*) from public.posts p where p.author_id = v_uid and p.created_at > now() - interval '1 day') >= 10 then
    raise exception 'too many posts today' using errcode = '54000';
  end if;
  select r.id into v_region from public.regions r where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023', hint = 'district_required';
  end if;
  if p_species_slug is not null then
    select s.id into v_species from public.species s where s.slug = p_species_slug;
  end if;
  insert into public.posts (author_id, kind, region_id, water_type, species_id, body, locale)
  values (v_uid, 'story', v_region, p_water_type, v_species, btrim(p_body), p_locale)
  returning id into v_id;
  return v_id;
end;
$$;

-- Author removes their own post (kept for moderation history).
create or replace function public.delete_post(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.posts set deleted_at = now()
   where id = p_id and author_id = (select auth.uid()) and deleted_at is null;
  if not found then
    raise exception 'post not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Public feed, newest first, filtered by district, water type or species.
-- Keyset pagination with p_before (created_at of the last row seen).
create or replace function public.get_feed(
  p_locale text default 'ml', p_region_code text default null, p_water_type text default null,
  p_species_slug text default null, p_before timestamptz default null, p_limit integer default 20)
returns table (
  id uuid, kind text, author_name text, is_mine boolean,
  district_code text, district_name text, water_type text,
  species_slug text, species_name text, body text,
  caught_on date, weight_g integer, length_mm integer, released boolean,
  photos text[], created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, p.kind,
         case when pr.visibility = 'public' then pr.display_name end,
         p.author_id = (select auth.uid()),
         r.code, coalesce(rt.name, ren.name, r.code),
         p.water_type,
         s.slug, coalesce(st.common_name, sen.common_name),
         p.body, p.caught_on, p.weight_g, p.length_mm, p.released,
         coalesce((select array_agg(ph.object_path order by ph.sort_order)
                     from public.post_photos ph where ph.post_id = p.id), '{}'),
         p.created_at
    from public.posts p
    join public.regions r on r.id = p.region_id
    left join public.profiles pr on pr.id = p.author_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
    left join public.species s on s.id = p.species_id
    left join public.species_translations st  on st.species_id  = s.id and st.locale = p_locale
    left join public.species_translations sen on sen.species_id = s.id and sen.locale = 'en'
   where private.community_on()
     and p.deleted_at is null
     and p.moderation_state = 'visible'
     and (p_region_code is null or r.code = p_region_code)
     and (p_water_type is null or p.water_type = p_water_type)
     and (p_species_slug is null or s.slug = p_species_slug)
     and (p_before is null or p.created_at < p_before)
   order by p.created_at desc
   limit least(greatest(coalesce(p_limit, 20), 1), 50);
$$;

-- My own posts, including hidden ones, so I can see their state.
create or replace function public.my_posts(p_locale text default 'ml')
returns table (id uuid, kind text, catch_id uuid, moderation_state text, body text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, p.kind, p.catch_id, p.moderation_state, p.body, p.created_at
    from public.posts p
   where p.author_id = (select auth.uid()) and p.deleted_at is null
   order by p.created_at desc
   limit 200;
$$;

-- Server-only: the publish-post-photo Edge Function records a re-encoded copy.
create or replace function public.attach_post_photo(
  p_post_id uuid, p_object_path text, p_width integer, p_height integer, p_sort integer default 0)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if (select count(*) from public.post_photos ph where ph.post_id = p_post_id) >= 4 then
    raise exception 'at most four photos' using errcode = '54000';
  end if;
  insert into public.post_photos (post_id, object_path, width, height, sort_order)
  values (p_post_id, p_object_path, p_width, p_height, p_sort)
  returning id into v_id;
  return v_id;
end;
$$;

-- Photos the Edge Function may copy for my post: uploaded originals of the
-- linked catch, at most four.
create or replace function public.post_photo_sources(p_post_id uuid)
returns table (media_id uuid, object_path text, mime_type text)
language sql
stable
security definer
set search_path = ''
as $$
  select m.id, m.object_path, m.mime_type
    from public.posts p
    join public.catch_media m on m.catch_id = p.catch_id and m.owner_id = p.author_id
   where p.id = p_post_id and p.author_id = (select auth.uid()) and p.deleted_at is null
     and m.upload_state in ('uploaded', 'processed')
     and not exists (select 1 from public.post_photos ph where ph.post_id = p.id)
   order by m.created_at
   limit 4;
$$;

-- Re-encoded post photos: private bucket, readable only while the post is public.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('post-photos', 'post-photos', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

-- Storage policies run as the caller, who cannot read posts directly, so
-- the check is a narrow definer function that answers yes or no per path.
create or replace function public.post_photo_readable(p_path text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.post_photos ph
                  where ph.object_path = p_path and private.post_is_public(ph.post_id));
$$;

create policy post_photos_public_read on storage.objects for select to anon, authenticated
  using (bucket_id = 'post-photos' and public.post_photo_readable(name));

revoke all on function public.publish_catch(uuid, text, text, text) from public, anon;
revoke all on function public.publish_story(text, text, text, text, text) from public, anon;
revoke all on function public.delete_post(uuid) from public, anon;
revoke all on function public.get_feed(text, text, text, text, timestamptz, integer) from public;
revoke all on function public.my_posts(text) from public, anon;
revoke all on function public.attach_post_photo(uuid, text, integer, integer, integer) from public, anon, authenticated;
revoke all on function public.post_photo_sources(uuid) from public, anon;
grant execute on function public.publish_catch(uuid, text, text, text) to authenticated;
grant execute on function public.publish_story(text, text, text, text, text) to authenticated;
grant execute on function public.delete_post(uuid) to authenticated;
grant execute on function public.get_feed(text, text, text, text, timestamptz, integer) to anon, authenticated;
grant execute on function public.my_posts(text) to authenticated;
grant execute on function public.attach_post_photo(uuid, text, integer, integer, integer) to service_role;
grant execute on function public.post_photo_sources(uuid) to authenticated;
revoke all on function public.post_photo_readable(text) from public;
grant execute on function public.post_photo_readable(text) to anon, authenticated;
