-- S4-04 AI provider registry, usage, budgets and kill switch (FR-05, FR-21, FR-22).
-- Fish ID returns candidates only. Before every provider call the server
-- checks, in order: the feature flag (kill switch), the provider is enabled,
-- the caller's daily quota and the provider's daily and monthly budgets.
-- Only the Edge Function (service role) starts and finishes runs; clients
-- read their own results. The only provider enabled here is the free
-- built-in stand-in ("mock"); paid providers need owner approval.

create table public.ai_providers (
  key                  text primary key check (key ~ '^[a-z][a-z0-9_-]{1,31}$'),
  capability           text not null check (capability in ('fish_id')),
  display_name         text not null,
  model                text not null,
  enabled              boolean not null default false,
  priority             integer not null default 100,
  region_codes         text[] not null default '{}',
  cost_per_call_minor  integer not null default 0 check (cost_per_call_minor >= 0),
  currency             text not null default 'INR' check (currency ~ '^[A-Z]{3}$'),
  timeout_ms           integer not null default 15000 check (timeout_ms between 1000 and 60000),
  updated_at           timestamptz not null default now()
);

create table public.ai_budgets (
  provider_key  text not null references public.ai_providers (key) on delete cascade,
  period        text not null check (period in ('day', 'month')),
  limit_minor   integer not null check (limit_minor >= 0),
  primary key (provider_key, period)
);

create table public.identification_runs (
  id             uuid primary key default gen_random_uuid(),
  owner_id       uuid not null references auth.users (id) on delete cascade,
  catch_id       uuid references public.catches (id) on delete set null,
  provider_key   text not null references public.ai_providers (key),
  model_version  text,
  status         text not null default 'running' check (status in ('running', 'succeeded', 'failed', 'blocked')),
  candidates     jsonb not null default '[]' check (jsonb_typeof(candidates) = 'array'),
  latency_ms     integer,
  cost_minor     integer not null default 0,
  error_code     text,
  created_at     timestamptz not null default now(),
  finished_at    timestamptz
);

create index identification_runs_owner on public.identification_runs (owner_id, created_at desc);
create index identification_runs_provider_day on public.identification_runs (provider_key, created_at);

alter table public.ai_providers enable row level security;
alter table public.ai_budgets enable row level security;
alter table public.identification_runs enable row level security;

grant select on public.identification_runs to authenticated;
create policy identification_runs_owner_select on public.identification_runs
  for select to authenticated using (owner_id = (select auth.uid()));
-- Providers and budgets: admin functions and the service role only.

insert into public.ai_providers (key, capability, display_name, model, enabled, priority, cost_per_call_minor)
values ('mock', 'fish_id', 'Built-in stand-in (no external call)', 'koooi-mock-1', true, 1000, 0);
insert into public.ai_budgets (provider_key, period, limit_minor) values ('mock', 'day', 0), ('mock', 'month', 0);

insert into public.feature_flags (key, enabled, description) values
  ('ai.fish_id', true, 'Fish ID suggestions (kill switch for every provider)')
on conflict (key) do nothing;

insert into public.app_config (key, value, value_type, is_public, description) values
  ('ai.fish_id.daily_quota_per_user', '20', 'integer', true, 'Fish ID requests per angler per day')
on conflict (key) do nothing;

-- Starts a run for the user after every check. Returns the run id and the
-- provider to call; raises with a stable code when blocked. Service role only.
create or replace function public.begin_identification(p_user uuid, p_catch_id uuid default null, p_region_code text default null)
returns table (run_id uuid, provider_key text, model text, timeout_ms integer)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider public.ai_providers;
  v_quota integer;
  v_used integer;
  v_day_spent bigint;
  v_month_spent bigint;
  v_day_limit integer;
  v_month_limit integer;
  v_run uuid;
begin
  if p_user is null then
    raise exception 'user required' using errcode = '22023';
  end if;
  if not coalesce((select enabled from public.feature_flags where key = 'ai.fish_id'), false) then
    raise exception 'fish ID is switched off' using errcode = 'P0001', hint = 'ai_disabled';
  end if;
  if p_catch_id is not null and not exists (select 1 from public.catches c where c.id = p_catch_id and c.owner_id = p_user) then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;

  v_quota := coalesce((select (value #>> '{}')::int from public.app_config where key = 'ai.fish_id.daily_quota_per_user'), 0);
  select count(*) into v_used from public.identification_runs r
   where r.owner_id = p_user and r.created_at >= date_trunc('day', now() at time zone 'Asia/Kolkata') at time zone 'Asia/Kolkata'
     and r.status <> 'blocked';
  if v_used >= v_quota then
    raise exception 'daily fish ID limit reached' using errcode = 'P0001', hint = 'quota';
  end if;

  -- First enabled provider for the region (empty region list = everywhere)
  -- whose budgets still allow one more call.
  for v_provider in
    select * from public.ai_providers p
     where p.capability = 'fish_id' and p.enabled
       and (cardinality(p.region_codes) = 0 or p_region_code = any (p.region_codes))
     order by p.priority, p.key
  loop
    select coalesce(sum(r.cost_minor), 0) into v_day_spent from public.identification_runs r
     where r.provider_key = v_provider.key and r.created_at >= now() - interval '1 day';
    select coalesce(sum(r.cost_minor), 0) into v_month_spent from public.identification_runs r
     where r.provider_key = v_provider.key and r.created_at >= date_trunc('month', now());
    select b.limit_minor into v_day_limit from public.ai_budgets b where b.provider_key = v_provider.key and b.period = 'day';
    select b.limit_minor into v_month_limit from public.ai_budgets b where b.provider_key = v_provider.key and b.period = 'month';
    -- A paid provider without budgets is never used.
    continue when v_provider.cost_per_call_minor > 0 and (v_day_limit is null or v_month_limit is null);
    continue when v_provider.cost_per_call_minor > 0
      and (v_day_spent + v_provider.cost_per_call_minor > v_day_limit
           or v_month_spent + v_provider.cost_per_call_minor > v_month_limit);

    insert into public.identification_runs (owner_id, catch_id, provider_key, model_version, cost_minor)
    values (p_user, p_catch_id, v_provider.key, v_provider.model, v_provider.cost_per_call_minor)
    returning id into v_run;
    return query select v_run, v_provider.key, v_provider.model, v_provider.timeout_ms;
    return;
  end loop;

  raise exception 'no fish ID provider available within budget' using errcode = 'P0001', hint = 'budget';
end;
$$;

-- Stores the provider's candidates (top 5, approved species only). Service role only.
create or replace function public.finish_identification(
  p_run_id uuid, p_status text, p_candidates jsonb default '[]', p_latency_ms integer default null, p_error_code text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clean jsonb;
begin
  if p_status not in ('succeeded', 'failed') then
    raise exception 'invalid status' using errcode = '22023';
  end if;
  select coalesce(jsonb_agg(jsonb_build_object('slug', s.slug, 'confidence', least(greatest(c.confidence, 0), 1))
                            order by c.confidence desc), '[]')
    into v_clean
    from (select x ->> 'slug' as slug, (x ->> 'confidence')::numeric as confidence
            from jsonb_array_elements(coalesce(p_candidates, '[]')) x
           limit 5) c
    join public.species s on s.slug = c.slug and s.review_state = 'approved';
  update public.identification_runs
     set status = p_status, candidates = case when p_status = 'succeeded' then v_clean else '[]' end,
         latency_ms = p_latency_ms, error_code = p_error_code, finished_at = now()
   where id = p_run_id and status = 'running';
  if not found then
    raise exception 'run not found or already finished' using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.begin_identification(uuid, uuid, text) from public, anon, authenticated;
revoke all on function public.finish_identification(uuid, text, jsonb, integer, text) from public, anon, authenticated;
grant execute on function public.begin_identification(uuid, uuid, text) to service_role;
grant execute on function public.finish_identification(uuid, text, jsonb, integer, text) to service_role;

-- The caller's recent runs with localized candidate names.
create or replace function public.my_identification(p_run_id uuid, p_locale text default 'ml')
returns table (status text, slug text, common_name text, malayalam_name text, scientific_name text, confidence numeric)
language sql
stable
security invoker
set search_path = ''
as $$
  select r.status, s.slug, coalesce(t.common_name, en.common_name), ml.common_name, s.scientific_name,
         (c ->> 'confidence')::numeric
    from public.identification_runs r
    left join lateral jsonb_array_elements(r.candidates) c on true
    left join public.species s on s.slug = c ->> 'slug'
    left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
    left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
    left join public.species_translations ml on ml.species_id = s.id and ml.locale = 'ml'
   where r.id = p_run_id and r.owner_id = (select auth.uid())
   order by (c ->> 'confidence')::numeric desc nulls last;
$$;

revoke all on function public.my_identification(uuid, text) from public, anon;
grant execute on function public.my_identification(uuid, text) to authenticated;

-- Admin: switch a provider and set its budgets (MFA, reason, audited).
create or replace function public.set_ai_provider(
  p_key text, p_enabled boolean, p_day_limit_minor integer, p_month_limit_minor integer, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before jsonb;
begin
  perform private.require_admin(p_reason);
  select to_jsonb(p) into v_before from public.ai_providers p where p.key = p_key for update;
  if v_before is null then
    raise exception 'provider not found' using errcode = 'P0002';
  end if;
  update public.ai_providers set enabled = p_enabled, updated_at = now() where key = p_key;
  insert into public.ai_budgets (provider_key, period, limit_minor) values
    (p_key, 'day', p_day_limit_minor), (p_key, 'month', p_month_limit_minor)
  on conflict (provider_key, period) do update set limit_minor = excluded.limit_minor;
  perform private.write_audit('ai_provider.set', 'ai_provider', p_key, p_reason, v_before,
    jsonb_build_object('enabled', p_enabled, 'day_limit_minor', p_day_limit_minor, 'month_limit_minor', p_month_limit_minor));
end;
$$;

-- Admin: providers with spend today and this month (FR-22 cost monitoring).
create or replace function public.ai_provider_usage(p_reason text default 'view AI usage')
returns table (key text, display_name text, enabled boolean, cost_per_call_minor integer,
               day_limit_minor integer, month_limit_minor integer, calls_today bigint,
               spent_today_minor bigint, spent_month_minor bigint)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_admin(p_reason);
  return query
  select p.key, p.display_name, p.enabled, p.cost_per_call_minor,
         (select b.limit_minor from public.ai_budgets b where b.provider_key = p.key and b.period = 'day'),
         (select b.limit_minor from public.ai_budgets b where b.provider_key = p.key and b.period = 'month'),
         (select count(*) from public.identification_runs r where r.provider_key = p.key and r.created_at >= now() - interval '1 day'),
         (select coalesce(sum(r.cost_minor), 0) from public.identification_runs r where r.provider_key = p.key and r.created_at >= now() - interval '1 day'),
         (select coalesce(sum(r.cost_minor), 0) from public.identification_runs r where r.provider_key = p.key and r.created_at >= date_trunc('month', now()))
    from public.ai_providers p
   order by p.priority, p.key;
end;
$$;

revoke all on function public.set_ai_provider(text, boolean, integer, integer, text) from public, anon;
revoke all on function public.ai_provider_usage(text) from public, anon;
grant execute on function public.set_ai_provider(text, boolean, integer, integer, text) to authenticated;
grant execute on function public.ai_provider_usage(text) to authenticated;

-- The Edge Function reads the catalogue with the service role.
grant execute on function public.list_species(text, text, text, text) to service_role;
