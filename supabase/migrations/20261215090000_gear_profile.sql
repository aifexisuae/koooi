-- S12-01 Angler gear profile: the angler's own tackle (rods, reels, lures and
-- the rest), upkeep tasks and the line on each reel.
--
-- Everything here is private to its owner (RLS default deny, owner-only
-- policies). Sessions are the owner's trips: line health and upkeep that is
-- counted in sessions use the trips started since the line was spooled or
-- the task was last done. The server works out health, due dates and status
-- so phones and the web show the same thing.
--
-- Writes go through functions only (save/delete gear and upkeep, mark done,
-- log a line change). log_line_change closes the current line and starts the
-- new one in one transaction; at most one line per reel is open
-- (replaced_at is null).

create table public.gear_items (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name         text not null check (char_length(btrim(name)) between 1 and 80),
  category     text not null check (category in ('rod', 'reel', 'lure', 'line', 'hook', 'net', 'boat', 'other')),
  brand        text check (brand is null or char_length(brand) <= 60),
  model        text check (model is null or char_length(model) <= 80),
  series       text check (series is null or char_length(series) <= 60),
  -- Type-specific fields (gear ratio, length, power, weight...), short
  -- text values only.
  specs        jsonb not null default '{}'::jsonb
                 check (jsonb_typeof(specs) = 'object' and pg_column_size(specs) <= 4096),
  purchased_at date check (purchased_at is null or purchased_at >= date '1950-01-01'),
  price_paid   numeric(12, 2) check (price_paid is null or price_paid between 0 and 10000000),
  notes        text check (notes is null or char_length(notes) <= 1000),
  photo_url    text check (photo_url is null or (char_length(photo_url) <= 500 and photo_url ~ '^https://')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create index gear_items_user on public.gear_items (user_id, category);

create table public.gear_maintenance (
  id                      uuid primary key default gen_random_uuid(),
  gear_item_id            uuid not null references public.gear_items (id) on delete cascade,
  task                    text not null check (char_length(btrim(task)) between 1 and 80),
  interval_days           integer check (interval_days is null or interval_days between 1 and 3650),
  interval_sessions       integer check (interval_sessions is null or interval_sessions between 1 and 1000),
  last_done_at            timestamptz,
  -- The owner's trip count when the task was last done (a snapshot kept
  -- with the record; sessions since are counted from last_done_at).
  last_done_session_count integer check (last_done_session_count is null or last_done_session_count >= 0),
  notes                   text check (notes is null or char_length(notes) <= 500),
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now(),
  check (interval_days is not null or interval_sessions is not null)
);

create index gear_maintenance_item on public.gear_maintenance (gear_item_id);

create table public.line_history (
  id                       uuid primary key default gen_random_uuid(),
  gear_item_id             uuid not null references public.gear_items (id) on delete cascade,
  line_brand               text check (line_brand is null or char_length(line_brand) <= 60),
  line_type                text not null check (line_type in ('mono', 'braid', 'fluoro')),
  line_strength_lb         numeric(5, 1) check (line_strength_lb is null or line_strength_lb between 0.5 and 500),
  spooled_at               date not null check (spooled_at >= date '1950-01-01'),
  replaced_at              date,
  session_count_at_replace integer check (session_count_at_replace is null or session_count_at_replace >= 0),
  created_at               timestamptz not null default now(),
  check (replaced_at is null or replaced_at >= spooled_at)
);

create unique index line_history_one_open on public.line_history (gear_item_id) where replaced_at is null;
create index line_history_item on public.line_history (gear_item_id, spooled_at desc);

-- Owner is always the caller; at most 500 items each (the write functions
-- run as definer, so this keeps the rule in one place).
create or replace function private.gear_item_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.user_id := auth.uid();
    if (select count(*) from public.gear_items g where g.user_id = new.user_id) >= 500 then
      raise exception 'gear limit reached' using errcode = '54000';
    end if;
  else
    new.user_id := old.user_id;
  end if;
  new.name := btrim(new.name);
  return new;
end;
$$;

-- A task stays on the gear it was made for.
create or replace function private.gear_maintenance_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    new.gear_item_id := old.gear_item_id;
  end if;
  new.task := btrim(new.task);
  return new;
end;
$$;

revoke all on function private.gear_item_guard() from public, anon, authenticated;
revoke all on function private.gear_maintenance_guard() from public, anon, authenticated;

create trigger gear_items_a_guard before insert or update on public.gear_items
  for each row execute function private.gear_item_guard();
create trigger gear_items_set_updated_at before update on public.gear_items
  for each row execute function private.set_updated_at();
create trigger gear_maintenance_a_guard before insert or update on public.gear_maintenance
  for each row execute function private.gear_maintenance_guard();
create trigger gear_maintenance_set_updated_at before update on public.gear_maintenance
  for each row execute function private.set_updated_at();

alter table public.gear_items enable row level security;
alter table public.gear_maintenance enable row level security;
alter table public.line_history enable row level security;

-- Owners read their own rows; every write goes through the functions below
-- (no direct table writes, security audit S9-01).
grant select on public.gear_items, public.gear_maintenance, public.line_history to authenticated;

create policy gear_items_owner_select on public.gear_items for select to authenticated
  using (user_id = (select auth.uid()));
create policy gear_maintenance_owner_select on public.gear_maintenance for select to authenticated
  using (exists (select 1 from public.gear_items g where g.id = gear_item_id and g.user_id = (select auth.uid())));
create policy line_history_owner_select on public.line_history for select to authenticated
  using (exists (select 1 from public.gear_items g where g.id = gear_item_id and g.user_id = (select auth.uid())));

-- Rules ---------------------------------------------------------------------------------

-- Recommended line change by type: months or sessions, whichever comes first.
create or replace function private.line_interval(p_type text, out days integer, out sessions integer)
language sql
immutable
set search_path = ''
as $$
  select case p_type when 'braid' then 365 when 'fluoro' then 270 else 180 end,
         case p_type when 'braid' then 30 when 'fluoro' then 20 else 15 end;
$$;

-- The caller's trips started on or after a time (deleted trips left out).
create or replace function private.gear_sessions_since(p_since timestamptz)
returns integer
language sql
stable
set search_path = ''
as $$
  select count(*)::integer from public.trips t
   where t.owner_id = (select auth.uid()) and t.deleted_at is null and t.started_at >= p_since;
$$;

revoke all on function private.line_interval(text) from public, anon, authenticated;
revoke all on function private.gear_sessions_since(timestamptz) from public, anon, authenticated;

-- Every upkeep item of mine (tasks and the current line on each reel), with
-- what is used, what is left and a status: overdue, soon or ok. Sorted
-- overdue first, then due soon, then the rest; soonest first within each.
-- Due soon: within 14 days, 2 sessions or 70% of a line's life. Runs as
-- definer for the private rule helpers; every row is filtered on the caller.
create or replace function public.my_gear_upkeep()
returns table (
  kind text, id uuid, gear_item_id uuid, gear_name text, category text, task text,
  interval_days integer, interval_sessions integer, last_done_at timestamptz,
  days_since integer, sessions_since integer, days_left integer, sessions_left integer,
  due_at date, health_pct integer, status text)
language sql
stable
security definer
set search_path = ''
as $$
  with tasks as (
    select 'task'::text as kind, m.id, g.id as gear_item_id, g.name as gear_name, g.category, m.task,
           m.interval_days, m.interval_sessions, m.last_done_at,
           (current_date - coalesce(m.last_done_at, m.created_at)::date) as days_since,
           private.gear_sessions_since(coalesce(m.last_done_at, m.created_at)) as sessions_since
      from public.gear_maintenance m
      join public.gear_items g on g.id = m.gear_item_id
     where g.user_id = (select auth.uid())
    union all
    select 'line', l.id, g.id, g.name, g.category, null,
           (private.line_interval(l.line_type)).days, (private.line_interval(l.line_type)).sessions,
           l.spooled_at::timestamptz,
           (current_date - l.spooled_at),
           private.gear_sessions_since(l.spooled_at::timestamptz)
      from public.line_history l
      join public.gear_items g on g.id = l.gear_item_id
     where g.user_id = (select auth.uid()) and l.replaced_at is null
  ), measured as (
    select t.*,
           t.interval_days - t.days_since as days_left,
           t.interval_sessions - t.sessions_since as sessions_left,
           (coalesce(t.last_done_at::date, current_date - t.days_since) + t.interval_days) as due_at,
           least(999, round(100 * greatest(
             coalesce(t.days_since::numeric / nullif(t.interval_days, 0), 0),
             coalesce(t.sessions_since::numeric / nullif(t.interval_sessions, 0), 0))))::integer as health_pct
      from tasks t
  )
  select m.kind, m.id, m.gear_item_id, m.gear_name, m.category, m.task,
         m.interval_days, m.interval_sessions, m.last_done_at,
         m.days_since, m.sessions_since, m.days_left, m.sessions_left, m.due_at, m.health_pct,
         case
           when m.days_left < 0 or m.sessions_left < 0 or (m.kind = 'line' and m.health_pct >= 100) then 'overdue'
           when m.days_left <= 14 or m.sessions_left <= 2 or (m.kind = 'line' and m.health_pct >= 70) then 'soon'
           else 'ok'
         end as status
    from measured m
   order by case
              when m.days_left < 0 or m.sessions_left < 0 or (m.kind = 'line' and m.health_pct >= 100) then 0
              when m.days_left <= 14 or m.sessions_left <= 2 or (m.kind = 'line' and m.health_pct >= 70) then 1
              else 2
            end,
            m.due_at nulls last, m.sessions_left nulls last, m.gear_name;
$$;

-- My gear with the current line on each reel and the next upkeep date.
-- status is the worst of the item's upkeep (line included): overdue, soon
-- or ok.
create or replace function public.my_gear_summary()
returns table (
  id uuid, name text, category text, brand text, model text, series text, specs jsonb,
  purchased_at date, price_paid numeric, notes text, photo_url text,
  created_at timestamptz, updated_at timestamptz,
  line jsonb, maintenance_count integer, overdue_count integer, due_soon_count integer,
  next_due_at date, status text)
language sql
stable
security invoker
set search_path = ''
as $$
  with upkeep as (select * from public.my_gear_upkeep())
  select g.id, g.name, g.category, g.brand, g.model, g.series, g.specs,
         g.purchased_at, g.price_paid, g.notes, g.photo_url, g.created_at, g.updated_at,
         (select jsonb_build_object(
                   'id', l.id, 'brand', l.line_brand, 'type', l.line_type,
                   'strength_lb', l.line_strength_lb, 'spooled_at', l.spooled_at,
                   'days_since', u.days_since, 'sessions_since', u.sessions_since,
                   'interval_days', u.interval_days, 'interval_sessions', u.interval_sessions,
                   'health_pct', u.health_pct, 'status', u.status)
            from public.line_history l
            join upkeep u on u.kind = 'line' and u.id = l.id
           where l.gear_item_id = g.id and l.replaced_at is null),
         (select count(*)::integer from upkeep u where u.gear_item_id = g.id and u.kind = 'task'),
         (select count(*)::integer from upkeep u where u.gear_item_id = g.id and u.status = 'overdue'),
         (select count(*)::integer from upkeep u where u.gear_item_id = g.id and u.status = 'soon'),
         (select min(u.due_at) from upkeep u where u.gear_item_id = g.id),
         coalesce((select case min(case u.status when 'overdue' then 0 when 'soon' then 1 else 2 end)
                            when 0 then 'overdue' when 1 then 'soon' else 'ok' end
                     from upkeep u where u.gear_item_id = g.id), 'ok')
    from public.gear_items g
   where g.user_id = (select auth.uid())
   order by g.category, g.name;
$$;

-- Adds (p_id null) or replaces one of my gear items. Specs keep up to 20
-- short text values; anything else in the object is dropped.
create or replace function public.save_gear_item(
  p_name text, p_category text, p_id uuid default null,
  p_brand text default null, p_model text default null, p_series text default null,
  p_specs jsonb default '{}'::jsonb, p_purchased_at date default null,
  p_price_paid numeric default null, p_notes text default null, p_photo_url text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_specs jsonb;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if p_specs is not null and jsonb_typeof(p_specs) <> 'object' then
    raise exception 'specs must be an object' using errcode = '22023';
  end if;
  select coalesce(jsonb_object_agg(left(btrim(e.key), 40), left(btrim(e.value #>> '{}'), 80)), '{}'::jsonb)
    into v_specs
    from (select key, value from jsonb_each(coalesce(p_specs, '{}'::jsonb))
           where jsonb_typeof(value) in ('string', 'number', 'boolean')
             and btrim(key) <> '' and btrim(value #>> '{}') <> ''
           order by key limit 20) e;
  if p_purchased_at is not null and p_purchased_at > current_date + 1 then
    raise exception 'purchase date is in the future' using errcode = '22023';
  end if;
  if p_id is null then
    insert into public.gear_items (name, category, brand, model, series, specs, purchased_at, price_paid, notes, photo_url)
    values (p_name, p_category, nullif(btrim(p_brand), ''), nullif(btrim(p_model), ''), nullif(btrim(p_series), ''),
            v_specs, p_purchased_at, p_price_paid, nullif(btrim(p_notes), ''), nullif(btrim(p_photo_url), ''))
    returning id into v_id;
  else
    -- A reel with line history stays a reel.
    if p_category <> 'reel' and exists (select 1 from public.line_history l where l.gear_item_id = p_id) then
      raise exception 'a reel with line history stays a reel' using errcode = '22023';
    end if;
    update public.gear_items g
       set name = p_name, category = p_category, brand = nullif(btrim(p_brand), ''),
           model = nullif(btrim(p_model), ''), series = nullif(btrim(p_series), ''), specs = v_specs,
           purchased_at = p_purchased_at, price_paid = p_price_paid,
           notes = nullif(btrim(p_notes), ''), photo_url = nullif(btrim(p_photo_url), '')
     where g.id = p_id and g.user_id = v_uid
    returning g.id into v_id;
    if v_id is null then
      raise exception 'gear not found' using errcode = 'P0002';
    end if;
  end if;
  return v_id;
end;
$$;

-- Deletes one of my gear items with its upkeep and line history.
create or replace function public.delete_gear_item(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  delete from public.gear_items g where g.id = p_id and g.user_id = (select auth.uid());
  if not found then
    raise exception 'gear not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Adds (p_id null) or edits an upkeep task on one of my gear items.
create or replace function public.save_gear_maintenance(
  p_gear_item_id uuid, p_task text, p_id uuid default null,
  p_interval_days integer default null, p_interval_sessions integer default null,
  p_notes text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if not exists (select 1 from public.gear_items g where g.id = p_gear_item_id and g.user_id = v_uid) then
    raise exception 'gear not found' using errcode = 'P0002';
  end if;
  if (select count(*) from public.gear_maintenance m where m.gear_item_id = p_gear_item_id) >= 50 and p_id is null then
    raise exception 'upkeep limit reached' using errcode = '54000';
  end if;
  if p_id is null then
    insert into public.gear_maintenance (gear_item_id, task, interval_days, interval_sessions, notes)
    values (p_gear_item_id, p_task, p_interval_days, p_interval_sessions, nullif(btrim(p_notes), ''))
    returning id into v_id;
  else
    update public.gear_maintenance m
       set task = p_task, interval_days = p_interval_days, interval_sessions = p_interval_sessions,
           notes = nullif(btrim(p_notes), '')
     where m.id = p_id and m.gear_item_id = p_gear_item_id
    returning m.id into v_id;
    if v_id is null then
      raise exception 'task not found' using errcode = 'P0002';
    end if;
  end if;
  return v_id;
end;
$$;

-- Deletes one of my upkeep tasks.
create or replace function public.delete_gear_maintenance(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  delete from public.gear_maintenance m
   using public.gear_items g
   where m.id = p_id and g.id = m.gear_item_id and g.user_id = (select auth.uid());
  if not found then
    raise exception 'task not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Records new line on one of my reels: closes the current line (replaced on
-- the new spool date, with the sessions it lasted) and starts the new one.
create or replace function public.log_line_change(
  p_gear_item_id uuid, p_line_type text, p_line_brand text default null,
  p_line_strength_lb numeric default null, p_spooled_at date default current_date)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_category text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  select g.category into v_category from public.gear_items g
   where g.id = p_gear_item_id and g.user_id = v_uid
   for update;
  if not found then
    raise exception 'gear not found' using errcode = 'P0002';
  end if;
  if v_category <> 'reel' then
    raise exception 'line is tracked on reels only' using errcode = '22023';
  end if;
  if p_spooled_at is null or p_spooled_at > current_date + 1 then
    raise exception 'invalid spool date' using errcode = '22023';
  end if;
  if exists (select 1 from public.line_history l
              where l.gear_item_id = p_gear_item_id and l.replaced_at is null and l.spooled_at > p_spooled_at) then
    raise exception 'spool date is before the current line' using errcode = '22023';
  end if;
  update public.line_history l
     set replaced_at = p_spooled_at,
         session_count_at_replace = (select count(*)::integer from public.trips t
                                      where t.owner_id = v_uid and t.deleted_at is null
                                        and t.started_at >= l.spooled_at::timestamptz
                                        and t.started_at < p_spooled_at::timestamptz)
   where l.gear_item_id = p_gear_item_id and l.replaced_at is null;
  insert into public.line_history (gear_item_id, line_brand, line_type, line_strength_lb, spooled_at)
  values (p_gear_item_id, nullif(btrim(p_line_brand), ''), p_line_type, p_line_strength_lb, p_spooled_at)
  returning id into v_id;
  return v_id;
end;
$$;

-- Marks one of my upkeep tasks done (now unless a time is given).
create or replace function public.mark_gear_maintenance_done(p_id uuid, p_done_at timestamptz default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_at timestamptz := coalesce(p_done_at, now());
begin
  if (select auth.uid()) is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if v_at > now() + interval '1 day' then
    raise exception 'invalid time' using errcode = '22023';
  end if;
  update public.gear_maintenance m
     set last_done_at = v_at,
         last_done_session_count = (select count(*)::integer from public.trips t
                                     where t.owner_id = (select auth.uid()) and t.deleted_at is null
                                       and t.started_at <= v_at)
    from public.gear_items g
   where m.id = p_id and g.id = m.gear_item_id and g.user_id = (select auth.uid());
  if not found then
    raise exception 'task not found' using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.save_gear_item(text, text, uuid, text, text, text, jsonb, date, numeric, text, text) from public, anon;
revoke all on function public.delete_gear_item(uuid) from public, anon;
revoke all on function public.save_gear_maintenance(uuid, text, uuid, integer, integer, text) from public, anon;
revoke all on function public.delete_gear_maintenance(uuid) from public, anon;
revoke all on function public.my_gear_upkeep() from public, anon;
revoke all on function public.my_gear_summary() from public, anon;
revoke all on function public.log_line_change(uuid, text, text, numeric, date) from public, anon;
revoke all on function public.mark_gear_maintenance_done(uuid, timestamptz) from public, anon;
grant execute on function public.save_gear_item(text, text, uuid, text, text, text, jsonb, date, numeric, text, text) to authenticated;
grant execute on function public.delete_gear_item(uuid) to authenticated;
grant execute on function public.save_gear_maintenance(uuid, text, uuid, integer, integer, text) to authenticated;
grant execute on function public.delete_gear_maintenance(uuid) to authenticated;
grant execute on function public.my_gear_upkeep() to authenticated;
grant execute on function public.my_gear_summary() to authenticated;
grant execute on function public.log_line_change(uuid, text, text, numeric, date) to authenticated;
grant execute on function public.mark_gear_maintenance_done(uuid, timestamptz) to authenticated;

-- My data export (S5-05) now includes gear, upkeep tasks and line history.
create or replace function public.export_my_data()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'format', 'koooi-export-1',
    'exported_at', now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at)
                  from auth.users u where u.id = v_uid),
    'profile', (select to_jsonb(p) - 'version' from public.profiles p where p.id = v_uid),
    'consents', coalesce((select jsonb_agg(to_jsonb(c) - 'user_id' order by c.granted_at)
                            from public.consents c where c.user_id = v_uid), '[]'::jsonb),
    'spots', coalesce((select jsonb_agg(jsonb_build_object(
                         'id', s.id, 'label', s.label, 'notes', s.notes, 'water_type', s.water_type,
                         'lat', extensions.st_y(s.point::extensions.geometry),
                         'lng', extensions.st_x(s.point::extensions.geometry),
                         'created_at', s.created_at, 'updated_at', s.updated_at, 'deleted_at', s.deleted_at)
                         order by s.created_at)
                         from public.private_spots s where s.owner_id = v_uid), '[]'::jsonb),
    'trips', coalesce((select jsonb_agg(to_jsonb(t) - 'owner_id' - 'version' order by t.started_at)
                         from public.trips t where t.owner_id = v_uid), '[]'::jsonb),
    'catches', coalesce((select jsonb_agg((to_jsonb(c) - 'owner_id' - 'version' - 'private_point')
                           || jsonb_build_object(
                                'species_slug', sp.slug,
                                'lat', extensions.st_y(c.private_point::extensions.geometry),
                                'lng', extensions.st_x(c.private_point::extensions.geometry))
                           order by c.caught_at)
                           from public.catches c left join public.species sp on sp.id = c.species_id
                          where c.owner_id = v_uid), '[]'::jsonb),
    'photos', coalesce((select jsonb_agg(jsonb_build_object(
                          'catch_id', m.catch_id, 'object_path', m.object_path, 'mime_type', m.mime_type,
                          'byte_size', m.byte_size, 'upload_state', m.upload_state, 'created_at', m.created_at)
                          order by m.created_at)
                          from public.catch_media m where m.owner_id = v_uid), '[]'::jsonb),
    'share_links', coalesce((select jsonb_agg(jsonb_build_object(
                               'catch_id', s.catch_id, 'created_at', s.created_at, 'revoked_at', s.revoked_at)
                               order by s.created_at)
                               from public.catch_shares s where s.owner_id = v_uid), '[]'::jsonb),
    'species_suggestions', coalesce((select jsonb_agg(to_jsonb(g) - 'owner_id' order by g.created_at)
                                       from public.species_suggestions g where g.owner_id = v_uid), '[]'::jsonb),
    'fish_id_runs', coalesce((select jsonb_agg(jsonb_build_object(
                                'id', r.id, 'catch_id', r.catch_id, 'status', r.status,
                                'candidates', r.candidates, 'created_at', r.created_at)
                                order by r.created_at)
                                from public.identification_runs r where r.owner_id = v_uid), '[]'::jsonb),
    'gear', coalesce((select jsonb_agg((to_jsonb(g) - 'user_id')
                        || jsonb_build_object(
                             'maintenance', coalesce((select jsonb_agg(to_jsonb(m) - 'gear_item_id' order by m.created_at)
                                                        from public.gear_maintenance m where m.gear_item_id = g.id), '[]'::jsonb),
                             'line_history', coalesce((select jsonb_agg(to_jsonb(l) - 'gear_item_id' order by l.spooled_at)
                                                         from public.line_history l where l.gear_item_id = g.id), '[]'::jsonb))
                        order by g.created_at)
                        from public.gear_items g where g.user_id = v_uid), '[]'::jsonb)
  );
end;
$$;
