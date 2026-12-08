-- S8-02..04 Club events, entries and results (FR-09). Organisers of a
-- verified club write events in ml/en/hi/ar (ml + en to publish) with
-- dates, district, eligible species and water types, scoring (heaviest,
-- longest or count of catches) and an optional sponsor label. Anglers
-- register, then submit their own diary catches. Integrity flags are set
-- on submit (caught outside the window, logged after the event ended, same
-- photo checksum as another entry); organisers review every entry and
-- accept or reject with a reason, never their own. Results are computed
-- from accepted entries only and published as a frozen snapshot. No spot,
-- coordinates or bait are ever exposed. Public reads need clubs.events.

create table public.events (
  id             uuid primary key default gen_random_uuid(),
  club_id        uuid not null references public.clubs (id) on delete cascade,
  state          text not null default 'draft' check (state in ('draft', 'published', 'results', 'cancelled')),
  region_id      uuid not null references public.regions (id) on delete restrict,
  starts_at      timestamptz not null,
  ends_at        timestamptz not null,
  water_types    text[] not null default '{}' check (water_types <@ array['backwater', 'river', 'sea', 'reservoir', 'pond', 'lake', 'canal']),
  species_ids    uuid[] not null default '{}',
  scoring        text not null default 'heaviest' check (scoring in ('heaviest', 'longest', 'count')),
  max_entries    integer not null default 3 check (max_entries between 1 and 20),
  members_only   boolean not null default false,
  sponsored      boolean not null default false,
  sponsor_name   text check (char_length(sponsor_name) <= 80),
  created_by     uuid references auth.users (id) on delete set null,
  published_at   timestamptz,
  results_at     timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  check (ends_at > starts_at),
  check (ends_at <= starts_at + interval '31 days')
);

create index events_club on public.events (club_id, starts_at desc);
create index events_live on public.events (state, starts_at);

create table public.event_translations (
  event_id  uuid not null references public.events (id) on delete cascade,
  locale    text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  title     text not null check (char_length(btrim(title)) between 3 and 100),
  rules     text check (char_length(rules) <= 4000),
  primary key (event_id, locale)
);

create table public.event_registrations (
  event_id       uuid not null references public.events (id) on delete cascade,
  user_id        uuid not null references auth.users (id) on delete cascade,
  registered_at  timestamptz not null default now(),
  primary key (event_id, user_id)
);

create table public.event_entries (
  id                uuid primary key default gen_random_uuid(),
  event_id          uuid not null references public.events (id) on delete cascade,
  user_id           uuid not null references auth.users (id) on delete cascade,
  catch_id          uuid not null references public.catches (id) on delete cascade,
  species_id        uuid references public.species (id) on delete set null,
  weight_g          integer,
  length_mm         integer,
  caught_at         timestamptz not null,
  flag_outside      boolean not null default false,
  flag_late_log     boolean not null default false,
  flag_duplicate    boolean not null default false,
  review_state      text not null default 'pending' check (review_state in ('pending', 'accepted', 'rejected', 'withdrawn')),
  review_reason     text,
  reviewed_by       uuid references auth.users (id) on delete set null,
  reviewed_at       timestamptz,
  submitted_at      timestamptz not null default now(),
  unique (event_id, catch_id)
);

create index event_entries_event on public.event_entries (event_id, review_state);
create index event_entries_user on public.event_entries (user_id, submitted_at desc);

-- Published results: a frozen snapshot of the ranking.
create table public.event_results (
  event_id      uuid not null references public.events (id) on delete cascade,
  rank          integer not null,
  user_id       uuid references auth.users (id) on delete set null,
  display_name  text,
  score         numeric not null,
  catches       integer not null,
  primary key (event_id, rank, user_id)
);

alter table public.events enable row level security;
alter table public.event_translations enable row level security;
alter table public.event_registrations enable row level security;
alter table public.event_entries enable row level security;
alter table public.event_results enable row level security;

-- Entries close 12 hours after the event ends.
create or replace function private.event_submit_deadline(p_ends timestamptz)
returns timestamptz
language sql
immutable
set search_path = ''
as $$ select p_ends + interval '12 hours' $$;

revoke all on function private.event_submit_deadline(timestamptz) from public, anon, authenticated;

-- Create or edit an event (organisers). Texts: {"en": {"title", "rules"}, ...}.
-- Published events can still be edited before they start.
create or replace function public.save_event(
  p_club uuid, p_event uuid, p_texts jsonb, p_region_code text, p_starts_at timestamptz, p_ends_at timestamptz,
  p_water_types text[], p_species_slugs text[], p_scoring text, p_max_entries integer,
  p_members_only boolean, p_sponsor_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_club(p_club, 'organiser');
  v_region uuid;
  v_species uuid[];
  v_id uuid := p_event;
  v_locale text;
  v_text jsonb;
begin
  select r.id into v_region from public.regions r where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023';
  end if;
  select coalesce(array_agg(s.id), '{}') into v_species from public.species s where s.slug = any (coalesce(p_species_slugs, '{}'));
  if cardinality(v_species) <> cardinality(coalesce(p_species_slugs, '{}')) then
    raise exception 'unknown species' using errcode = '22023';
  end if;
  if jsonb_typeof(p_texts) <> 'object' then
    raise exception 'add a title' using errcode = '22023';
  end if;
  if v_id is null then
    insert into public.events (club_id, region_id, starts_at, ends_at, water_types, species_ids, scoring, max_entries,
                               members_only, sponsored, sponsor_name, created_by)
    values (p_club, v_region, p_starts_at, p_ends_at, coalesce(p_water_types, '{}'), v_species,
            coalesce(p_scoring, 'heaviest'), coalesce(p_max_entries, 3), coalesce(p_members_only, false),
            nullif(btrim(p_sponsor_name), '') is not null, nullif(btrim(p_sponsor_name), ''), v_uid)
    returning id into v_id;
  else
    update public.events
       set region_id = v_region, starts_at = p_starts_at, ends_at = p_ends_at,
           water_types = coalesce(p_water_types, '{}'), species_ids = v_species,
           scoring = coalesce(p_scoring, 'heaviest'), max_entries = coalesce(p_max_entries, 3),
           members_only = coalesce(p_members_only, false),
           sponsored = nullif(btrim(p_sponsor_name), '') is not null, sponsor_name = nullif(btrim(p_sponsor_name), ''),
           updated_at = now()
     where id = v_id and club_id = p_club
       and (state = 'draft' or (state = 'published' and starts_at > now()));
    if not found then
      raise exception 'event cannot be edited now' using errcode = '55000';
    end if;
    delete from public.event_translations where event_id = v_id;
  end if;
  for v_locale, v_text in select * from jsonb_each(p_texts) loop
    if coalesce(btrim(v_text ->> 'title'), '') <> '' then
      insert into public.event_translations (event_id, locale, title, rules)
      values (v_id, v_locale, btrim(v_text ->> 'title'), nullif(btrim(v_text ->> 'rules'), ''));
    end if;
  end loop;
  if not exists (select 1 from public.event_translations t where t.event_id = v_id) then
    raise exception 'add a title in at least one language' using errcode = '22023';
  end if;
  return v_id;
end;
$$;

-- Publish (verified club, ml + en titles, not yet ended) or cancel.
create or replace function public.set_event_state(p_event uuid, p_state text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event public.events;
begin
  select * into v_event from public.events where id = p_event for update;
  if v_event.id is null then
    raise exception 'event not found' using errcode = 'P0002';
  end if;
  perform private.require_club(v_event.club_id, 'organiser');
  if p_state = 'published' then
    if v_event.state <> 'draft' then
      raise exception 'only drafts can be published' using errcode = '55000';
    end if;
    if (select c.state from public.clubs c where c.id = v_event.club_id) <> 'verified' then
      raise exception 'club is not verified yet' using errcode = '42501';
    end if;
    if (select count(*) from public.event_translations t where t.event_id = p_event and t.locale in ('ml', 'en')) < 2 then
      raise exception 'add the title in Malayalam and English' using errcode = '23514';
    end if;
    if v_event.ends_at <= now() then
      raise exception 'event has ended' using errcode = '22023';
    end if;
    update public.events set state = 'published', published_at = now(), updated_at = now() where id = p_event;
  elsif p_state = 'cancelled' then
    if v_event.state = 'results' then
      raise exception 'results are already published' using errcode = '55000';
    end if;
    update public.events set state = 'cancelled', updated_at = now() where id = p_event;
  else
    raise exception 'state must be published or cancelled' using errcode = '22023';
  end if;
end;
$$;

-- Events of a club for its organisers, with entry counts.
create or replace function public.club_events(p_club uuid)
returns table (id uuid, state text, title text, texts jsonb, region_code text, starts_at timestamptz, ends_at timestamptz,
               water_types text[], species_slugs text[], scoring text, max_entries integer, members_only boolean,
               sponsor_name text, registrations integer, pending integer, accepted integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_club(p_club, 'organiser');
  return query
  select e.id, e.state,
         coalesce((select t.title from public.event_translations t where t.event_id = e.id and t.locale = 'en'),
                  (select t.title from public.event_translations t where t.event_id = e.id order by t.locale limit 1)),
         (select jsonb_object_agg(t.locale, jsonb_build_object('title', t.title, 'rules', t.rules))
            from public.event_translations t where t.event_id = e.id),
         r.code, e.starts_at, e.ends_at, e.water_types,
         coalesce((select array_agg(s.slug order by s.slug) from public.species s where s.id = any (e.species_ids)), '{}'),
         e.scoring, e.max_entries, e.members_only, e.sponsor_name,
         (select count(*)::int from public.event_registrations g where g.event_id = e.id),
         (select count(*)::int from public.event_entries x where x.event_id = e.id and x.review_state = 'pending'),
         (select count(*)::int from public.event_entries x where x.event_id = e.id and x.review_state = 'accepted')
    from public.events e join public.regions r on r.id = e.region_id
   where e.club_id = p_club
   order by e.starts_at desc
   limit 200;
end;
$$;

-- Public events (flag on, verified club): published, finished or with results.
create or replace function public.list_events(
  p_locale text default 'ml', p_region_code text default null, p_club_slug text default null, p_event_id uuid default null)
returns table (id uuid, club_slug text, club_name text, district_code text, district_name text, title text, rules text,
               text_locale text, starts_at timestamptz, ends_at timestamptz, submit_until timestamptz,
               water_types text[], species_names text[], scoring text, max_entries integer, members_only boolean,
               sponsor_name text, state text, registrations integer, registered boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select e.id, c.slug, c.name, r.code, coalesce(rt.name, ren.name), tx.title, tx.rules, tx.locale,
         e.starts_at, e.ends_at, private.event_submit_deadline(e.ends_at), e.water_types,
         coalesce((select array_agg(coalesce(st.common_name, sen.common_name) order by sen.common_name)
                     from public.species s
                     left join public.species_translations st on st.species_id = s.id and st.locale = p_locale
                     left join public.species_translations sen on sen.species_id = s.id and sen.locale = 'en'
                    where s.id = any (e.species_ids)), '{}'),
         e.scoring, e.max_entries, e.members_only, e.sponsor_name, e.state,
         (select count(*)::int from public.event_registrations g where g.event_id = e.id),
         exists (select 1 from public.event_registrations g where g.event_id = e.id and g.user_id = (select auth.uid()))
    from public.events e
    join public.clubs c on c.id = e.club_id
    join public.regions r on r.id = e.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
    cross join lateral (
      select t.locale, t.title, t.rules from public.event_translations t where t.event_id = e.id
       order by (t.locale = p_locale) desc, (t.locale = 'en') desc, (t.locale = 'ml') desc limit 1) tx
   where private.clubs_on() and c.state = 'verified' and e.state in ('published', 'results')
     and (p_region_code is null or r.code = p_region_code)
     and (p_club_slug is null or c.slug = p_club_slug)
     and (p_event_id is null or e.id = p_event_id)
   order by (e.ends_at < now()), e.starts_at
   limit 200;
$$;

-- Register for a published event (members only when the event says so).
create or replace function public.register_event(p_event uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_event public.events;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select e.* into v_event from public.events e join public.clubs c on c.id = e.club_id
   where e.id = p_event and e.state = 'published' and c.state = 'verified' and private.clubs_on();
  if v_event.id is null or v_event.ends_at <= now() then
    raise exception 'event not open' using errcode = 'P0002';
  end if;
  if v_event.members_only and not exists (
       select 1 from public.club_members m where m.club_id = v_event.club_id and m.user_id = v_uid) then
    raise exception 'club members only' using errcode = '42501';
  end if;
  insert into public.event_registrations (event_id, user_id) values (p_event, v_uid) on conflict do nothing;
end;
$$;

-- Submit one of my diary catches. Eligibility is checked (species, water,
-- entry limit, deadline); integrity issues are flagged for the organiser.
create or replace function public.submit_entry(p_event uuid, p_catch uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_event public.events;
  v_catch public.catches;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select * into v_event from public.events where id = p_event and state = 'published' for update;
  if v_event.id is null or not private.clubs_on() then
    raise exception 'event not open' using errcode = 'P0002';
  end if;
  if now() > private.event_submit_deadline(v_event.ends_at) or now() < v_event.starts_at then
    raise exception 'entries are not open' using errcode = '55000';
  end if;
  if not exists (select 1 from public.event_registrations g where g.event_id = p_event and g.user_id = v_uid) then
    raise exception 'register first' using errcode = '42501';
  end if;
  select * into v_catch from public.catches where id = p_catch and owner_id = v_uid and deleted_at is null;
  if v_catch.id is null then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;
  if cardinality(v_event.species_ids) > 0 and (v_catch.species_id is null or not v_catch.species_id = any (v_event.species_ids)) then
    raise exception 'species not eligible' using errcode = '23514';
  end if;
  if cardinality(v_event.water_types) > 0 and (v_catch.water_type is null or not v_catch.water_type = any (v_event.water_types)) then
    raise exception 'water type not eligible' using errcode = '23514';
  end if;
  if v_event.scoring = 'heaviest' and v_catch.weight_g is null then
    raise exception 'add the weight' using errcode = '23514';
  end if;
  if v_event.scoring = 'longest' and v_catch.length_mm is null then
    raise exception 'add the length' using errcode = '23514';
  end if;
  if (select count(*) from public.event_entries x
       where x.event_id = p_event and x.user_id = v_uid and x.review_state <> 'withdrawn') >= v_event.max_entries then
    raise exception 'entry limit reached' using errcode = '54000';
  end if;
  insert into public.event_entries (event_id, user_id, catch_id, species_id, weight_g, length_mm, caught_at,
                                    flag_outside, flag_late_log, flag_duplicate)
  values (p_event, v_uid, p_catch, v_catch.species_id, v_catch.weight_g, v_catch.length_mm, v_catch.caught_at,
          v_catch.caught_at < v_event.starts_at or v_catch.caught_at > v_event.ends_at,
          v_catch.created_at > v_event.ends_at or v_catch.created_at < v_event.starts_at - interval '1 day',
          exists (
            select 1 from public.catch_media mine
              join public.catch_media other on other.checksum = mine.checksum and other.catch_id <> mine.catch_id
              join public.event_entries x on x.catch_id = other.catch_id and x.event_id = p_event
             where mine.catch_id = p_catch and mine.checksum is not null))
  returning id into v_id;
  -- An earlier entry with the same photo is flagged too.
  update public.event_entries x set flag_duplicate = true
   where x.event_id = p_event and x.id <> v_id and exists (
     select 1 from public.catch_media a join public.catch_media b on b.checksum = a.checksum
      where a.catch_id = x.catch_id and b.catch_id = p_catch and a.checksum is not null);
  return v_id;
end;
$$;

create or replace function public.withdraw_entry(p_entry uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.event_entries set review_state = 'withdrawn'
   where id = p_entry and user_id = (select auth.uid()) and review_state = 'pending';
  if not found then
    raise exception 'entry not found' using errcode = 'P0002';
  end if;
end;
$$;

-- My entries in an event (or all events when null).
create or replace function public.my_entries(p_event uuid default null, p_locale text default 'ml')
returns table (id uuid, event_id uuid, catch_id uuid, species_name text, weight_g integer, length_mm integer,
               caught_at timestamptz, review_state text, review_reason text, submitted_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select x.id, x.event_id, x.catch_id,
         (select coalesce(t.common_name, en.common_name) from public.species s
            left join public.species_translations t on t.species_id = s.id and t.locale = p_locale
            left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
           where s.id = x.species_id),
         x.weight_g, x.length_mm, x.caught_at, x.review_state, x.review_reason, x.submitted_at
    from public.event_entries x
   where x.user_id = (select auth.uid()) and (p_event is null or x.event_id = p_event)
   order by x.submitted_at desc
   limit 200;
$$;

-- Organiser review queue. Entrants by display name only; no spot, point or bait.
create or replace function public.event_review_queue(p_event uuid)
returns table (id uuid, entrant_name text, is_mine boolean, species_name text, weight_g integer, length_mm integer,
               caught_at timestamptz, submitted_at timestamptz, flag_outside boolean, flag_late_log boolean,
               flag_duplicate boolean, photos integer, review_state text, review_reason text)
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
         x.review_state, x.review_reason
    from public.event_entries x left join public.profiles p on p.id = x.user_id
   where x.event_id = p_event and x.review_state <> 'withdrawn'
   order by (x.review_state = 'pending') desc, x.submitted_at;
end;
$$;

-- Accept or reject an entry with a reason. Organisers never review their own.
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
  update public.event_entries
     set review_state = p_state, review_reason = nullif(btrim(p_reason), ''), reviewed_by = v_uid, reviewed_at = now()
   where id = p_entry;
end;
$$;

-- Ranking from accepted entries: best weight, best length or number of
-- catches per angler; ties go to whoever reached it first.
create or replace function private.event_ranking(p_event uuid)
returns table (rank integer, user_id uuid, display_name text, score numeric, catches integer)
language sql
stable
security definer
set search_path = ''
as $$
  with e as (select * from public.events where id = p_event),
  per as (
    select x.user_id,
           case (select scoring from e)
             when 'heaviest' then max(x.weight_g)::numeric
             when 'longest' then max(x.length_mm)::numeric
             else count(*)::numeric end as score,
           count(*)::int as catches,
           min(x.caught_at) as first_at
      from public.event_entries x
     where x.event_id = p_event and x.review_state = 'accepted'
     group by x.user_id)
  select (row_number() over (order by per.score desc, per.first_at))::int, per.user_id,
         case when p.visibility = 'public' then p.display_name end, per.score, per.catches
    from per left join public.profiles p on p.id = per.user_id;
$$;

revoke all on function private.event_ranking(uuid) from public, anon, authenticated;

-- Preview for organisers before publishing (names shown to them).
create or replace function public.event_ranking_preview(p_event uuid)
returns table (rank integer, display_name text, score numeric, catches integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_club((select e.club_id from public.events e where e.id = p_event), 'organiser');
  return query
  select r.rank, coalesce(r.display_name, (select p.display_name from public.profiles p where p.id = r.user_id)), r.score, r.catches
    from private.event_ranking(p_event) r order by r.rank;
end;
$$;

-- Publish results once entries are closed and every entry is reviewed.
create or replace function public.publish_results(p_event uuid)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event public.events;
  v_rows integer;
begin
  select * into v_event from public.events where id = p_event for update;
  if v_event.id is null then
    raise exception 'event not found' using errcode = 'P0002';
  end if;
  perform private.require_club(v_event.club_id, 'organiser');
  if v_event.state <> 'published' then
    raise exception 'event is not open' using errcode = '55000';
  end if;
  if now() <= private.event_submit_deadline(v_event.ends_at) then
    raise exception 'entries are still open' using errcode = '55000';
  end if;
  if exists (select 1 from public.event_entries x where x.event_id = p_event and x.review_state = 'pending') then
    raise exception 'review every entry first' using errcode = '55000';
  end if;
  insert into public.event_results (event_id, rank, user_id, display_name, score, catches)
  select p_event, r.rank, r.user_id, r.display_name, r.score, r.catches from private.event_ranking(p_event) r;
  get diagnostics v_rows = row_count;
  update public.events set state = 'results', results_at = now(), updated_at = now() where id = p_event;
  return v_rows;
end;
$$;

-- Published results (anyone, flag on). Private profiles show no name.
create or replace function public.event_results(p_event uuid)
returns table (rank integer, display_name text, score numeric, catches integer, is_me boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select r.rank, r.display_name, r.score, r.catches, r.user_id = (select auth.uid())
    from public.event_results r
    join public.events e on e.id = r.event_id
    join public.clubs c on c.id = e.club_id
   where r.event_id = p_event and e.state = 'results' and c.state = 'verified' and private.clubs_on()
   order by r.rank;
$$;

revoke all on function public.save_event(uuid, uuid, jsonb, text, timestamptz, timestamptz, text[], text[], text, integer, boolean, text) from public, anon;
revoke all on function public.set_event_state(uuid, text) from public, anon;
revoke all on function public.club_events(uuid) from public, anon;
revoke all on function public.list_events(text, text, text, uuid) from public;
revoke all on function public.register_event(uuid) from public, anon;
revoke all on function public.submit_entry(uuid, uuid) from public, anon;
revoke all on function public.withdraw_entry(uuid) from public, anon;
revoke all on function public.my_entries(uuid, text) from public, anon;
revoke all on function public.event_review_queue(uuid) from public, anon;
revoke all on function public.review_entry(uuid, text, text) from public, anon;
revoke all on function public.event_ranking_preview(uuid) from public, anon;
revoke all on function public.publish_results(uuid) from public, anon;
revoke all on function public.event_results(uuid) from public;
grant execute on function public.save_event(uuid, uuid, jsonb, text, timestamptz, timestamptz, text[], text[], text, integer, boolean, text) to authenticated;
grant execute on function public.set_event_state(uuid, text) to authenticated;
grant execute on function public.club_events(uuid) to authenticated;
grant execute on function public.list_events(text, text, text, uuid) to anon, authenticated;
grant execute on function public.register_event(uuid) to authenticated;
grant execute on function public.submit_entry(uuid, uuid) to authenticated;
grant execute on function public.withdraw_entry(uuid) to authenticated;
grant execute on function public.my_entries(uuid, text) to authenticated;
grant execute on function public.event_review_queue(uuid) to authenticated;
grant execute on function public.review_entry(uuid, text, text) to authenticated;
grant execute on function public.event_ranking_preview(uuid) to authenticated;
grant execute on function public.publish_results(uuid) to authenticated;
grant execute on function public.event_results(uuid) to anon, authenticated;
