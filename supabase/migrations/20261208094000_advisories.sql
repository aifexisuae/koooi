-- S5-06 District advisories (FR-04): curators post safety notices (rough
-- sea, fishing ban, flooding) for a district or a whole state, with text in
-- each language. Anyone can read live notices through get_advisories; the
-- tables have no client grants.

create table public.advisories (
  id            uuid primary key default gen_random_uuid(),
  region_id     uuid not null references public.regions (id) on delete restrict,
  severity      text not null check (severity in ('info', 'caution', 'danger')),
  starts_at     timestamptz not null default now(),
  ends_at       timestamptz not null,
  created_by    uuid references auth.users (id) on delete set null,
  created_at    timestamptz not null default now(),
  withdrawn_at  timestamptz,
  check (ends_at > starts_at),
  check (ends_at <= starts_at + interval '31 days')
);

create index advisories_live on public.advisories (region_id, ends_at) where withdrawn_at is null;

create table public.advisory_translations (
  advisory_id  uuid not null references public.advisories (id) on delete cascade,
  locale       text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  title        text not null check (char_length(btrim(title)) between 3 and 120),
  body         text check (body is null or char_length(body) <= 1000),
  primary key (advisory_id, locale)
);

alter table public.advisories enable row level security;
alter table public.advisory_translations enable row level security;
-- No grants: read through get_advisories, written by curator functions.

-- Live notices for a region and every region above it (a Kerala-wide notice
-- shows in Kochi). With no region, every live notice in enabled regions.
-- Text falls back to English, then Malayalam.
create or replace function public.get_advisories(p_locale text default 'ml', p_region_code text default null)
returns table (
  id uuid, region_code text, region_name text, severity text,
  title text, body text, starts_at timestamptz, ends_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  with recursive scope as (
    select r.id, r.parent_id from public.regions r where r.code = p_region_code and r.enabled
    union all
    select p.id, p.parent_id from public.regions p join scope s on p.id = s.parent_id
  )
  select a.id, r.code,
         coalesce(rt.name, ren.name, r.code),
         a.severity,
         coalesce(t.title, en.title, ml.title),
         coalesce(t.body, en.body, ml.body),
         a.starts_at, a.ends_at
    from public.advisories a
    join public.regions r on r.id = a.region_id and r.enabled
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
    left join public.advisory_translations t  on t.advisory_id  = a.id and t.locale  = p_locale
    left join public.advisory_translations en on en.advisory_id = a.id and en.locale = 'en'
    left join public.advisory_translations ml on ml.advisory_id = a.id and ml.locale = 'ml'
   where a.withdrawn_at is null
     and a.starts_at <= now() and a.ends_at > now()
     and (p_region_code is null or a.region_id in (select s.id from scope s))
   order by case a.severity when 'danger' then 0 when 'caution' then 1 else 2 end, a.starts_at desc
   limit 20;
$$;

-- Curator posts a notice. p_texts is {"en": {"title": "...", "body": "..."}, ...};
-- English is required so every language has a fallback.
create or replace function public.admin_post_advisory(
  p_region_code text, p_severity text, p_ends_at timestamptz, p_texts jsonb,
  p_reason text, p_starts_at timestamptz default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('curator', p_reason);
  v_region uuid;
  v_id uuid;
  v_locale text;
begin
  select id into v_region from public.regions where code = p_region_code and enabled;
  if v_region is null then
    raise exception 'region not found' using errcode = 'P0002';
  end if;
  if jsonb_typeof(p_texts -> 'en') is distinct from 'object'
     or coalesce(btrim(p_texts -> 'en' ->> 'title'), '') = '' then
    raise exception 'an English title is required' using errcode = '22023';
  end if;
  insert into public.advisories (region_id, severity, starts_at, ends_at, created_by)
  values (v_region, p_severity, coalesce(p_starts_at, now()), p_ends_at, v_uid)
  returning id into v_id;
  for v_locale in select unnest(array['ml', 'en', 'hi', 'ar']) loop
    if coalesce(btrim(p_texts -> v_locale ->> 'title'), '') <> '' then
      insert into public.advisory_translations (advisory_id, locale, title, body)
      values (v_id, v_locale, btrim(p_texts -> v_locale ->> 'title'),
              nullif(btrim(p_texts -> v_locale ->> 'body'), ''));
    end if;
  end loop;
  perform private.write_audit('advisory.post', 'advisory', v_id::text, p_reason, null,
    jsonb_build_object('region', p_region_code, 'severity', p_severity, 'ends_at', p_ends_at));
  return v_id;
end;
$$;

create or replace function public.admin_withdraw_advisory(p_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  update public.advisories set withdrawn_at = now() where id = p_id and withdrawn_at is null;
  if not found then
    raise exception 'live advisory not found' using errcode = 'P0002';
  end if;
  perform private.write_audit('advisory.withdraw', 'advisory', p_id::text, p_reason, null, null);
end;
$$;

-- Curator list: live and upcoming notices, English text.
create or replace function public.admin_list_advisories(p_reason text default 'review advisories')
returns table (
  id uuid, region_code text, severity text, title text,
  languages text[], starts_at timestamptz, ends_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  return query
    select a.id, r.code, a.severity, en.title,
           (select array_agg(t.locale order by t.locale) from public.advisory_translations t where t.advisory_id = a.id),
           a.starts_at, a.ends_at
      from public.advisories a
      join public.regions r on r.id = a.region_id
      left join public.advisory_translations en on en.advisory_id = a.id and en.locale = 'en'
     where a.withdrawn_at is null and a.ends_at > now()
     order by a.starts_at desc
     limit 100;
end;
$$;

revoke all on function public.get_advisories(text, text) from public;
revoke all on function public.admin_post_advisory(text, text, timestamptz, jsonb, text, timestamptz) from public, anon;
revoke all on function public.admin_withdraw_advisory(uuid, text) from public, anon;
revoke all on function public.admin_list_advisories(text) from public, anon;
grant execute on function public.get_advisories(text, text) to anon, authenticated;
grant execute on function public.admin_post_advisory(text, text, timestamptz, jsonb, text, timestamptz) to authenticated;
grant execute on function public.admin_withdraw_advisory(uuid, text) to authenticated;
grant execute on function public.admin_list_advisories(text) to authenticated;
