-- S13-01 Push notifications (FR-17, integration spec: Push). Push is a
-- second way to deliver the in-app inbox (S6-06), not a second inbox: every
-- row written to public.notifications is also sent to the member's devices
-- while the notifications.push flag is on, the member has a device token and
-- has not switched the category off. Text is rendered on the server in the
-- member's language when the push is sent; no other member's id or name is
-- ever stored or sent.
--
-- New here:
--   * device_tokens: FCM registration tokens (Android, iOS, web). A token
--     belongs to whoever signed in on that device last, so a shared phone
--     never shows the previous member's notifications.
--   * four categories with their own switch: tides, gear, clubs, advisories,
--     and their kinds (tide_window, gear_due, event_tomorrow, advisory).
--   * a push outbox on notifications (push_state) drained by the
--     send-notification Edge Function with bounded retries.
--   * service-only queue functions for the scheduled reminders, each
--     idempotent per day through a per-member dedupe key.
-- Tables stay closed; members use the functions below.

insert into public.feature_flags (key, enabled, description) values
  ('notifications.push', false,
   'Push delivery (FCM) of inbox notifications and the scheduled tide, gear and club reminders. Needs Firebase credentials.')
on conflict (key) do nothing;

-- Categories, kinds and the fields the new kinds need -------------------------------

alter table public.notifications drop constraint notifications_category_check;
alter table public.notifications add constraint notifications_category_check
  check (category in ('social', 'moderation', 'support', 'tides', 'gear', 'clubs', 'advisories'));
alter table public.notifications drop constraint notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('comment', 'like', 'follow', 'removed', 'appeal_upheld', 'appeal_overturned', 'ticket_reply',
                  'tide_window', 'gear_due', 'event_tomorrow', 'advisory'));

alter table public.notifications
  add column payload          jsonb not null default '{}' check (jsonb_typeof(payload) = 'object' and octet_length(payload::text) <= 2000),
  add column event_id         uuid references public.events (id) on delete cascade,
  add column advisory_id      uuid references public.advisories (id) on delete cascade,
  add column dedupe_key       text check (char_length(dedupe_key) <= 120),
  add column push_state       text not null default 'none' check (push_state in ('none', 'pending', 'sending', 'sent', 'failed')),
  add column push_attempts    integer not null default 0 check (push_attempts between 0 and 10),
  add column push_claimed_at  timestamptz,
  add column pushed_at        timestamptz;

create unique index notifications_dedupe on public.notifications (user_id, dedupe_key) where dedupe_key is not null;
create index notifications_push_outbox on public.notifications (push_state, created_at)
  where push_state in ('pending', 'sending');

alter table public.notification_prefs drop constraint notification_prefs_category_check;
alter table public.notification_prefs add constraint notification_prefs_category_check
  check (category in ('social', 'moderation', 'tides', 'gear', 'clubs', 'advisories'));

-- Device tokens ----------------------------------------------------------------------

create table public.device_tokens (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  token       text not null unique check (char_length(token) between 20 and 4096),
  platform    text not null check (platform in ('android', 'ios', 'web')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index device_tokens_user on public.device_tokens (user_id, updated_at desc);

alter table public.device_tokens enable row level security;
-- No grants: written through register/unregister_device_token, read only by
-- the push sender (service role).

-- Saves this device's token for the caller. A token already saved for
-- someone else moves to the caller. Keeps the ten most recent per member.
create or replace function public.register_device_token(p_token text, p_platform text)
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
  if p_token is null or char_length(p_token) not between 20 and 4096 or p_token ~ '\s' then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  if p_platform is null or p_platform not in ('android', 'ios', 'web') then
    raise exception 'unknown platform' using errcode = '22023';
  end if;
  insert into public.device_tokens (user_id, token, platform)
  values (v_uid, p_token, p_platform)
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
  delete from public.device_tokens d
   where d.user_id = v_uid
     and d.id not in (select k.id from public.device_tokens k where k.user_id = v_uid
                       order by k.updated_at desc limit 10);
end;
$$;

-- Forgets this device's token (sign-out). Only the caller's own token.
create or replace function public.unregister_device_token(p_token text)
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
  delete from public.device_tokens where user_id = v_uid and token = p_token;
end;
$$;

-- Push outbox ------------------------------------------------------------------------

create or replace function private.flag_enabled(p_key text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = p_key), false);
$$;

-- New inbox rows go to the outbox while push is on and the member has a device.
create or replace function private.on_notification_push()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if private.flag_enabled('notifications.push')
     and exists (select 1 from public.device_tokens d where d.user_id = new.user_id) then
    new.push_state := 'pending';
  end if;
  return new;
end;
$$;

create trigger notifications_push before insert on public.notifications
  for each row execute function private.on_notification_push();

-- The name shown with an event or advisory, in the reader's language
-- (falling back to English, then Malayalam).
create or replace function private.notification_subject(p_kind text, p_event uuid, p_advisory uuid, p_locale text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case p_kind
    when 'event_tomorrow' then (
      select c.name from public.events e join public.clubs c on c.id = e.club_id where e.id = p_event)
    when 'advisory' then (
      select t.title from public.advisory_translations t
       where t.advisory_id = p_advisory and t.locale in (p_locale, 'en', 'ml')
       order by case t.locale when p_locale then 0 when 'en' then 1 else 2 end
       limit 1)
  end;
$$;

-- Hands the sender up to p_limit pending pushes with the member's language
-- and devices; rows left in 'sending' for ten minutes are handed out again.
-- Nothing is handed out while the flag is off.
create or replace function public.claim_push_batch(p_limit integer default 100)
returns table (id uuid, category text, kind text, count integer, payload jsonb, subject text,
               locale text, tokens jsonb)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.flag_enabled('notifications.push') then
    return;
  end if;
  return query
  with picked as (
    select n.id from public.notifications n
     where n.push_state = 'pending'
        or (n.push_state = 'sending' and n.push_claimed_at < now() - interval '10 minutes')
     order by n.created_at
     limit least(greatest(coalesce(p_limit, 100), 1), 500)
     for update skip locked
  ), claimed as (
    update public.notifications n
       set push_state = 'sending', push_claimed_at = now(), push_attempts = n.push_attempts + 1
      from picked
     where n.id = picked.id
    returning n.*
  )
  select c.id, c.category, c.kind, c.count, c.payload,
         private.notification_subject(c.kind, c.event_id, c.advisory_id, coalesce(p.locale, 'ml')),
         coalesce(p.locale, 'ml'),
         coalesce((select jsonb_agg(jsonb_build_object('token', d.token, 'platform', d.platform))
                     from public.device_tokens d where d.user_id = c.user_id), '[]'::jsonb)
    from claimed c
    left join public.profiles p on p.id = c.user_id;
end;
$$;

-- Records the outcome: sent rows are done, failed rows go back to the outbox
-- until their third attempt, and tokens FCM no longer knows are forgotten.
create or replace function public.finish_push(p_sent uuid[], p_failed uuid[], p_dead_tokens text[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.notifications
     set push_state = 'sent', pushed_at = now()
   where id = any (coalesce(p_sent, '{}')) and push_state = 'sending';
  update public.notifications
     set push_state = case when push_attempts >= 3 then 'failed' else 'pending' end
   where id = any (coalesce(p_failed, '{}')) and push_state = 'sending';
  delete from public.device_tokens where token = any (coalesce(p_dead_tokens, '{}'));
end;
$$;

-- Reminders ----------------------------------------------------------------------------

-- Writes one reminder unless the member switched the category off or already
-- has this reminder (dedupe key). Returns whether a row was written.
create or replace function private.notify_reminder(
  p_user uuid, p_category text, p_kind text, p_payload jsonb, p_dedupe text,
  p_event uuid default null, p_advisory uuid default null)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (select 1 from public.notification_prefs np
              where np.user_id = p_user and np.category = p_category and not np.enabled) then
    return false;
  end if;
  insert into public.notifications (user_id, category, kind, payload, dedupe_key, event_id, advisory_id)
  values (p_user, p_category, p_kind, coalesce(p_payload, '{}'), p_dedupe, p_event, p_advisory)
  on conflict (user_id, dedupe_key) where dedupe_key is not null do nothing;
  return found;
end;
$$;

-- Home places (town level, 0.1 degree cells, any country) of members who
-- would get a tide alert: the tides switch on and at least one device. The
-- forecast is fetched once per cell. Empty while push is off.
create or replace function public.tide_alert_cells()
returns table (lat double precision, lng double precision, members integer)
language sql
stable
security definer
set search_path = ''
as $$
  select p.home_lat::double precision, p.home_lng::double precision, count(*)::integer
    from public.profiles p
   where private.flag_enabled('notifications.push')
     and p.home_lat is not null and p.home_lng is not null
     and exists (select 1 from public.device_tokens d where d.user_id = p.id)
     and not exists (select 1 from public.notification_prefs np
                      where np.user_id = p.id and np.category = 'tides' and not np.enabled)
   group by p.home_lat, p.home_lng
   order by p.home_lat, p.home_lng;
$$;

-- Tells the members living in a cell about tomorrow's fishing window. The
-- window comes from the forecast (notify-tide-window); p_day and the times
-- are the cell's local date and HH:MM. Once per member per day.
create or replace function public.queue_tide_alerts(
  p_lat double precision, p_lng double precision, p_day date, p_start text, p_end text)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_n integer := 0;
  v_user uuid;
begin
  if not private.flag_enabled('notifications.push') then
    return 0;
  end if;
  if p_lat is null or p_lng is null or p_day is null
     or coalesce(p_start, '') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'
     or coalesce(p_end, '') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' then
    raise exception 'invalid window' using errcode = '22023';
  end if;
  for v_user in
    select p.id from public.profiles p
     where p.home_lat = round(p_lat::numeric, 1) and p.home_lng = round(p_lng::numeric, 1)
       and exists (select 1 from public.device_tokens d where d.user_id = p.id)
  loop
    if private.notify_reminder(v_user, 'tides', 'tide_window',
         jsonb_build_object('date', p_day, 'start', p_start, 'end', p_end),
         'tide:' || p_day::text) then
      v_n := v_n + 1;
    end if;
  end loop;
  return v_n;
end;
$$;

-- One batched reminder per member whose gear upkeep is overdue or due today,
-- using the same rule as the gear screen (my_gear_upkeep, run for each owner
-- in turn). Names the first three items. Once per member per day.
create or replace function public.queue_gear_reminders()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_claims text := current_setting('request.jwt.claims', true);
  v_sub text := current_setting('request.jwt.claim.sub', true);
  v_user uuid;
  v_items jsonb;
  v_count integer;
  v_n integer := 0;
begin
  if not private.flag_enabled('notifications.push') then
    return 0;
  end if;
  for v_user in
    select distinct g.user_id from public.gear_items g
     where not exists (select 1 from public.notification_prefs np
                        where np.user_id = g.user_id and np.category = 'gear' and not np.enabled)
  loop
    perform set_config('request.jwt.claim.sub', '', true);
    perform set_config('request.jwt.claims', jsonb_build_object('sub', v_user, 'role', 'authenticated')::text, true);
    select count(*)::integer,
           coalesce(jsonb_agg(jsonb_build_object('gear', u.gear_name, 'task', u.task)) filter (where u.rn <= 3), '[]')
      into v_count, v_items
      from (select x.*, row_number() over () as rn from public.my_gear_upkeep() x
             where x.status = 'overdue' or x.due_at <= current_date) u;
    if v_count > 0 and private.notify_reminder(v_user, 'gear', 'gear_due',
         jsonb_build_object('count', v_count, 'items', v_items), 'gear:' || current_date::text) then
      v_n := v_n + 1;
    end if;
  end loop;
  perform set_config('request.jwt.claims', coalesce(v_claims, ''), true);
  perform set_config('request.jwt.claim.sub', coalesce(v_sub, ''), true);
  return v_n;
end;
$$;

-- Reminds club members and registered anglers of published events that start
-- tomorrow in the event's local time. Once per member per event.
create or replace function public.queue_event_reminders(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
  v_n integer := 0;
begin
  if not private.flag_enabled('notifications.push') then
    return 0;
  end if;
  for v_row in
    with tomorrow as (
      select e.id, e.club_id, to_char(e.starts_at at time zone r.time_zone, 'HH24:MI') as at
        from public.events e
        join public.regions r on r.id = e.region_id
        join public.clubs c on c.id = e.club_id and c.state = 'verified'
       where e.state = 'published'
         and (e.starts_at at time zone r.time_zone)::date = (p_now at time zone r.time_zone)::date + 1
    )
    select distinct t.id as event_id, t.at, m.user_id
      from tomorrow t
      join lateral (
        select cm.user_id from public.club_members cm where cm.club_id = t.club_id
        union
        select er.user_id from public.event_registrations er where er.event_id = t.id
      ) m on true
  loop
    if private.notify_reminder(v_row.user_id, 'clubs', 'event_tomorrow',
         jsonb_build_object('time', v_row.at), 'event:' || v_row.event_id::text, v_row.event_id) then
      v_n := v_n + 1;
    end if;
  end loop;
  return v_n;
end;
$$;

-- Caution and danger advisories reach members whose district is inside the
-- advisory's region (a Kerala-wide notice reaches every Kerala district).
create or replace function private.on_advisory_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid;
begin
  if new.severity not in ('caution', 'danger') or not private.flag_enabled('notifications.push') then
    return null;
  end if;
  for v_user in
    with recursive scope as (
      select r.id from public.regions r where r.id = new.region_id
      union all
      select c.id from public.regions c join scope s on c.parent_id = s.id
    )
    select p.id from public.profiles p where p.region_id in (select id from scope)
  loop
    perform private.notify_reminder(v_user, 'advisories', 'advisory',
      jsonb_build_object('severity', new.severity), 'advisory:' || new.id::text, null, new.id);
  end loop;
  return null;
end;
$$;

create trigger advisories_notify after insert on public.advisories
  for each row execute function private.on_advisory_notify();

-- Member functions, updated ---------------------------------------------------------

-- The inbox also returns the reminder details and the event or advisory name.
drop function public.my_notifications(integer);
create function public.my_notifications(p_limit integer default 50)
returns table (id uuid, category text, kind text, post_id uuid, ticket_id uuid, event_id uuid, count integer,
               payload jsonb, subject text, created_at timestamptz, read boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select n.id, n.category, n.kind, n.post_id, n.ticket_id, n.event_id, n.count, n.payload,
         private.notification_subject(n.kind, n.event_id, n.advisory_id,
           coalesce((select p.locale from public.profiles p where p.id = n.user_id), 'ml')),
         n.created_at, n.read_at is not null
    from public.notifications n
   where n.user_id = (select auth.uid())
   order by n.created_at desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100);
$$;

create or replace function public.my_notification_prefs()
returns table (category text, enabled boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select c.category, coalesce(np.enabled, true)
    from unnest(array['social', 'moderation', 'tides', 'gear', 'clubs', 'advisories']) with ordinality as c(category, ord)
    left join public.notification_prefs np
      on np.user_id = (select auth.uid()) and np.category = c.category
   where (select auth.uid()) is not null
   order by c.ord;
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
  if p_category is null or p_category not in ('social', 'moderation', 'tides', 'gear', 'clubs', 'advisories')
     or p_enabled is null then
    raise exception 'unknown category' using errcode = '22023';
  end if;
  insert into public.notification_prefs (user_id, category, enabled)
  values (v_uid, p_category, p_enabled)
  on conflict (user_id, category) do update set enabled = excluded.enabled;
end;
$$;

-- Grants -------------------------------------------------------------------------------

revoke all on function private.flag_enabled(text) from public, anon, authenticated;
revoke all on function private.on_notification_push() from public, anon, authenticated;
revoke all on function private.notification_subject(text, uuid, uuid, text) from public, anon, authenticated;
revoke all on function private.notify_reminder(uuid, text, text, jsonb, text, uuid, uuid) from public, anon, authenticated;
revoke all on function private.on_advisory_notify() from public, anon, authenticated;

revoke all on function public.register_device_token(text, text) from public, anon;
revoke all on function public.unregister_device_token(text) from public, anon;
revoke all on function public.my_notifications(integer) from public, anon;
revoke all on function public.my_notification_prefs() from public, anon;
revoke all on function public.set_notification_pref(text, boolean) from public, anon;
grant execute on function public.register_device_token(text, text) to authenticated;
grant execute on function public.unregister_device_token(text) to authenticated;
grant execute on function public.my_notifications(integer) to authenticated;
grant execute on function public.my_notification_prefs() to authenticated;
grant execute on function public.set_notification_pref(text, boolean) to authenticated;

-- The sender and the scheduled jobs run as the service role only.
revoke all on function public.claim_push_batch(integer) from public, anon, authenticated;
revoke all on function public.finish_push(uuid[], uuid[], text[]) from public, anon, authenticated;
revoke all on function public.tide_alert_cells() from public, anon, authenticated;
revoke all on function public.queue_tide_alerts(double precision, double precision, date, text, text) from public, anon, authenticated;
revoke all on function public.queue_gear_reminders() from public, anon, authenticated;
revoke all on function public.queue_event_reminders(timestamptz) from public, anon, authenticated;
grant execute on function public.claim_push_batch(integer) to service_role;
grant execute on function public.finish_push(uuid[], uuid[], text[]) to service_role;
grant execute on function public.tide_alert_cells() to service_role;
grant execute on function public.queue_tide_alerts(double precision, double precision, date, text, text) to service_role;
grant execute on function public.queue_gear_reminders() to service_role;
grant execute on function public.queue_event_reminders(timestamptz) to service_role;
