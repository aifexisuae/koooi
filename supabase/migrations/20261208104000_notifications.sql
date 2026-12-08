-- S6-06 In-app notification inbox (FR-17). The server writes notifications
-- when someone comments on, likes or follows through your post, and when a
-- moderator removes your content or decides your appeal. Each notification
-- is a kind plus a small payload (no other user's id or name); apps render
-- the text in the reader's language. Members opt out per category; opted
-- out categories are not written at all. Push delivery (FCM) comes later
-- and will read the same rows. Tables stay closed.

create table public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  category    text not null check (category in ('social', 'moderation')),
  kind        text not null check (kind in ('comment', 'like', 'follow', 'removed', 'appeal_upheld', 'appeal_overturned')),
  post_id     uuid references public.posts (id) on delete cascade,
  count       integer not null default 1 check (count >= 1),
  created_at  timestamptz not null default now(),
  read_at     timestamptz
);

create index notifications_user on public.notifications (user_id, created_at desc);
create index notifications_unread on public.notifications (user_id) where read_at is null;

create table public.notification_prefs (
  user_id   uuid not null references auth.users (id) on delete cascade,
  category  text not null check (category in ('social', 'moderation')),
  enabled   boolean not null,
  primary key (user_id, category)
);

alter table public.notifications enable row level security;
alter table public.notification_prefs enable row level security;

-- Writes one notification unless the member opted out of the category or
-- is notifying themselves. Unread likes on the same post fold into one.
create or replace function private.notify(p_user uuid, p_actor uuid, p_category text, p_kind text, p_post uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_user is null or p_user = p_actor then
    return;
  end if;
  if exists (select 1 from public.notification_prefs np
              where np.user_id = p_user and np.category = p_category and not np.enabled) then
    return;
  end if;
  if p_actor is not null and private.blocked_between(p_user, p_actor) then
    return;
  end if;
  if p_kind = 'like' then
    update public.notifications
       set count = count + 1, created_at = now()
     where user_id = p_user and kind = 'like' and post_id = p_post and read_at is null;
    if found then
      return;
    end if;
  end if;
  insert into public.notifications (user_id, category, kind, post_id)
  values (p_user, p_category, p_kind, p_post);
end;
$$;

revoke all on function private.notify(uuid, uuid, text, text, uuid) from public, anon, authenticated;

create or replace function private.on_comment_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.notify((select p.author_id from public.posts p where p.id = new.post_id),
                         new.author_id, 'social', 'comment', new.post_id);
  return null;
end;
$$;

create or replace function private.on_like_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.notify((select p.author_id from public.posts p where p.id = new.post_id),
                         new.user_id, 'social', 'like', new.post_id);
  return null;
end;
$$;

create or replace function private.on_follow_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.notify(new.followee_id, new.follower_id, 'social', 'follow', null);
  return null;
end;
$$;

create or replace function private.on_moderation_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.decision = 'remove' then
    perform private.notify(new.author_id, null, 'moderation', 'removed',
      case new.target_kind when 'post' then new.target_id
        else (select c.post_id from public.post_comments c where c.id = new.target_id) end);
  end if;
  return null;
end;
$$;

create or replace function private.on_appeal_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.state = 'open' and new.state in ('upheld', 'overturned') then
    perform private.notify(new.appellant_id, null, 'moderation',
      case new.state when 'upheld' then 'appeal_upheld' else 'appeal_overturned' end, null);
  end if;
  return null;
end;
$$;

revoke all on function private.on_comment_notify() from public, anon, authenticated;
revoke all on function private.on_like_notify() from public, anon, authenticated;
revoke all on function private.on_follow_notify() from public, anon, authenticated;
revoke all on function private.on_moderation_notify() from public, anon, authenticated;
revoke all on function private.on_appeal_notify() from public, anon, authenticated;

create trigger post_comments_notify after insert on public.post_comments
  for each row execute function private.on_comment_notify();
create trigger post_reactions_notify after insert on public.post_reactions
  for each row execute function private.on_like_notify();
create trigger follows_notify after insert on public.follows
  for each row execute function private.on_follow_notify();
create trigger moderation_actions_notify after insert on public.moderation_actions
  for each row execute function private.on_moderation_notify();
create trigger appeals_notify after update on public.appeals
  for each row execute function private.on_appeal_notify();

-- My inbox, newest first, with the unread total.
create or replace function public.my_notifications(p_limit integer default 50)
returns table (id uuid, category text, kind text, post_id uuid, count integer, created_at timestamptz, read boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select n.id, n.category, n.kind, n.post_id, n.count, n.created_at, n.read_at is not null
    from public.notifications n
   where n.user_id = (select auth.uid())
   order by n.created_at desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100);
$$;

create or replace function public.unread_notifications()
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::int from public.notifications n
   where n.user_id = (select auth.uid()) and n.read_at is null;
$$;

-- Marks the given notifications (or all, when p_ids is null) as read.
create or replace function public.mark_notifications_read(p_ids uuid[] default null)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_n integer;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  update public.notifications
     set read_at = now()
   where user_id = v_uid and read_at is null and (p_ids is null or id = any (p_ids));
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

-- Category switches; categories default to on.
create or replace function public.my_notification_prefs()
returns table (category text, enabled boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select c.category, coalesce(np.enabled, true)
    from unnest(array['social', 'moderation']) as c(category)
    left join public.notification_prefs np
      on np.user_id = (select auth.uid()) and np.category = c.category
   where (select auth.uid()) is not null;
$$;

create or replace function public.set_notification_pref(p_category text, p_enabled boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if p_category not in ('social', 'moderation') or p_enabled is null then
    raise exception 'unknown category' using errcode = '22023';
  end if;
  insert into public.notification_prefs (user_id, category, enabled)
  values (v_uid, p_category, p_enabled)
  on conflict (user_id, category) do update set enabled = excluded.enabled;
end;
$$;

revoke all on function public.my_notifications(integer) from public, anon;
revoke all on function public.unread_notifications() from public, anon;
revoke all on function public.mark_notifications_read(uuid[]) from public, anon;
revoke all on function public.my_notification_prefs() from public, anon;
revoke all on function public.set_notification_pref(text, boolean) from public, anon;
grant execute on function public.my_notifications(integer) to authenticated;
grant execute on function public.unread_notifications() to authenticated;
grant execute on function public.mark_notifications_read(uuid[]) to authenticated;
grant execute on function public.my_notification_prefs() to authenticated;
grant execute on function public.set_notification_pref(text, boolean) to authenticated;
