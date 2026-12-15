-- S14-03 Fishing regulations: curator-maintained rules (seasons, size and bag
-- limits, gear rules, licences) for a region, optionally for one species,
-- with title and markdown body in each app language. Anyone reads them
-- through list_regulations while the regulations.public flag is on;
-- signed-in anglers can mark a rule as seen ("Got it").
--
-- Tables take no client grants: reads and writes go through the functions
-- below. Placeholder Kerala rules are seeded by 20261215131000.

insert into public.feature_flags (key, enabled, description) values
  ('regulations.public', false,
   'Show fishing regulations in the apps (turn on once the rules are checked)')
on conflict (key) do nothing;

create table public.fishing_regulations (
  id              uuid primary key default gen_random_uuid(),
  region_id       uuid not null references public.regions (id) on delete restrict,
  -- Null for a rule that covers every species.
  species_id      uuid references public.species (id) on delete set null,
  category        text not null
                  check (category in ('season', 'bag_limit', 'size_limit', 'gear_restriction', 'licence', 'general')),
  title_en        text not null check (char_length(btrim(title_en)) between 3 and 140),
  title_ml        text check (title_ml is null or char_length(title_ml) <= 140),
  title_hi        text check (title_hi is null or char_length(title_hi) <= 140),
  title_ar        text check (title_ar is null or char_length(title_ar) <= 140),
  -- Markdown (paragraphs, **bold**, lists); the apps never render it as HTML.
  body_en         text not null default '' check (char_length(body_en) <= 4000),
  body_ml         text check (body_ml is null or char_length(body_ml) <= 4000),
  body_hi         text check (body_hi is null or char_length(body_hi) <= 4000),
  body_ar         text check (body_ar is null or char_length(body_ar) <= 4000),
  effective_from  date not null,
  effective_until date,
  -- True until a curator has checked the rule against the official source.
  indicative      boolean not null default true,
  created_by      uuid references auth.users (id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check (effective_until is null or effective_until >= effective_from)
);

create index fishing_regulations_region on public.fishing_regulations (region_id, category);

create table public.regulation_acknowledgements (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references auth.users (id) on delete cascade,
  regulation_id   uuid not null references public.fishing_regulations (id) on delete cascade,
  acknowledged_at timestamptz not null default now(),
  unique (user_id, regulation_id)
);

alter table public.fishing_regulations enable row level security;
alter table public.regulation_acknowledgements enable row level security;

-- Owners may read their own acknowledgements; nothing else is granted.
create policy regulation_acknowledgements_owner_read on public.regulation_acknowledgements
  for select to authenticated
  using (user_id = (select auth.uid()));
grant select on public.regulation_acknowledgements to authenticated;

create or replace function private.regulations_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'regulations.public'), false);
$$;

revoke all on function private.regulations_on() from public, anon, authenticated;

-- Rules for a region and every region above it (a Kerala rule shows for
-- Kochi), current and upcoming (ended ones drop off; dates are in the
-- rule's region time zone), in the reader's
-- language with English fallback. `highlight` marks what Today's banner
-- shows: a rule added in the last 14 days, or a dated rule (a season) in
-- force today, that the caller has not marked as seen. Empty while the flag
-- is off.
create or replace function public.list_regulations(
  p_locale text default 'ml', p_region_code text default null, p_category text default null)
returns table (
  id uuid, region_code text, region_name text, species_slug text, species_name text,
  category text, title text, body text, effective_from date, effective_until date,
  indicative boolean, in_force boolean, is_new boolean, acknowledged boolean, highlight boolean)
language sql
stable
security definer
set search_path = ''
as $$
  with recursive scope as (
    select r.id, r.parent_id from public.regions r where r.code = p_region_code and r.enabled
    union all
    select p.id, p.parent_id from public.regions p join scope s on p.id = s.parent_id
  ),
  rows as (
    select g.*, r.code as rcode,
           coalesce(rt.name, ren.name, r.code) as rname,
           sp.slug as sslug,
           coalesce(st.common_name, sen.common_name) as sname,
           (g.effective_from <= (now() at time zone r.time_zone)::date
              and (g.effective_until is null
                   or g.effective_until >= (now() at time zone r.time_zone)::date)) as in_force_now,
           g.created_at > now() - interval '14 days' as new_rule,
           exists (select 1 from public.regulation_acknowledgements a
                    where a.regulation_id = g.id and a.user_id = (select auth.uid())) as seen
      from public.fishing_regulations g
      join public.regions r on r.id = g.region_id and r.enabled
      left join public.region_translations rt  on rt.region_id = r.id and rt.locale = p_locale
      left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
      left join public.species sp on sp.id = g.species_id
      left join public.species_translations st  on st.species_id = sp.id and st.locale = p_locale
      left join public.species_translations sen on sen.species_id = sp.id and sen.locale = 'en'
     where private.regulations_on()
       and (g.effective_until is null or g.effective_until >= (now() at time zone r.time_zone)::date)
       and (p_region_code is null or g.region_id in (select s.id from scope s))
       and (p_category is null or g.category = p_category)
  )
  select x.id, x.rcode, x.rname, x.sslug, x.sname, x.category,
         coalesce(case p_locale when 'ml' then x.title_ml when 'hi' then x.title_hi when 'ar' then x.title_ar end, x.title_en),
         coalesce(case p_locale when 'ml' then x.body_ml when 'hi' then x.body_hi when 'ar' then x.body_ar end, x.body_en),
         x.effective_from, x.effective_until, x.indicative, x.in_force_now, x.new_rule, x.seen,
         not x.seen and (x.new_rule or (x.in_force_now and x.effective_until is not null))
    from rows x
   order by (not x.seen and (x.new_rule or (x.in_force_now and x.effective_until is not null))) desc,
            case x.category when 'season' then 0 when 'gear_restriction' then 1 when 'size_limit' then 2
                            when 'bag_limit' then 3 when 'licence' then 4 else 5 end,
            x.effective_from, x.title_en
   limit 200;
$$;

-- "Got it": marks a rule as seen by the caller. Repeating it changes nothing.
create or replace function public.acknowledge_regulation(p_regulation_id uuid)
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
  if not private.regulations_on() then
    raise exception 'regulations are off' using errcode = '55000';
  end if;
  if not exists (select 1 from public.fishing_regulations g where g.id = p_regulation_id) then
    raise exception 'regulation not found' using errcode = 'P0002';
  end if;
  insert into public.regulation_acknowledgements (user_id, regulation_id)
  values (v_uid, p_regulation_id)
  on conflict (user_id, regulation_id) do nothing;
end;
$$;

-- Curator list: every rule, including ended ones, with all languages.
create or replace function public.admin_list_regulations(p_reason text default 'review regulations')
returns table (
  id uuid, region_code text, species_slug text, category text,
  title_en text, title_ml text, title_hi text, title_ar text,
  body_en text, body_ml text, body_hi text, body_ar text,
  effective_from date, effective_until date, indicative boolean, updated_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  return query
    select g.id, r.code, sp.slug, g.category,
           g.title_en, g.title_ml, g.title_hi, g.title_ar,
           g.body_en, g.body_ml, g.body_hi, g.body_ar,
           g.effective_from, g.effective_until, g.indicative, g.updated_at
      from public.fishing_regulations g
      join public.regions r on r.id = g.region_id
      left join public.species sp on sp.id = g.species_id
     order by g.effective_from desc, g.title_en
     limit 500;
end;
$$;

-- Curator creates (p_id null) or edits a rule. p_texts is
-- {"en": {"title": "...", "body": "..."}, "ml": {...}, ...}; English title
-- required. Audited with the before and after values.
create or replace function public.admin_save_regulation(
  p_region_code text, p_category text, p_effective_from date, p_texts jsonb, p_reason text,
  p_id uuid default null, p_species_slug text default null, p_effective_until date default null,
  p_indicative boolean default true)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('curator', p_reason);
  v_region uuid;
  v_species uuid;
  v_before jsonb;
  v_id uuid;
  t text;
  v_texts jsonb := coalesce(p_texts, '{}'::jsonb);
begin
  select r.id into v_region from public.regions r where r.code = p_region_code and r.enabled;
  if v_region is null then
    raise exception 'region not found' using errcode = 'P0002';
  end if;
  if nullif(btrim(p_species_slug), '') is not null then
    select s.id into v_species from public.species s where s.slug = btrim(p_species_slug);
    if v_species is null then
      raise exception 'species not found' using errcode = 'P0002';
    end if;
  end if;
  if coalesce(btrim(v_texts -> 'en' ->> 'title'), '') = '' then
    raise exception 'an English title is required' using errcode = '22023';
  end if;
  -- Languages other than English are optional; blank means "use English".
  foreach t in array array['en', 'ml', 'hi', 'ar'] loop
    if v_texts ? t and jsonb_typeof(v_texts -> t) <> 'object' then
      raise exception 'texts must be objects' using errcode = '22023';
    end if;
  end loop;

  if p_id is null then
    insert into public.fishing_regulations (
      region_id, species_id, category, title_en, title_ml, title_hi, title_ar,
      body_en, body_ml, body_hi, body_ar, effective_from, effective_until, indicative, created_by)
    values (
      v_region, v_species, p_category,
      btrim(v_texts -> 'en' ->> 'title'),
      nullif(btrim(v_texts -> 'ml' ->> 'title'), ''),
      nullif(btrim(v_texts -> 'hi' ->> 'title'), ''),
      nullif(btrim(v_texts -> 'ar' ->> 'title'), ''),
      coalesce(btrim(v_texts -> 'en' ->> 'body'), ''),
      nullif(btrim(v_texts -> 'ml' ->> 'body'), ''),
      nullif(btrim(v_texts -> 'hi' ->> 'body'), ''),
      nullif(btrim(v_texts -> 'ar' ->> 'body'), ''),
      p_effective_from, p_effective_until, coalesce(p_indicative, true), v_uid)
    returning id into v_id;
    perform private.write_audit('regulation.create', 'fishing_regulation', v_id::text, p_reason, null,
      jsonb_build_object('region', p_region_code, 'category', p_category, 'title', v_texts -> 'en' ->> 'title'));
    return v_id;
  end if;

  select to_jsonb(g) into v_before from public.fishing_regulations g where g.id = p_id for update;
  if v_before is null then
    raise exception 'regulation not found' using errcode = 'P0002';
  end if;
  update public.fishing_regulations g set
    region_id = v_region, species_id = v_species, category = p_category,
    title_en = btrim(v_texts -> 'en' ->> 'title'),
    title_ml = nullif(btrim(v_texts -> 'ml' ->> 'title'), ''),
    title_hi = nullif(btrim(v_texts -> 'hi' ->> 'title'), ''),
    title_ar = nullif(btrim(v_texts -> 'ar' ->> 'title'), ''),
    body_en = coalesce(btrim(v_texts -> 'en' ->> 'body'), ''),
    body_ml = nullif(btrim(v_texts -> 'ml' ->> 'body'), ''),
    body_hi = nullif(btrim(v_texts -> 'hi' ->> 'body'), ''),
    body_ar = nullif(btrim(v_texts -> 'ar' ->> 'body'), ''),
    effective_from = p_effective_from, effective_until = p_effective_until,
    indicative = coalesce(p_indicative, true), updated_at = now()
  where g.id = p_id;
  perform private.write_audit('regulation.update', 'fishing_regulation', p_id::text, p_reason,
    v_before - 'created_by',
    (select to_jsonb(g) - 'created_by' from public.fishing_regulations g where g.id = p_id));
  return p_id;
end;
$$;

create or replace function public.admin_delete_regulation(p_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before jsonb;
begin
  perform private.require_staff('curator', p_reason);
  delete from public.fishing_regulations g where g.id = p_id
  returning to_jsonb(g) - 'created_by' into v_before;
  if v_before is null then
    raise exception 'regulation not found' using errcode = 'P0002';
  end if;
  perform private.write_audit('regulation.delete', 'fishing_regulation', p_id::text, p_reason, v_before, null);
end;
$$;

revoke all on function public.list_regulations(text, text, text) from public;
revoke all on function public.acknowledge_regulation(uuid) from public, anon;
revoke all on function public.admin_list_regulations(text) from public, anon;
revoke all on function public.admin_save_regulation(text, text, date, jsonb, text, uuid, text, date, boolean) from public, anon;
revoke all on function public.admin_delete_regulation(uuid, text) from public, anon;
grant execute on function public.list_regulations(text, text, text) to anon, authenticated;
grant execute on function public.acknowledge_regulation(uuid) to authenticated;
grant execute on function public.admin_list_regulations(text) to authenticated;
grant execute on function public.admin_save_regulation(text, text, date, jsonb, text, uuid, text, date, boolean) to authenticated;
grant execute on function public.admin_delete_regulation(uuid, text) to authenticated;
