-- S2-05 Feature flags, app config, audit log and role administration
-- (FR-20, FR-15, SEC-03, T19, T20, T22).
-- Tables are not readable by clients. Clients read evaluated flags and public
-- config through functions; admins change them through audited functions.

-- Audit log (append-only) ---------------------------------------------------------
create table private.audit_log (
  id           bigint generated always as identity primary key,
  occurred_at  timestamptz not null default now(),
  actor_id     uuid,
  actor_aal    text,
  action       text not null,
  entity_type  text not null,
  entity_id    text,
  reason       text,
  before       jsonb,
  after        jsonb
);

create index audit_log_entity on private.audit_log (entity_type, entity_id, occurred_at desc);
create index audit_log_actor on private.audit_log (actor_id, occurred_at desc);

create or replace function private.audit_log_immutable()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'audit_log is append-only' using errcode = '42501';
end;
$$;

create trigger audit_log_no_update_delete
  before update or delete on private.audit_log
  for each row execute function private.audit_log_immutable();

create trigger audit_log_no_truncate
  before truncate on private.audit_log
  for each statement execute function private.audit_log_immutable();

create or replace function private.write_audit(
  p_action text, p_entity_type text, p_entity_id text, p_reason text,
  p_before jsonb default null, p_after jsonb default null)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into private.audit_log (actor_id, actor_aal, action, entity_type, entity_id, reason, before, after)
  values (auth.uid(), auth.jwt() ->> 'aal', p_action, p_entity_type, p_entity_id, p_reason, p_before, p_after);
$$;

-- Guard for privileged functions: signed in, admin role, MFA (aal2) session,
-- and a reason of at least 5 characters.
create or replace function private.require_admin(p_reason text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null or not private.user_has_role(v_uid, 'admin') then
    raise exception 'admin role required' using errcode = '42501';
  end if;
  if coalesce(auth.jwt() ->> 'aal', '') <> 'aal2' then
    raise exception 'multi-factor session (aal2) required' using errcode = '42501';
  end if;
  if p_reason is null or char_length(btrim(p_reason)) < 5 then
    raise exception 'a reason of at least 5 characters is required' using errcode = '22023';
  end if;
  return v_uid;
end;
$$;

revoke all on function private.audit_log_immutable() from public, anon, authenticated;
revoke all on function private.write_audit(text, text, text, text, jsonb, jsonb) from public, anon, authenticated;
revoke all on function private.require_admin(text) from public, anon, authenticated;

-- Feature flags ------------------------------------------------------------------------
-- rules: {"roles": [..], "regions": [region codes], "min_app_version": "1.2.0", "percentage": 0-100}
create table public.feature_flags (
  key          text primary key check (key ~ '^[a-z][a-z0-9_.]{2,63}$'),
  enabled      boolean not null default false,
  rules        jsonb not null default '{}' check (jsonb_typeof(rules) = 'object'),
  description  text not null,
  updated_at   timestamptz not null default now(),
  updated_by   uuid references auth.users (id) on delete set null
);

alter table public.feature_flags enable row level security;
-- No grants: read through get_flags(), written through set_flag().

-- Compares dotted numeric versions; null when either is malformed.
create or replace function private.version_at_least(p_have text, p_need text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select case
    when p_have ~ '^\d+(\.\d+){0,3}$' and p_need ~ '^\d+(\.\d+){0,3}$'
    then string_to_array(p_have, '.')::int[] >= string_to_array(p_need, '.')::int[]
  end;
$$;

revoke all on function private.version_at_least(text, text) from public, anon, authenticated;

-- Evaluated flags for the caller. Region: the caller's profile region and its
-- ancestors, or p_region_code for guests. Rules themselves are never returned.
create or replace function public.get_flags(p_app_version text default null, p_region_code text default null)
returns table (key text, enabled boolean)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  v_regions text[];
begin
  with recursive chain as (
    select r.id, r.parent_id, r.code
      from public.regions r
     where r.id = (select p.region_id from public.profiles p where p.id = v_uid)
        or (v_uid is null and r.code = p_region_code)
    union all
    select r.id, r.parent_id, r.code
      from public.regions r join chain c on r.id = c.parent_id
  )
  select coalesce(array_agg(code), '{}') into v_regions from chain;

  return query
  select f.key,
         f.enabled
         and (not (f.rules ? 'roles')
              or exists (select 1 from jsonb_array_elements_text(f.rules -> 'roles') role_key
                          where v_uid is not null and private.user_has_role(v_uid, role_key)))
         and (not (f.rules ? 'regions')
              or exists (select 1 from jsonb_array_elements_text(f.rules -> 'regions') rc
                          where rc = any (v_regions)))
         and (not (f.rules ? 'min_app_version')
              or coalesce(private.version_at_least(p_app_version, f.rules ->> 'min_app_version'), false))
         and (not (f.rules ? 'percentage')
              or (v_uid is not null
                  and abs(hashtext(v_uid::text || ':' || f.key)) % 100 < (f.rules ->> 'percentage')::int))
    from public.feature_flags f
   order by f.key;
end;
$$;

revoke all on function public.get_flags(text, text) from public;
grant execute on function public.get_flags(text, text) to anon, authenticated;

create or replace function public.set_flag(p_key text, p_enabled boolean, p_rules jsonb, p_reason text, p_description text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := private.require_admin(p_reason);
  v_before jsonb;
  v_after  jsonb;
begin
  select to_jsonb(f) into v_before from public.feature_flags f where f.key = p_key;

  insert into public.feature_flags as f (key, enabled, rules, description, updated_at, updated_by)
  values (p_key, p_enabled, coalesce(p_rules, '{}'), coalesce(p_description, p_key), now(), v_uid)
  on conflict (key) do update
    set enabled = excluded.enabled,
        rules = excluded.rules,
        description = coalesce(p_description, f.description),
        updated_at = now(),
        updated_by = v_uid
  returning to_jsonb(f) into v_after;

  perform private.write_audit('flag.set', 'feature_flag', p_key, p_reason, v_before, v_after);
end;
$$;

revoke all on function public.set_flag(text, boolean, jsonb, text, text) from public, anon;
grant execute on function public.set_flag(text, boolean, jsonb, text, text) to authenticated;

-- App config -----------------------------------------------------------------------------
create table public.app_config (
  key          text primary key check (key ~ '^[a-z][a-z0-9_.]{2,63}$'),
  value        jsonb not null,
  value_type   text not null check (value_type in ('string', 'integer', 'number', 'boolean', 'json')),
  is_public    boolean not null default false,
  description  text not null,
  updated_at   timestamptz not null default now(),
  updated_by   uuid references auth.users (id) on delete set null,
  check (case value_type
           when 'string'  then jsonb_typeof(value) = 'string'
           when 'integer' then jsonb_typeof(value) = 'number' and (value #>> '{}') ~ '^-?\d+$'
           when 'number'  then jsonb_typeof(value) = 'number'
           when 'boolean' then jsonb_typeof(value) = 'boolean'
           else jsonb_typeof(value) in ('object', 'array')
         end)
);

alter table public.app_config enable row level security;
-- No grants: public keys read through get_config(), written through set_config().

create or replace function public.get_config()
returns table (key text, value jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  select c.key, c.value from public.app_config c where c.is_public order by c.key;
$$;

revoke all on function public.get_config() from public;
grant execute on function public.get_config() to anon, authenticated;

create or replace function public.set_config_value(p_key text, p_value jsonb, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := private.require_admin(p_reason);
  v_before jsonb;
  v_after  jsonb;
begin
  select to_jsonb(c) into v_before from public.app_config c where c.key = p_key;
  if v_before is null then
    raise exception 'unknown config key %', p_key using errcode = '22023';
  end if;

  update public.app_config c
     set value = p_value, updated_at = now(), updated_by = v_uid
   where c.key = p_key
  returning to_jsonb(c) into v_after;

  perform private.write_audit('config.set', 'app_config', p_key, p_reason, v_before, v_after);
end;
$$;

revoke all on function public.set_config_value(text, jsonb, text) from public, anon;
grant execute on function public.set_config_value(text, jsonb, text) to authenticated;

-- Role administration ------------------------------------------------------------------------
create or replace function public.grant_role(p_user uuid, p_role text, p_reason text, p_expires_at timestamptz default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_admin(p_reason);
  v_id  uuid;
begin
  if p_user = v_uid then
    raise exception 'admins cannot grant roles to themselves' using errcode = '42501';
  end if;
  if exists (select 1 from public.role_grants g
              where g.user_id = p_user and g.role = p_role and g.revoked_at is null) then
    raise exception 'user already has an open % grant', p_role using errcode = '23505';
  end if;

  insert into public.role_grants (user_id, role, granted_by, reason, expires_at)
  values (p_user, p_role, v_uid, p_reason, p_expires_at)
  returning id into v_id;

  perform private.write_audit('role.grant', 'role_grant', v_id::text, p_reason, null,
    jsonb_build_object('user_id', p_user, 'role', p_role, 'expires_at', p_expires_at));
  return v_id;
end;
$$;

create or replace function public.revoke_role(p_user uuid, p_role text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_admin(p_reason);
  v_id  uuid;
begin
  update public.role_grants g
     set revoked_at = now(), revoked_by = v_uid, revoke_reason = p_reason
   where g.user_id = p_user and g.role = p_role and g.revoked_at is null
  returning g.id into v_id;

  if v_id is null then
    raise exception 'no open % grant for this user', p_role using errcode = 'P0002';
  end if;

  perform private.write_audit('role.revoke', 'role_grant', v_id::text, p_reason,
    jsonb_build_object('user_id', p_user, 'role', p_role), null);
end;
$$;

revoke all on function public.grant_role(uuid, text, text, timestamptz) from public, anon;
revoke all on function public.revoke_role(uuid, text, text) from public, anon;
grant execute on function public.grant_role(uuid, text, text, timestamptz) to authenticated;
grant execute on function public.revoke_role(uuid, text, text) to authenticated;

-- Defaults ------------------------------------------------------------------------------------
insert into public.feature_flags (key, enabled, description) values
  ('auth.email_otp',  true,  'Sign in with a one-time code sent by email'),
  ('auth.google_web', false, 'Sign in with Google on web (needs a Google OAuth client)')
on conflict (key) do nothing;

insert into public.app_config (key, value, value_type, is_public, description) values
  ('legal.terms_version',            '"2026-12"', 'string',  true, 'Current terms of use version users must accept'),
  ('legal.privacy_version',          '"2026-12"', 'string',  true, 'Current privacy notice version users must accept'),
  ('onboarding.require_adult_confirmation', 'false', 'boolean', true, 'Ask users to confirm they are 18 or older (D-24 pending)'),
  ('app.min_supported_version',      '"0.1.0"',   'string',  true, 'Oldest mobile app version allowed to sign in')
on conflict (key) do nothing;
