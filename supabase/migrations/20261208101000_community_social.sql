-- S6-02/S6-03 Community social layer (FR-08): comments, likes, follows,
-- reports and blocks. Rules live here, not in the apps:
-- - Nobody sees another member's user id. Follow, block and report act on a
--   post or comment, and the server resolves its author.
-- - Blocking works both ways: neither side sees, comments on or likes the
--   other's posts and comments.
-- - Three open reports from different people hide a post or comment until a
--   moderator reviews it (S6-04). History is kept; nothing is hard-deleted.
-- All of it sits behind the community.posts flag.

create table public.post_comments (
  id                uuid primary key default gen_random_uuid(),
  post_id           uuid not null references public.posts (id) on delete cascade,
  author_id         uuid not null references auth.users (id) on delete cascade,
  body              text not null check (char_length(btrim(body)) between 1 and 1000),
  moderation_state  text not null default 'visible' check (moderation_state in ('visible', 'hidden', 'removed')),
  created_at        timestamptz not null default now(),
  deleted_at        timestamptz
);

create index post_comments_post on public.post_comments (post_id, created_at);
create index post_comments_author on public.post_comments (author_id, created_at desc);

create table public.post_reactions (
  post_id     uuid not null references public.posts (id) on delete cascade,
  user_id     uuid not null references auth.users (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table public.follows (
  follower_id  uuid not null references auth.users (id) on delete cascade,
  followee_id  uuid not null references auth.users (id) on delete cascade,
  created_at   timestamptz not null default now(),
  primary key (follower_id, followee_id),
  check (follower_id <> followee_id)
);

create index follows_followee on public.follows (followee_id);

create table public.blocks (
  id          uuid primary key default gen_random_uuid(),
  blocker_id  uuid not null references auth.users (id) on delete cascade,
  blocked_id  uuid not null references auth.users (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create index blocks_blocked on public.blocks (blocked_id);

create table public.reports (
  id           uuid primary key default gen_random_uuid(),
  reporter_id  uuid not null references auth.users (id) on delete cascade,
  target_kind  text not null check (target_kind in ('post', 'comment')),
  target_id    uuid not null,
  reason       text not null check (reason in ('spam', 'abuse', 'unsafe', 'private_info', 'illegal', 'other')),
  note         text check (note is null or char_length(note) <= 500),
  state        text not null default 'open' check (state in ('open', 'actioned', 'dismissed')),
  created_at   timestamptz not null default now(),
  resolved_at  timestamptz,
  unique (reporter_id, target_kind, target_id)
);

create index reports_open on public.reports (target_kind, target_id) where state = 'open';

alter table public.post_comments enable row level security;
alter table public.post_reactions enable row level security;
alter table public.follows enable row level security;
alter table public.blocks enable row level security;
alter table public.reports enable row level security;
-- No client grants: everything goes through the functions below.

-- True when either user blocks the other.
create or replace function private.blocked_between(p_a uuid, p_b uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_a is not null and p_b is not null and exists (
    select 1 from public.blocks b
     where (b.blocker_id = p_a and b.blocked_id = p_b) or (b.blocker_id = p_b and b.blocked_id = p_a));
$$;

revoke all on function private.blocked_between(uuid, uuid) from public, anon, authenticated;

-- A post the caller may interact with: public and no block either way.
create or replace function private.post_author_for(p_post uuid, p_uid uuid)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_author uuid;
begin
  if p_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.community_on() then
    raise exception 'community posts are switched off' using errcode = '55000', hint = 'community_off';
  end if;
  select p.author_id into v_author from public.posts p
   where p.id = p_post and p.deleted_at is null and p.moderation_state = 'visible';
  if v_author is null then
    raise exception 'post not found' using errcode = 'P0002';
  end if;
  if private.blocked_between(p_uid, v_author) then
    raise exception 'not allowed' using errcode = '42501', hint = 'blocked';
  end if;
  return v_author;
end;
$$;

revoke all on function private.post_author_for(uuid, uuid) from public, anon, authenticated;

-- Comments -------------------------------------------------------------------------
create or replace function public.add_comment(p_post_id uuid, p_body text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  perform private.post_author_for(p_post_id, v_uid);
  if (select count(*) from public.post_comments c where c.author_id = v_uid and c.created_at > now() - interval '1 day') >= 100 then
    raise exception 'too many comments today' using errcode = '54000';
  end if;
  insert into public.post_comments (post_id, author_id, body)
  values (p_post_id, v_uid, btrim(p_body))
  returning id into v_id;
  return v_id;
end;
$$;

create or replace function public.delete_comment(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.post_comments set deleted_at = now()
   where id = p_id and author_id = (select auth.uid()) and deleted_at is null;
  if not found then
    raise exception 'comment not found' using errcode = 'P0002';
  end if;
end;
$$;

create or replace function public.get_comments(p_post_id uuid)
returns table (id uuid, author_name text, is_mine boolean, body text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select c.id,
         case when pr.visibility = 'public' then pr.display_name end,
         c.author_id = (select auth.uid()),
         c.body, c.created_at
    from public.post_comments c
    join public.posts p on p.id = c.post_id
    left join public.profiles pr on pr.id = c.author_id
   where private.community_on()
     and c.post_id = p_post_id
     and p.deleted_at is null and p.moderation_state = 'visible'
     and c.deleted_at is null and c.moderation_state = 'visible'
     and not private.blocked_between((select auth.uid()), c.author_id)
     and not private.blocked_between((select auth.uid()), p.author_id)
   order by c.created_at
   limit 200;
$$;

-- Likes and follows ------------------------------------------------------------------
create or replace function public.set_reaction(p_post_id uuid, p_on boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  perform private.post_author_for(p_post_id, v_uid);
  if p_on then
    insert into public.post_reactions (post_id, user_id) values (p_post_id, v_uid) on conflict do nothing;
  else
    delete from public.post_reactions where post_id = p_post_id and user_id = v_uid;
  end if;
end;
$$;

-- Follow or unfollow the author of a post.
create or replace function public.follow_author(p_post_id uuid, p_on boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_author uuid := private.post_author_for(p_post_id, v_uid);
begin
  if v_author = v_uid then
    raise exception 'cannot follow yourself' using errcode = '22023';
  end if;
  if p_on then
    insert into public.follows (follower_id, followee_id) values (v_uid, v_author) on conflict do nothing;
  else
    delete from public.follows where follower_id = v_uid and followee_id = v_author;
  end if;
end;
$$;

-- Blocks -------------------------------------------------------------------------------
-- Block the author of a post or comment. Blocking also ends follows both ways.
create or replace function public.block_author(p_kind text, p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_author uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  v_author := case p_kind
    when 'post' then (select p.author_id from public.posts p where p.id = p_id)
    when 'comment' then (select c.author_id from public.post_comments c where c.id = p_id)
  end;
  if v_author is null then
    raise exception 'not found' using errcode = 'P0002';
  end if;
  if v_author = v_uid then
    raise exception 'cannot block yourself' using errcode = '22023';
  end if;
  insert into public.blocks (blocker_id, blocked_id) values (v_uid, v_author) on conflict do nothing;
  delete from public.follows
   where (follower_id = v_uid and followee_id = v_author) or (follower_id = v_author and followee_id = v_uid);
end;
$$;

create or replace function public.my_blocks()
returns table (id uuid, display_name text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select b.id, case when pr.visibility = 'public' then pr.display_name end, b.created_at
    from public.blocks b
    left join public.profiles pr on pr.id = b.blocked_id
   where b.blocker_id = (select auth.uid())
   order by b.created_at desc;
$$;

create or replace function public.unblock(p_block_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.blocks where id = p_block_id and blocker_id = (select auth.uid());
  if not found then
    raise exception 'block not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Reports --------------------------------------------------------------------------------
-- Report a post or comment once. At three open reports from different
-- people the item is hidden until a moderator decides.
create or replace function public.report_content(p_kind text, p_id uuid, p_reason text, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_author uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  v_author := case p_kind
    when 'post' then (select p.author_id from public.posts p where p.id = p_id and p.deleted_at is null)
    when 'comment' then (select c.author_id from public.post_comments c where c.id = p_id and c.deleted_at is null)
  end;
  if v_author is null then
    raise exception 'not found' using errcode = 'P0002';
  end if;
  if v_author = v_uid then
    raise exception 'cannot report yourself' using errcode = '22023';
  end if;
  if (select count(*) from public.reports r where r.reporter_id = v_uid and r.created_at > now() - interval '1 day') >= 30 then
    raise exception 'too many reports today' using errcode = '54000';
  end if;
  insert into public.reports (reporter_id, target_kind, target_id, reason, note)
  values (v_uid, p_kind, p_id, p_reason, nullif(btrim(p_note), ''))
  on conflict (reporter_id, target_kind, target_id) do nothing;
  if (select count(*) from public.reports r
       where r.target_kind = p_kind and r.target_id = p_id and r.state = 'open') >= 3 then
    if p_kind = 'post' then
      update public.posts set moderation_state = 'hidden' where id = p_id and moderation_state = 'visible';
    else
      update public.post_comments set moderation_state = 'hidden' where id = p_id and moderation_state = 'visible';
    end if;
  end if;
end;
$$;

-- Feed with counts, my like and follow state, blocks, a following filter
-- and a single-post lookup (p_post_id) for the post page.
drop function public.get_feed(text, text, text, text, timestamptz, integer);

create or replace function public.get_feed(
  p_locale text default 'ml', p_region_code text default null, p_water_type text default null,
  p_species_slug text default null, p_before timestamptz default null, p_limit integer default 20,
  p_following boolean default false, p_post_id uuid default null)
returns table (
  id uuid, kind text, author_name text, is_mine boolean,
  district_code text, district_name text, water_type text,
  species_slug text, species_name text, body text,
  caught_on date, weight_g integer, length_mm integer, released boolean,
  photos text[], created_at timestamptz,
  likes integer, comments integer, liked boolean, following boolean)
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
         p.created_at,
         (select count(*)::int from public.post_reactions x where x.post_id = p.id),
         (select count(*)::int from public.post_comments c
           where c.post_id = p.id and c.deleted_at is null and c.moderation_state = 'visible'),
         exists (select 1 from public.post_reactions x where x.post_id = p.id and x.user_id = (select auth.uid())),
         exists (select 1 from public.follows f where f.follower_id = (select auth.uid()) and f.followee_id = p.author_id)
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
     and not private.blocked_between((select auth.uid()), p.author_id)
     and (not coalesce(p_following, false) or exists (
           select 1 from public.follows f where f.follower_id = (select auth.uid()) and f.followee_id = p.author_id))
     and (p_post_id is null or p.id = p_post_id)
     and (p_region_code is null or r.code = p_region_code)
     and (p_water_type is null or p.water_type = p_water_type)
     and (p_species_slug is null or s.slug = p_species_slug)
     and (p_before is null or p.created_at < p_before)
   order by p.created_at desc
   limit least(greatest(coalesce(p_limit, 20), 1), 50);
$$;

revoke all on function public.add_comment(uuid, text) from public, anon;
revoke all on function public.delete_comment(uuid) from public, anon;
revoke all on function public.get_comments(uuid) from public;
revoke all on function public.set_reaction(uuid, boolean) from public, anon;
revoke all on function public.follow_author(uuid, boolean) from public, anon;
revoke all on function public.block_author(text, uuid) from public, anon;
revoke all on function public.my_blocks() from public, anon;
revoke all on function public.unblock(uuid) from public, anon;
revoke all on function public.report_content(text, uuid, text, text) from public, anon;
revoke all on function public.get_feed(text, text, text, text, timestamptz, integer, boolean, uuid) from public;
grant execute on function public.add_comment(uuid, text) to authenticated;
grant execute on function public.delete_comment(uuid) to authenticated;
grant execute on function public.get_comments(uuid) to anon, authenticated;
grant execute on function public.set_reaction(uuid, boolean) to authenticated;
grant execute on function public.follow_author(uuid, boolean) to authenticated;
grant execute on function public.block_author(text, uuid) to authenticated;
grant execute on function public.my_blocks() to authenticated;
grant execute on function public.unblock(uuid) to authenticated;
grant execute on function public.report_content(text, uuid, text, text) to authenticated;
grant execute on function public.get_feed(text, text, text, text, timestamptz, integer, boolean, uuid) to anon, authenticated;
