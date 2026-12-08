-- S7-01/S7-02 Shops and shop staff (FR-10). A signed-in member applies to
-- list a shop (pending); platform admins verify, reject or suspend it with
-- MFA and a reason (audited). Staff hold one shop role each: owner, manager
-- or counter. Owners invite staff with single-use hashed codes (no email
-- lookup), and a shop always keeps an owner. Shop A's staff can never read
-- or change shop B. Public shop pages show verified shops only, and only
-- while the shops.offers flag is on. Tables stay closed; everything goes
-- through these functions.

insert into public.feature_flags (key, enabled, description) values
  ('shops.offers', false, 'Shops directory, offers, claims and counter redemption')
on conflict (key) do nothing;

create or replace function private.shops_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = 'shops.offers'), false);
$$;

revoke all on function private.shops_on() from public, anon, authenticated;

create table public.shops (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) between 3 and 60),
  name          text not null check (char_length(btrim(name)) between 2 and 80),
  about         text check (char_length(about) <= 1000),
  region_id     uuid not null references public.regions (id) on delete restrict,
  address       text not null check (char_length(btrim(address)) between 5 and 300),
  phone         text check (phone ~ '^\+?[0-9 ]{6,20}$'),
  hours         text check (char_length(hours) <= 200),
  pickup        boolean not null default true,
  delivery      boolean not null default false,
  evidence_note text check (char_length(evidence_note) <= 1000),
  state         text not null default 'pending' check (state in ('pending', 'verified', 'rejected', 'suspended')),
  state_reason  text,
  created_by    uuid references auth.users (id) on delete set null,
  verified_at   timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index shops_region on public.shops (region_id, state);
create index shops_state on public.shops (state, created_at);

create table public.shop_staff (
  shop_id     uuid not null references public.shops (id) on delete cascade,
  user_id     uuid not null references auth.users (id) on delete cascade,
  role        text not null check (role in ('owner', 'manager', 'counter')),
  added_at    timestamptz not null default now(),
  primary key (shop_id, user_id)
);

create index shop_staff_user on public.shop_staff (user_id);

create table public.shop_invites (
  id          uuid primary key default gen_random_uuid(),
  shop_id     uuid not null references public.shops (id) on delete cascade,
  role        text not null check (role in ('manager', 'counter')),
  code_hash   bytea not null unique,
  created_by  uuid references auth.users (id) on delete set null,
  expires_at  timestamptz not null default now() + interval '7 days',
  used_by     uuid references auth.users (id) on delete set null,
  used_at     timestamptz,
  created_at  timestamptz not null default now()
);

alter table public.shops enable row level security;
alter table public.shop_staff enable row level security;
alter table public.shop_invites enable row level security;

-- Short human codes: 8 characters without look-alikes (0/O, 1/I/L).
create or replace function private.human_code(p_len integer default 8)
returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  v_bytes bytea := extensions.gen_random_bytes(p_len);
  v_out text := '';
begin
  for i in 0 .. p_len - 1 loop
    v_out := v_out || substr(v_alphabet, (get_byte(v_bytes, i) % 31) + 1, 1);
  end loop;
  return v_out;
end;
$$;

create or replace function private.code_hash(p_code text)
returns bytea
language sql
immutable
set search_path = ''
as $$
  select extensions.digest(upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g')), 'sha256');
$$;

revoke all on function private.human_code(integer) from public, anon, authenticated;
revoke all on function private.code_hash(text) from public, anon, authenticated;

-- The caller's role in a shop, or null.
create or replace function private.shop_role(p_shop uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select s.role from public.shop_staff s where s.shop_id = p_shop and s.user_id = auth.uid();
$$;

-- Guard: signed in and holding at least p_min (owner > manager > counter).
create or replace function private.require_shop(p_shop uuid, p_min text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.shop_role(p_shop);
  v_rank int := case v_role when 'owner' then 3 when 'manager' then 2 when 'counter' then 1 else 0 end;
  v_need int := case p_min when 'owner' then 3 when 'manager' then 2 else 1 end;
begin
  if auth.uid() is null or v_rank < v_need then
    raise exception 'shop % role required', p_min using errcode = '42501';
  end if;
  return auth.uid();
end;
$$;

revoke all on function private.shop_role(uuid) from public, anon, authenticated;
revoke all on function private.require_shop(uuid, text) from public, anon, authenticated;

-- Apply to list a shop. The applicant becomes its owner; it stays pending
-- until verified. At most 3 shops per member.
create or replace function public.apply_shop(
  p_name text, p_region_code text, p_address text, p_about text default null,
  p_phone text default null, p_hours text default null, p_pickup boolean default true,
  p_delivery boolean default false, p_evidence_note text default null)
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
  if (select count(*) from public.shop_staff s where s.user_id = v_uid and s.role = 'owner') >= 3 then
    raise exception 'shop limit reached' using errcode = '54000';
  end if;
  select r.id into v_region from public.regions r
   where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023';
  end if;
  v_base := trim(both '-' from regexp_replace(lower(coalesce(p_name, '')), '[^a-z0-9]+', '-', 'g'));
  if char_length(v_base) < 3 then
    v_base := 'shop';
  end if;
  v_base := left(v_base, 50);
  v_slug := v_base;
  while exists (select 1 from public.shops s where s.slug = v_slug) loop
    v_slug := v_base || '-' || lower(private.human_code(4));
  end loop;
  insert into public.shops (slug, name, about, region_id, address, phone, hours, pickup, delivery,
                            evidence_note, created_by)
  values (v_slug, btrim(p_name), nullif(btrim(p_about), ''), v_region, btrim(p_address),
          nullif(btrim(p_phone), ''), nullif(btrim(p_hours), ''), coalesce(p_pickup, true),
          coalesce(p_delivery, false), nullif(btrim(p_evidence_note), ''), v_uid)
  returning id into v_id;
  insert into public.shop_staff (shop_id, user_id, role) values (v_id, v_uid, 'owner');
  return v_id;
end;
$$;

-- Shops I work at, with my role.
create or replace function public.my_shops()
returns table (id uuid, slug text, name text, state text, state_reason text, role text,
               region_code text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select s.id, s.slug, s.name, s.state, s.state_reason, st.role, r.code, s.created_at
    from public.shop_staff st
    join public.shops s on s.id = st.shop_id
    join public.regions r on r.id = s.region_id
   where st.user_id = (select auth.uid())
   order by s.created_at;
$$;

-- Full shop details for its staff.
create or replace function public.shop_details(p_shop uuid)
returns table (id uuid, slug text, name text, about text, region_code text, address text, phone text,
               hours text, pickup boolean, delivery boolean, state text, state_reason text, role text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'counter');
  return query
  select s.id, s.slug, s.name, s.about, r.code, s.address, s.phone, s.hours, s.pickup, s.delivery,
         s.state, s.state_reason, private.shop_role(p_shop)
    from public.shops s
    join public.regions r on r.id = s.region_id
   where s.id = p_shop;
end;
$$;

-- Owners and managers edit the profile. The name and district are what was
-- verified, so changing either sends a verified shop back to review.
create or replace function public.update_shop(
  p_shop uuid, p_name text, p_region_code text, p_address text, p_about text,
  p_phone text, p_hours text, p_pickup boolean, p_delivery boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_region uuid;
  v_old public.shops;
begin
  perform private.require_shop(p_shop, 'manager');
  select r.id into v_region from public.regions r
   where r.code = p_region_code and r.level = 'district' and r.enabled;
  if v_region is null then
    raise exception 'choose a district' using errcode = '22023';
  end if;
  select * into v_old from public.shops where id = p_shop for update;
  if v_old.state = 'suspended' then
    raise exception 'shop is suspended' using errcode = '42501';
  end if;
  update public.shops
     set name = btrim(p_name), region_id = v_region, address = btrim(p_address),
         about = nullif(btrim(p_about), ''), phone = nullif(btrim(p_phone), ''),
         hours = nullif(btrim(p_hours), ''), pickup = coalesce(p_pickup, true),
         delivery = coalesce(p_delivery, false), updated_at = now(),
         state = case when v_old.state = 'verified'
                       and (btrim(p_name) <> v_old.name or v_region <> v_old.region_id)
                      then 'pending' else v_old.state end
   where id = p_shop;
end;
$$;

-- Staff list: display names only, never emails.
create or replace function public.shop_staff_list(p_shop uuid)
returns table (user_id uuid, display_name text, role text, added_at timestamptz, is_me boolean)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'manager');
  return query
  select st.user_id, p.display_name, st.role, st.added_at, st.user_id = auth.uid()
    from public.shop_staff st
    left join public.profiles p on p.id = st.user_id
   where st.shop_id = p_shop
   order by case st.role when 'owner' then 1 when 'manager' then 2 else 3 end, st.added_at;
end;
$$;

-- Owners invite managers or counter staff. The code is shown once.
create or replace function public.create_shop_invite(p_shop uuid, p_role text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_shop(p_shop, 'owner');
  v_code text := private.human_code(8);
begin
  if p_role not in ('manager', 'counter') then
    raise exception 'role must be manager or counter' using errcode = '22023';
  end if;
  if (select count(*) from public.shop_invites i
       where i.shop_id = p_shop and i.used_at is null and i.expires_at > now()) >= 10 then
    raise exception 'too many open invites' using errcode = '54000';
  end if;
  insert into public.shop_invites (shop_id, role, code_hash, created_by)
  values (p_shop, p_role, private.code_hash(v_code), v_uid);
  return v_code;
end;
$$;

-- Join a shop with an invite code (single use, 7 days).
create or replace function public.accept_shop_invite(p_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_inv public.shop_invites;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  update public.shop_invites
     set used_by = v_uid, used_at = now()
   where code_hash = private.code_hash(p_code) and used_at is null and expires_at > now()
  returning * into v_inv;
  if v_inv.id is null then
    raise exception 'invite not valid' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.shop_staff s where s.shop_id = v_inv.shop_id and s.user_id = v_uid) then
    raise exception 'already staff here' using errcode = '23505';
  end if;
  insert into public.shop_staff (shop_id, user_id, role) values (v_inv.shop_id, v_uid, v_inv.role);
  return v_inv.shop_id;
end;
$$;

-- Owners change roles or remove staff; anyone can leave. A shop always
-- keeps at least one owner.
create or replace function public.set_shop_staff(p_shop uuid, p_user uuid, p_role text)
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
    perform private.require_shop(p_shop, 'owner');
  end if;
  if p_role is not null and p_role not in ('owner', 'manager', 'counter') then
    raise exception 'unknown role' using errcode = '22023';
  end if;
  select role into v_cur from public.shop_staff where shop_id = p_shop and user_id = p_user for update;
  if v_cur is null then
    raise exception 'not staff here' using errcode = 'P0002';
  end if;
  if v_cur = 'owner' and coalesce(p_role, '') <> 'owner'
     and (select count(*) from public.shop_staff where shop_id = p_shop and role = 'owner') = 1 then
    raise exception 'a shop needs an owner' using errcode = '23514';
  end if;
  if p_role is null then
    delete from public.shop_staff where shop_id = p_shop and user_id = p_user;
  else
    update public.shop_staff set role = p_role where shop_id = p_shop and user_id = p_user;
  end if;
end;
$$;

-- Public directory: verified shops while the flag is on.
create or replace function public.list_shops(p_locale text default 'ml', p_region_code text default null)
returns table (slug text, name text, about text, district_code text, district_name text,
               address text, hours text, pickup boolean, delivery boolean, live_offers integer)
language sql
stable
security definer
set search_path = ''
as $$
  select s.slug, s.name, s.about, r.code, coalesce(rt.name, ren.name), s.address, s.hours,
         s.pickup, s.delivery, 0
    from public.shops s
    join public.regions r on r.id = s.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where private.shops_on() and s.state = 'verified'
     and (p_region_code is null or r.code = p_region_code)
   order by s.name
   limit 200;
$$;

create or replace function public.get_shop(p_slug text, p_locale text default 'ml')
returns table (slug text, name text, about text, district_code text, district_name text,
               address text, phone text, hours text, pickup boolean, delivery boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select s.slug, s.name, s.about, r.code, coalesce(rt.name, ren.name), s.address, s.phone, s.hours,
         s.pickup, s.delivery
    from public.shops s
    join public.regions r on r.id = s.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where private.shops_on() and s.state = 'verified' and s.slug = p_slug;
$$;

-- Admin verification queue and decisions (admin role, MFA, reason, audit).
create or replace function public.admin_shop_queue(p_state text default 'pending', p_reason text default 'shop verification review')
returns table (id uuid, slug text, name text, region_code text, address text, phone text,
               evidence_note text, state text, owner_name text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select s.id, s.slug, s.name, r.code, s.address, s.phone, s.evidence_note, s.state,
         (select p.display_name from public.shop_staff st join public.profiles p on p.id = st.user_id
           where st.shop_id = s.id and st.role = 'owner' order by st.added_at limit 1),
         s.created_at
    from public.shops s
    join public.regions r on r.id = s.region_id
   where p_state is null or s.state = p_state
   order by s.created_at
   limit 200;
end;
$$;

create or replace function public.admin_set_shop_state(p_shop uuid, p_state text, p_reason text)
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
  select state into v_before from public.shops where id = p_shop for update;
  if v_before is null then
    raise exception 'shop not found' using errcode = 'P0002';
  end if;
  update public.shops
     set state = p_state, state_reason = btrim(p_reason), updated_at = now(),
         verified_at = case when p_state = 'verified' then now() else verified_at end
   where id = p_shop;
  perform private.write_audit('shop.' || p_state, 'shop', p_shop::text, p_reason,
    jsonb_build_object('state', v_before), jsonb_build_object('state', p_state));
end;
$$;

revoke all on function public.apply_shop(text, text, text, text, text, text, boolean, boolean, text) from public, anon;
revoke all on function public.my_shops() from public, anon;
revoke all on function public.shop_details(uuid) from public, anon;
revoke all on function public.update_shop(uuid, text, text, text, text, text, text, boolean, boolean) from public, anon;
revoke all on function public.shop_staff_list(uuid) from public, anon;
revoke all on function public.create_shop_invite(uuid, text) from public, anon;
revoke all on function public.accept_shop_invite(text) from public, anon;
revoke all on function public.set_shop_staff(uuid, uuid, text) from public, anon;
revoke all on function public.list_shops(text, text) from public;
revoke all on function public.get_shop(text, text) from public;
revoke all on function public.admin_shop_queue(text, text) from public, anon;
revoke all on function public.admin_set_shop_state(uuid, text, text) from public, anon;
grant execute on function public.apply_shop(text, text, text, text, text, text, boolean, boolean, text) to authenticated;
grant execute on function public.my_shops() to authenticated;
grant execute on function public.shop_details(uuid) to authenticated;
grant execute on function public.update_shop(uuid, text, text, text, text, text, text, boolean, boolean) to authenticated;
grant execute on function public.shop_staff_list(uuid) to authenticated;
grant execute on function public.create_shop_invite(uuid, text) to authenticated;
grant execute on function public.accept_shop_invite(text) to authenticated;
grant execute on function public.set_shop_staff(uuid, uuid, text) to authenticated;
grant execute on function public.list_shops(text, text) to anon, authenticated;
grant execute on function public.get_shop(text, text) to anon, authenticated;
grant execute on function public.admin_shop_queue(text, text) to authenticated;
grant execute on function public.admin_set_shop_state(uuid, text, text) to authenticated;
