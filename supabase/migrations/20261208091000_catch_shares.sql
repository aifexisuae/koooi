-- S5-02 Share cards (FR-07): an angler turns one catch into a public link.
-- The public view carries species, date (day only), size, released and the
-- server-derived district. Never coordinates, spot, notes, bait, trip, time
-- of day or the owner's identity. Links are unguessable tokens, revocable,
-- and only work while the share.public_links flag is on (off by default).
-- Photos join later, once server-side re-encoding exists (doc 02); the
-- original photo is never exposed.

insert into public.feature_flags (key, enabled, description) values
  ('share.public_links', false,
   'Public share links for single catches (species, date, size, district only)')
on conflict (key) do nothing;

create table public.catch_shares (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users (id) on delete cascade,
  catch_id    uuid not null references public.catches (id) on delete cascade,
  token       text not null unique check (token ~ '^[A-Za-z0-9_-]{22}$'),
  created_at  timestamptz not null default now(),
  revoked_at  timestamptz
);

-- One live link per catch; revoked links stay for the audit trail.
create unique index catch_shares_live on public.catch_shares (catch_id) where revoked_at is null;
create index catch_shares_owner on public.catch_shares (owner_id);

alter table public.catch_shares enable row level security;
grant select on public.catch_shares to authenticated;
create policy catch_shares_owner_read on public.catch_shares for select to authenticated
  using (owner_id = (select auth.uid()));
-- No insert/update/delete grants: writes go through the functions below.

create or replace function private.share_links_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'share.public_links'), false);
$$;

revoke all on function private.share_links_on() from public, anon, authenticated;

-- Creates (or returns the existing) public link token for one of my catches.
create or replace function public.share_catch(p_catch_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_token text;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.share_links_on() then
    raise exception 'sharing is not available yet' using errcode = '55000';
  end if;
  if not exists (select 1 from public.catches c
                  where c.id = p_catch_id and c.owner_id = v_uid and c.deleted_at is null) then
    raise exception 'catch not found' using errcode = 'P0002';
  end if;

  select s.token into v_token from public.catch_shares s
   where s.catch_id = p_catch_id and s.revoked_at is null;
  if v_token is null then
    v_token := translate(rtrim(encode(extensions.gen_random_bytes(16), 'base64'), '='), '+/', '-_');
    insert into public.catch_shares (owner_id, catch_id, token) values (v_uid, p_catch_id, v_token);
  end if;
  return v_token;
end;
$$;

-- Stops a link working. Safe to repeat.
create or replace function public.unshare_catch(p_catch_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.catch_shares s set revoked_at = now()
   where s.catch_id = p_catch_id and s.owner_id = (select auth.uid()) and s.revoked_at is null;
$$;

-- Public card for a link. Empty when the link is unknown or revoked, the
-- catch is deleted, or sharing is switched off.
create or replace function public.get_shared_catch(p_token text, p_locale text default 'ml')
returns table (
  species_slug text, common_name text, scientific_name text, local_name text,
  caught_on date, weight_g integer, length_mm integer, released boolean, district text)
language sql
stable
security definer
set search_path = ''
as $$
  select sp.slug,
         coalesce(t.common_name, en.common_name, c.species_note),
         sp.scientific_name,
         ml.common_name,
         (c.caught_at at time zone coalesce(r.time_zone, 'Asia/Kolkata'))::date,
         c.weight_g, c.length_mm, c.released,
         coalesce(rt.name, ren.name)
    from public.catch_shares s
    join public.catches c on c.id = s.catch_id and c.deleted_at is null
    left join public.species sp on sp.id = c.species_id
    left join public.species_translations t  on t.species_id  = sp.id and t.locale  = p_locale
    left join public.species_translations en on en.species_id = sp.id and en.locale = 'en'
    left join public.species_translations ml on ml.species_id = sp.id and ml.locale = 'ml'
    left join public.regions r on r.id = c.public_locality_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale  = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where private.share_links_on()
     and p_token ~ '^[A-Za-z0-9_-]{22}$'
     and s.token = p_token
     and s.revoked_at is null;
$$;

revoke all on function public.share_catch(uuid) from public, anon;
revoke all on function public.unshare_catch(uuid) from public, anon;
revoke all on function public.get_shared_catch(text, text) from public;
grant execute on function public.share_catch(uuid) to authenticated;
grant execute on function public.unshare_catch(uuid) to authenticated;
grant execute on function public.get_shared_catch(text, text) to anon, authenticated;
