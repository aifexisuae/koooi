-- S2-03 Identity (FR-01, FR-15, SEC-01, SEC-03).
-- Profiles, platform roles, role grants and consent records.
-- Access is owner-only or server-only; see supabase/tests/002_identity.test.sql.

-- Profiles ---------------------------------------------------------------------
create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  display_name  text check (display_name is null or char_length(btrim(display_name)) between 1 and 60),
  locale        text not null default 'ml' check (locale in ('ml', 'en', 'hi', 'ar')),
  region_id     uuid,              -- foreign key added with regions (S2-04)
  units         text not null default 'metric' check (units in ('metric', 'imperial')),
  visibility    text not null default 'private' check (visibility in ('public', 'private')),
  version       integer not null default 1,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.profiles is 'One row per auth user. Owner reads and edits own row; public projection comes later with community features.';

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

create trigger profiles_bump_version
  before update on public.profiles
  for each row execute function private.bump_version();

alter table public.profiles enable row level security;

grant select on public.profiles to authenticated;
grant update (display_name, locale, region_id, units, visibility) on public.profiles to authenticated;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Create a profile for every new auth user. Locale and name come from sign-up
-- metadata when valid; Google supplies full_name.
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_locale text := new.raw_user_meta_data ->> 'locale';
  v_name   text := left(btrim(coalesce(
                    new.raw_user_meta_data ->> 'display_name',
                    new.raw_user_meta_data ->> 'full_name',
                    new.raw_user_meta_data ->> 'name')), 60);
begin
  insert into public.profiles (id, locale, display_name)
  values (
    new.id,
    case when v_locale in ('ml', 'en', 'hi', 'ar') then v_locale else 'ml' end,
    nullif(v_name, '')
  );
  return new;
end;
$$;

revoke all on function private.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- Platform roles ---------------------------------------------------------------
create table public.platform_roles (
  key          text primary key check (key ~ '^[a-z_]{3,32}$'),
  description  text not null,
  requires_mfa boolean not null default true,
  created_at   timestamptz not null default now()
);

insert into public.platform_roles (key, description) values
  ('admin',     'Platform administration, configuration and role grants'),
  ('moderator', 'Community moderation and appeals'),
  ('curator',   'Species, places, regions and advisories curation'),
  ('support',   'Support tickets and account requests'),
  ('finance',   'Settlements, payouts and reconciliation');

alter table public.platform_roles enable row level security;
-- No grants: read and managed through server functions only.

create table public.role_grants (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users (id) on delete cascade,
  role          text not null references public.platform_roles (key),
  granted_by    uuid references auth.users (id) on delete set null,
  reason        text not null check (char_length(btrim(reason)) >= 5),
  created_at    timestamptz not null default now(),
  expires_at    timestamptz,
  revoked_at    timestamptz,
  revoked_by    uuid references auth.users (id) on delete set null,
  revoke_reason text,
  check (expires_at is null or expires_at > created_at),
  check ((revoked_at is null) = (revoke_reason is null))
);

-- At most one open grant per user and role.
create unique index role_grants_one_open
  on public.role_grants (user_id, role)
  where revoked_at is null;

create index role_grants_user on public.role_grants (user_id);

alter table public.role_grants enable row level security;
-- No grants: written by grant/revoke functions (S2-05), read by the token hook (S2-06).

-- True when the user holds an open, unexpired grant for the role.
create or replace function private.user_has_role(p_user uuid, p_role text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.role_grants g
     where g.user_id = p_user
       and g.role = p_role
       and g.revoked_at is null
       and (g.expires_at is null or g.expires_at > now())
  );
$$;

revoke all on function private.user_has_role(uuid, text) from public, anon, authenticated;

-- Consents ---------------------------------------------------------------------
create table public.consents (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users (id) on delete cascade,
  consent_type  text not null check (consent_type in ('terms', 'privacy', 'exact_location', 'marketing', 'ai_training')),
  version       text not null check (version ~ '^[A-Za-z0-9._-]{1,32}$'),
  granted_at    timestamptz not null default now(),
  withdrawn_at  timestamptz,
  check (withdrawn_at is null or withdrawn_at >= granted_at)
);

-- One active consent per type; history is kept as withdrawn rows.
create unique index consents_one_active
  on public.consents (user_id, consent_type)
  where withdrawn_at is null;

alter table public.consents enable row level security;

grant select on public.consents to authenticated;

create policy consents_select_own on public.consents
  for select to authenticated
  using (user_id = (select auth.uid()));

-- Record a consent for the signed-in user. A new version replaces the active one.
create or replace function public.record_consent(p_type text, p_version text)
returns public.consents
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.consents;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  select * into v_row
    from public.consents
   where user_id = v_uid and consent_type = p_type and withdrawn_at is null;

  if found and v_row.version = p_version then
    return v_row;  -- idempotent
  end if;

  update public.consents
     set withdrawn_at = now()
   where user_id = v_uid and consent_type = p_type and withdrawn_at is null;

  insert into public.consents (user_id, consent_type, version)
  values (v_uid, p_type, p_version)
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.withdraw_consent(p_type text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  update public.consents
     set withdrawn_at = now()
   where user_id = v_uid and consent_type = p_type and withdrawn_at is null;
end;
$$;

revoke all on function public.record_consent(text, text) from public, anon, authenticated;
revoke all on function public.withdraw_consent(text) from public, anon, authenticated;
grant execute on function public.record_consent(text, text) to authenticated;
grant execute on function public.withdraw_consent(text) to authenticated;
