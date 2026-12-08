-- S8-01 Clubs (FR-09). A member applies to register a club (pending);
-- platform admins verify, reject or suspend it with MFA and a reason
-- (audited). Roles per club: owner > organiser > member. Owners invite
-- organisers with single-use hashed codes; anglers join verified clubs
-- themselves. A club always keeps an owner. Public club pages show
-- verified clubs only while the clubs.events flag is on. Tables closed.

insert into public.feature_flags (key, enabled, description) values
  ('clubs.events', false, 'Clubs directory, events, entries and results')
on conflict (key) do nothing;

create or replace function private.clubs_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'clubs.events'), false);
$$;

revoke all on function private.clubs_on() from public, anon, authenticated;

create table public.clubs (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) between 3 and 60),
  name          text not null check (char_length(btrim(name)) between 2 and 80),
  about         text check (char_length(about) <= 1000),
  region_id     uuid not null references public.regions (id) on delete restrict,
  contact       text check (char_length(contact) <= 200),
  evidence_note text check (char_length(evidence_note) <= 1000),
  state         text not null default 'pending' check (state in ('pending', 'verified', 'rejected', 'suspended')),
  state_reason  text,
  created_by    uuid references auth.users (id) on delete set null,
  verified_at   timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index clubs_region on public.clubs (region_id, state);

create table public.club_members (
  club_id    uuid not null references public.clubs (id) on delete cascade,
  user_id    uuid not null references auth.users (id) on delete cascade,
  role       text not null check (role in ('owner', 'organiser', 'member')),
  joined_at  timestamptz not null default now(),
  primary key (club_id, user_id)
);

create index club_members_user on public.club_members (user_id);

create table public.club_invites (
  id          uuid primary key default gen_random_uuid(),
  club_id     uuid not null references public.clubs (id) on delete cascade,
  code_hash   bytea not null unique,
  created_by  uuid references auth.users (id) on delete set null,
  expires_at  timestamptz not null default now() + interval '7 days',
  used_by     uuid references auth.users (id) on delete set null,
  used_at     timestamptz,
  created_at  timestamptz not null default now()
);

alter table public.clubs enable row level security;
alter table public.club_members enable row level security;
alter table public.club_invites enable row level security;

create or replace function private.club_role(p_club uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select m.role from public.club_members m where m.club_id = p_club and m.user_id = auth.uid();
$$;

-- Guard: signed in and holding at least p_min (owner > organiser > member).
create or replace function private.require_club(p_club uuid, p_min text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_rank int := case private.club_role(p_club) when 'owner' then 3 when 'organiser' then 2 when 'member' then 1 else 0 end;
  v_need int := case p_min when 'owner' then 3 when 'organiser' then 2 else 1 end;
begin
  if auth.uid() is null or v_rank < v_need then
    raise exception 'club % role required', p_min using errcode = '42501';
  end if;
  return auth.uid();
end;
$$;

revoke all on function private.club_role(uuid) from public, anon, authenticated;
revoke all on function private.require_club(uuid, text) from public, anon, authenticated;

create or replace function public.apply_club(
  p_name text, p_region_code text, p_about text default null, p_contact text default null,
  p_evidence_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_region uuid;
  v_base text;
  v_slug text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if (select count(*) from public.club_members m where m.user_id = v_uid and m.role = 'owner') >= 3 then
    raise exception 'club limit reached' using errcode = '54000';
  end if;
  select r.id into v_region from public.regions r
   where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023';
  end if;
  v_base := left(trim(both '-' from regexp_replace(lower(coalesce(p_name, '')), '[^a-z0-9]+', '-', 'g')), 50);
  if char_length(v_base) < 3 then
    v_base := 'club';
  end if;
  v_slug := v_base;
  while exists (select 1 from public.clubs c where c.slug = v_slug) loop
    v_slug := v_base || '-' || lower(private.human_code(4));
  end loop;
  insert into public.clubs (slug, name, about, region_id, contact, evidence_note, created_by)
  values (v_slug, btrim(p_name), nullif(btrim(p_about), ''), v_region, nullif(btrim(p_contact), ''),
          nullif(btrim(p_evidence_note), ''), v_uid)
  returning id into v_id;
  insert into public.club_members (club_id, user_id, role) values (v_id, v_uid, 'owner');
  return v_id;
end;
$$;

create or replace function public.my_clubs()
returns table (id uuid, slug text, name text, state text, state_reason text, role text, region_code text)
language sql
stable
security definer
set search_path = ''
as $$
  select c.id, c.slug, c.name, c.state, c.state_reason, m.role, r.code
    from public.club_members m
    join public.clubs c on c.id = m.club_id
    join public.regions r on r.id = c.region_id
   where m.user_id = (select auth.uid())
   order by m.joined_at;
$$;

create or replace function public.club_details(p_club uuid)
returns table (id uuid, slug text, name text, about text, region_code text, contact text,
               state text, state_reason text, role text, members integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_club(p_club, 'organiser');
  return query
  select c.id, c.slug, c.name, c.about, r.code, c.contact, c.state, c.state_reason, private.club_role(p_club),
         (select count(*)::int from public.club_members m where m.club_id = c.id)
    from public.clubs c join public.regions r on r.id = c.region_id
   where c.id = p_club;
end;
$$;

-- Name or district changes send a verified club back to review.
create or replace function public.update_club(p_club uuid, p_name text, p_region_code text, p_about text, p_contact text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_region uuid;
  v_old public.clubs;
begin
  perform private.require_club(p_club, 'owner');
  select r.id into v_region from public.regions r where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023';
  end if;
  select * into v_old from public.clubs where id = p_club for update;
  if v_old.state = 'suspended' then
    raise exception 'club is suspended' using errcode = '42501';
  end if;
  update public.clubs
     set name = btrim(p_name), region_id = v_region, about = nullif(btrim(p_about), ''),
         contact = nullif(btrim(p_contact), ''), updated_at = now(),
         state = case when v_old.state = 'verified' and (btrim(p_name) <> v_old.name or v_region <> v_old.region_id)
                      then 'pending' else v_old.state end
   where id = p_club;
end;
$$;

-- Organisers and owners see the member list (display names only).
create or replace function public.club_member_list(p_club uuid)
returns table (user_id uuid, display_name text, role text, joined_at timestamptz, is_me boolean)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_club(p_club, 'organiser');
  return query
  select m.user_id, p.display_name, m.role, m.joined_at, m.user_id = auth.uid()
    from public.club_members m left join public.profiles p on p.id = m.user_id
   where m.club_id = p_club
   order by case m.role when 'owner' then 1 when 'organiser' then 2 else 3 end, m.joined_at
   limit 1000;
end;
$$;

-- Owners invite organisers; the code is shown once.
create or replace function public.create_club_invite(p_club uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_club(p_club, 'owner');
  v_code text := private.human_code(8);
begin
  if (select count(*) from public.club_invites i
       where i.club_id = p_club and i.used_at is null and i.expires_at > now()) >= 10 then
    raise exception 'too many open invites' using errcode = '54000';
  end if;
  insert into public.club_invites (club_id, code_hash, created_by) values (p_club, private.code_hash(v_code), v_uid);
  return v_code;
end;
$$;

create or replace function public.accept_club_invite(p_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_inv public.club_invites;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  update public.club_invites set used_by = v_uid, used_at = now()
   where code_hash = private.code_hash(p_code) and used_at is null and expires_at > now()
  returning * into v_inv;
  if v_inv.id is null then
    raise exception 'invite not valid' using errcode = 'P0002';
  end if;
  insert into public.club_members (club_id, user_id, role) values (v_inv.club_id, v_uid, 'organiser')
  on conflict (club_id, user_id) do update set role = 'organiser' where public.club_members.role = 'member';
  return v_inv.club_id;
end;
$$;

-- Anglers join a verified club (flag on) as members.
create or replace function public.join_club(p_slug text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_club uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select c.id into v_club from public.clubs c where c.slug = p_slug and c.state = 'verified' and private.clubs_on();
  if v_club is null then
    raise exception 'club not found' using errcode = 'P0002';
  end if;
  insert into public.club_members (club_id, user_id, role) values (v_club, v_uid, 'member')
  on conflict (club_id, user_id) do nothing;
  return v_club;
end;
$$;

-- Owners change roles or remove members; anyone can leave (p_role null on
-- themselves). A club always keeps an owner.
create or replace function public.set_club_member(p_club uuid, p_user uuid, p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_cur text;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not (p_user = v_uid and p_role is null) then
    perform private.require_club(p_club, 'owner');
  end if;
  if p_role is not null and p_role not in ('owner', 'organiser', 'member') then
    raise exception 'unknown role' using errcode = '22023';
  end if;
  select role into v_cur from public.club_members where club_id = p_club and user_id = p_user for update;
  if v_cur is null then
    raise exception 'not a member' using errcode = 'P0002';
  end if;
  if v_cur = 'owner' and coalesce(p_role, '') <> 'owner'
     and (select count(*) from public.club_members where club_id = p_club and role = 'owner') = 1 then
    raise exception 'a club needs an owner' using errcode = '23514';
  end if;
  if p_role is null then
    delete from public.club_members where club_id = p_club and user_id = p_user;
  else
    update public.club_members set role = p_role where club_id = p_club and user_id = p_user;
  end if;
end;
$$;

create or replace function public.list_clubs(p_locale text default 'ml', p_region_code text default null)
returns table (slug text, name text, about text, district_code text, district_name text, members integer, is_member boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select c.slug, c.name, c.about, r.code, coalesce(rt.name, ren.name),
         (select count(*)::int from public.club_members m where m.club_id = c.id),
         exists (select 1 from public.club_members m where m.club_id = c.id and m.user_id = (select auth.uid()))
    from public.clubs c
    join public.regions r on r.id = c.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where private.clubs_on() and c.state = 'verified'
     and (p_region_code is null or r.code = p_region_code)
   order by c.name
   limit 200;
$$;

create or replace function public.admin_club_queue(p_state text default 'pending', p_reason text default 'club verification review')
returns table (id uuid, slug text, name text, region_code text, contact text, evidence_note text, state text,
               owner_name text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select c.id, c.slug, c.name, r.code, c.contact, c.evidence_note, c.state,
         (select p.display_name from public.club_members m join public.profiles p on p.id = m.user_id
           where m.club_id = c.id and m.role = 'owner' order by m.joined_at limit 1),
         c.created_at
    from public.clubs c join public.regions r on r.id = c.region_id
   where p_state is null or c.state = p_state
   order by c.created_at
   limit 200;
end;
$$;

create or replace function public.admin_set_club_state(p_club uuid, p_state text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before text;
begin
  perform private.require_staff('admin', p_reason);
  if p_state not in ('verified', 'rejected', 'suspended') then
    raise exception 'state must be verified, rejected or suspended' using errcode = '22023';
  end if;
  select state into v_before from public.clubs where id = p_club for update;
  if v_before is null then
    raise exception 'club not found' using errcode = 'P0002';
  end if;
  update public.clubs
     set state = p_state, state_reason = btrim(p_reason), updated_at = now(),
         verified_at = case when p_state = 'verified' then now() else verified_at end
   where id = p_club;
  perform private.write_audit('club.' || p_state, 'club', p_club::text, p_reason,
    jsonb_build_object('state', v_before), jsonb_build_object('state', p_state));
end;
$$;

revoke all on function public.apply_club(text, text, text, text, text) from public, anon;
revoke all on function public.my_clubs() from public, anon;
revoke all on function public.club_details(uuid) from public, anon;
revoke all on function public.update_club(uuid, text, text, text, text) from public, anon;
revoke all on function public.club_member_list(uuid) from public, anon;
revoke all on function public.create_club_invite(uuid) from public, anon;
revoke all on function public.accept_club_invite(text) from public, anon;
revoke all on function public.join_club(text) from public, anon;
revoke all on function public.set_club_member(uuid, uuid, text) from public, anon;
revoke all on function public.list_clubs(text, text) from public;
revoke all on function public.admin_club_queue(text, text) from public, anon;
revoke all on function public.admin_set_club_state(uuid, text, text) from public, anon;
grant execute on function public.apply_club(text, text, text, text, text) to authenticated;
grant execute on function public.my_clubs() to authenticated;
grant execute on function public.club_details(uuid) to authenticated;
grant execute on function public.update_club(uuid, text, text, text, text) to authenticated;
grant execute on function public.club_member_list(uuid) to authenticated;
grant execute on function public.create_club_invite(uuid) to authenticated;
grant execute on function public.accept_club_invite(text) to authenticated;
grant execute on function public.join_club(text) to authenticated;
grant execute on function public.set_club_member(uuid, uuid, text) to authenticated;
grant execute on function public.list_clubs(text, text) to anon, authenticated;
grant execute on function public.admin_club_queue(text, text) to authenticated;
grant execute on function public.admin_set_club_state(uuid, text, text) to authenticated;
