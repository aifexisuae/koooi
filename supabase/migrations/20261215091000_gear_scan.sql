-- S12-02 AI gear scan: a photo of a reel, rod or its box becomes suggested
-- gear fields (brand, model, series, category, specs) that the angler
-- confirms or edits before saving. Nothing is saved to the gear list here.
--
-- Same safeguards as fish ID (S4-04): before every provider call the server
-- checks the gear.ai_scan flag (off by default, the kill switch), an enabled
-- provider, the caller's daily quota and the provider's daily and monthly
-- budgets. Only the identify-gear Edge Function (service role) starts and
-- finishes runs; owners read their own runs. Photos are not stored.
--
-- Providers: the free built-in stand-in ("mock-gear") and Claude vision
-- ("anthropic-gear"), which is added switched off and without budgets, so
-- it is never called until an admin enables it with budgets (owner approval
-- of the spend).

alter table public.ai_providers drop constraint ai_providers_capability_check;
alter table public.ai_providers add constraint ai_providers_capability_check
  check (capability in ('fish_id', 'gear_scan'));

create table public.gear_scan_runs (
  id             uuid primary key default gen_random_uuid(),
  owner_id       uuid not null references auth.users (id) on delete cascade,
  provider_key   text not null references public.ai_providers (key),
  model_version  text,
  status         text not null default 'running' check (status in ('running', 'succeeded', 'failed')),
  result         jsonb not null default '{}'::jsonb check (jsonb_typeof(result) = 'object'),
  latency_ms     integer,
  cost_minor     integer not null default 0,
  error_code     text check (error_code is null or char_length(error_code) <= 40),
  created_at     timestamptz not null default now(),
  finished_at    timestamptz
);

create index gear_scan_runs_owner on public.gear_scan_runs (owner_id, created_at desc);
create index gear_scan_runs_provider_day on public.gear_scan_runs (provider_key, created_at);

alter table public.gear_scan_runs enable row level security;
grant select on public.gear_scan_runs to authenticated;
create policy gear_scan_runs_owner_select on public.gear_scan_runs
  for select to authenticated using (owner_id = (select auth.uid()));

insert into public.ai_providers (key, capability, display_name, model, enabled, priority, cost_per_call_minor, timeout_ms)
values
  ('mock-gear', 'gear_scan', 'Built-in stand-in (no external call)', 'koooi-mock-gear-1', true, 1000, 0, 15000),
  -- About 3 INR a scan (one photo in, short JSON out); off until approved.
  ('anthropic-gear', 'gear_scan', 'Claude vision', 'claude-opus-5-5', false, 10, 300, 30000)
on conflict (key) do nothing;
insert into public.ai_budgets (provider_key, period, limit_minor) values
  ('mock-gear', 'day', 0), ('mock-gear', 'month', 0)
on conflict do nothing;

insert into public.feature_flags (key, enabled, description) values
  ('gear.ai_scan', false, 'Scan gear with AI (kill switch for every gear scan provider)')
on conflict (key) do nothing;

insert into public.app_config (key, value, value_type, is_public, description) values
  ('ai.gear_scan.daily_quota_per_user', '10', 'integer', true, 'Gear scans per angler per day')
on conflict (key) do nothing;

-- Spend on a provider since a time, across fish ID and gear scans.
create or replace function private.ai_spent(p_provider text, p_since timestamptz)
returns bigint
language sql
stable
set search_path = ''
as $$
  select coalesce((select sum(r.cost_minor) from public.identification_runs r
                    where r.provider_key = p_provider and r.created_at >= p_since), 0)
       + coalesce((select sum(r.cost_minor) from public.gear_scan_runs r
                    where r.provider_key = p_provider and r.created_at >= p_since), 0);
$$;

revoke all on function private.ai_spent(text, timestamptz) from public, anon, authenticated;

-- Starts a scan for the user after every check. Returns the run id and the
-- provider to call; raises with a stable hint when blocked (ai_disabled,
-- quota, budget). Service role only.
create or replace function public.begin_gear_scan(p_user uuid)
returns table (run_id uuid, provider_key text, model text, timeout_ms integer)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider public.ai_providers;
  v_quota integer;
  v_used integer;
  v_day_limit integer;
  v_month_limit integer;
  v_run uuid;
begin
  if p_user is null then
    raise exception 'user required' using errcode = '22023';
  end if;
  if not coalesce((select enabled from public.feature_flags where key = 'gear.ai_scan'), false) then
    raise exception 'gear scan is switched off' using errcode = 'P0001', hint = 'ai_disabled';
  end if;

  -- One check at a time per user, so parallel requests cannot pass the quota.
  perform pg_advisory_xact_lock(hashtextextended('gear_scan:' || p_user::text, 0));
  v_quota := coalesce((select (value #>> '{}')::int from public.app_config where key = 'ai.gear_scan.daily_quota_per_user'), 0);
  select count(*) into v_used from public.gear_scan_runs r
   where r.owner_id = p_user
     and r.created_at >= date_trunc('day', now() at time zone 'Asia/Kolkata') at time zone 'Asia/Kolkata';
  if v_used >= v_quota then
    raise exception 'daily gear scan limit reached' using errcode = 'P0001', hint = 'quota';
  end if;

  for v_provider in
    select * from public.ai_providers p
     where p.capability = 'gear_scan' and p.enabled
     order by p.priority, p.key
  loop
    select b.limit_minor into v_day_limit from public.ai_budgets b where b.provider_key = v_provider.key and b.period = 'day';
    select b.limit_minor into v_month_limit from public.ai_budgets b where b.provider_key = v_provider.key and b.period = 'month';
    -- A paid provider without budgets is never used.
    continue when v_provider.cost_per_call_minor > 0 and (v_day_limit is null or v_month_limit is null);
    continue when v_provider.cost_per_call_minor > 0
      and (private.ai_spent(v_provider.key, now() - interval '1 day') + v_provider.cost_per_call_minor > v_day_limit
           or private.ai_spent(v_provider.key, date_trunc('month', now())) + v_provider.cost_per_call_minor > v_month_limit);

    insert into public.gear_scan_runs (owner_id, provider_key, model_version, cost_minor)
    values (p_user, v_provider.key, v_provider.model, v_provider.cost_per_call_minor)
    returning id into v_run;
    return query select v_run, v_provider.key, v_provider.model, v_provider.timeout_ms;
    return;
  end loop;

  raise exception 'no gear scan provider available within budget' using errcode = 'P0001', hint = 'budget';
end;
$$;

-- Stores the provider's suggestion after cleaning it: known fields only,
-- short text, a known category, confidence 0 to 1, up to 12 specs.
-- Returns the cleaned suggestion. Service role only.
create or replace function public.finish_gear_scan(
  p_run_id uuid, p_status text, p_result jsonb default '{}', p_latency_ms integer default null,
  p_error_code text default null)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_in jsonb := case when jsonb_typeof(p_result) = 'object' then p_result else '{}'::jsonb end;
  v_clean jsonb := '{}'::jsonb;
  v_text text;
  v_conf numeric;
  k text;
begin
  if p_status not in ('succeeded', 'failed') then
    raise exception 'invalid status' using errcode = '22023';
  end if;
  if p_status = 'succeeded' then
    foreach k in array array['name', 'brand', 'model', 'series'] loop
      v_text := nullif(btrim(left(v_in ->> k, 80)), '');
      if jsonb_typeof(v_in -> k) = 'string' and v_text is not null then
        v_clean := v_clean || jsonb_build_object(k, v_text);
      end if;
    end loop;
    if v_in ->> 'category' in ('rod', 'reel', 'lure', 'line', 'hook', 'net', 'boat', 'other') then
      v_clean := v_clean || jsonb_build_object('category', v_in ->> 'category');
    end if;
    if jsonb_typeof(v_in -> 'confidence') = 'number' then
      v_conf := least(greatest((v_in ->> 'confidence')::numeric, 0), 1);
      v_clean := v_clean || jsonb_build_object('confidence', round(v_conf, 2));
    end if;
    v_clean := v_clean || jsonb_build_object('specs',
      coalesce((select jsonb_object_agg(left(btrim(e.key), 40), left(btrim(e.value #>> '{}'), 80))
                  from (select key, value from jsonb_each(case when jsonb_typeof(v_in -> 'specs') = 'object'
                                                               then v_in -> 'specs' else '{}'::jsonb end)
                         where jsonb_typeof(value) in ('string', 'number', 'boolean')
                           and btrim(key) <> '' and btrim(value #>> '{}') <> ''
                         order by key limit 12) e), '{}'::jsonb));
  end if;
  update public.gear_scan_runs
     set status = p_status, result = v_clean, latency_ms = p_latency_ms,
         error_code = left(p_error_code, 40), finished_at = now()
   where id = p_run_id and status = 'running';
  if not found then
    raise exception 'run not found or already finished' using errcode = 'P0002';
  end if;
  return v_clean;
end;
$$;

revoke all on function public.begin_gear_scan(uuid) from public, anon, authenticated;
revoke all on function public.finish_gear_scan(uuid, text, jsonb, integer, text) from public, anon, authenticated;
grant execute on function public.begin_gear_scan(uuid) to service_role;
grant execute on function public.finish_gear_scan(uuid, text, jsonb, integer, text) to service_role;

-- Admin AI usage (FR-22) now counts gear scans too.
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
         (select count(*) from public.identification_runs r where r.provider_key = p.key and r.created_at >= now() - interval '1 day')
           + (select count(*) from public.gear_scan_runs r where r.provider_key = p.key and r.created_at >= now() - interval '1 day'),
         private.ai_spent(p.key, now() - interval '1 day'),
         private.ai_spent(p.key, date_trunc('month', now()))
    from public.ai_providers p
   order by p.priority, p.key;
end;
$$;
