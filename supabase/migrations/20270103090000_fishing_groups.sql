-- G1-01 Private fishing groups (group expenses spec v1.1 FR01; phone only).
-- A group is invite only and separate from clubs, which are public and
-- verified. Members are people with an account, or friends added by name who
-- have no account yet and can claim their place later with a personal code.
-- Each member has a name inside the group, so nothing is read from profiles.
--
-- People never vanish from a group: leaving, removal and account deletion
-- keep the member row, because later stages hang expenses on it. When an
-- account is deleted the row becomes a "former member" without a name.
-- A group with people in it always has an admin; once nobody with an account
-- is active it is archived, and once no account is linked at all it is deleted.
--
-- Tables stay closed; everything goes through the functions below.
-- Off until the owner turns on groups.private.
-- Rollback: switch the flag off. No existing table or data is changed.

-- The same helper as in 20270102110000_push_notifications, repeated so that
-- groups can go to a server that does not have push yet.
create or replace function private.flag_enabled(p_key text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select f.enabled from public.feature_flags f where f.key = p_key), false);
$$;

revoke all on function private.flag_enabled(text) from public, anon, authenticated;

insert into public.feature_flags (key, enabled, description) values
  ('groups.private', false, 'Private fishing groups and group trips (phone only)')
on conflict (key) do nothing;

create table public.fishing_groups (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (char_length(btrim(name)) between 2 and 60),
  about             text check (char_length(about) <= 500),
  currency          text not null check (currency ~ '^[A-Z]{3}$'),
  state             text not null default 'active' check (state in ('active', 'archived')),
  moderation_state  text not null default 'visible' check (moderation_state in ('visible', 'removed')),
  created_by        uuid references auth.users (id) on delete set null,
  client_key        uuid not null,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (created_by, client_key)
);

create table public.fishing_group_members (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null references public.fishing_groups (id) on delete cascade,
  user_id     uuid references auth.users (id) on delete set null,
  -- account: linked to a user; named: a friend without an account;
  -- former: the account was deleted.
  kind        text not null check (kind in ('account', 'named', 'former')),
  name        text check (char_length(btrim(name)) between 1 and 60),
  role        text not null default 'member' check (role in ('admin', 'member')),
  state       text not null default 'active' check (state in ('active', 'left', 'removed')),
  joined_at   timestamptz not null default now(),
  ended_at    timestamptz,
  unique (group_id, user_id),
  unique (group_id, id),
  check ((kind = 'account') = (user_id is not null)),
  check ((kind = 'former') = (name is null)),
  check (role = 'member' or (kind = 'account' and state = 'active'))
);

create index fishing_group_members_user on public.fishing_group_members (user_id) where user_id is not null;

create table public.fishing_group_invites (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null references public.fishing_groups (id) on delete cascade,
  -- Set on a personal code: whoever uses it takes this member's place.
  member_id   uuid,
  code_hash   bytea not null unique,
  created_by  uuid references auth.users (id) on delete cascade,
  max_uses    integer not null check (max_uses between 1 and 50),
  uses        integer not null default 0 check (uses between 0 and max_uses),
  expires_at  timestamptz not null default now() + interval '7 days',
  revoked_at  timestamptz,
  created_at  timestamptz not null default now(),
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) on delete cascade
);

create index fishing_group_invites_group on public.fishing_group_invites (group_id);

alter table public.fishing_groups enable row level security;
alter table public.fishing_group_members enable row level security;
alter table public.fishing_group_invites enable row level security;

-- Membership upkeep ------------------------------------------------------------------

-- Deleting an account clears user_id (foreign key); the row then becomes a
-- former member without a name. Any ended membership loses the admin role.
create or replace function private.group_member_before()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.user_id is not null and new.user_id is null then
    new.kind := 'former';
    new.name := null;
    if new.state = 'active' then
      new.state := 'left';
    end if;
  end if;
  if new.state <> 'active' then
    new.role := 'member';
    new.ended_at := coalesce(new.ended_at, now());
  else
    new.ended_at := null;
  end if;
  return new;
end;
$$;

-- Keeps an admin while someone with an account is active (the longest
-- standing member takes over); otherwise archives the group, or deletes it
-- when no account is linked to it any more.
create or replace function private.group_member_after()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_next uuid;
begin
  if old.user_id is not null and new.user_id is null and not exists (
       select 1 from public.fishing_group_members m where m.group_id = new.group_id and m.user_id is not null) then
    delete from public.fishing_groups where id = new.group_id;
    return null;
  end if;
  if exists (select 1 from public.fishing_group_members m where m.group_id = new.group_id and m.role = 'admin') then
    return null;
  end if;
  select m.id into v_next from public.fishing_group_members m
   where m.group_id = new.group_id and m.kind = 'account' and m.state = 'active'
   order by m.joined_at, m.id limit 1;
  if v_next is null then
    update public.fishing_groups set state = 'archived', updated_at = now()
     where id = new.group_id and state = 'active';
  else
    update public.fishing_group_members set role = 'admin' where id = v_next;
  end if;
  return null;
end;
$$;

revoke all on function private.group_member_before() from public, anon, authenticated;
revoke all on function private.group_member_after() from public, anon, authenticated;

create trigger fishing_group_members_before before update on public.fishing_group_members
  for each row execute function private.group_member_before();
create trigger fishing_group_members_after after update on public.fishing_group_members
  for each row when (old.state is distinct from new.state or old.user_id is distinct from new.user_id
                     or old.role is distinct from new.role)
  execute function private.group_member_after();

-- Guards -----------------------------------------------------------------------------

-- The caller's active member row in a group they may use. Locks the group
-- first when p_write, so changes to one group never overlap; p_write also
-- needs the group to be open (not archived).
create or replace function private.require_group(p_group uuid, p_role text, p_write boolean)
returns public.fishing_group_members
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_group public.fishing_groups;
  v_me public.fishing_group_members;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.flag_enabled('groups.private') then
    raise exception 'groups are switched off' using errcode = '55000';
  end if;
  if p_write then
    select * into v_group from public.fishing_groups where id = p_group for update;
  else
    select * into v_group from public.fishing_groups where id = p_group;
  end if;
  select * into v_me from public.fishing_group_members
   where group_id = p_group and user_id = v_uid and state = 'active';
  -- The same answer for a missing group and for somebody else's group.
  if v_group.id is null or v_me.id is null or v_group.moderation_state <> 'visible' then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  if p_role = 'admin' and v_me.role <> 'admin' then
    raise exception 'group admin required' using errcode = '42501';
  end if;
  if p_write and v_group.state <> 'active' then
    raise exception 'group is archived' using errcode = '55000';
  end if;
  return v_me;
end;
$$;

-- A trimmed name inside a group, or an error.
create or replace function private.group_name(p_name text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
begin
  if char_length(btrim(coalesce(p_name, ''))) not between 1 and 60 then
    raise exception 'name must be 1 to 60 characters' using errcode = '22023';
  end if;
  return btrim(p_name);
end;
$$;

create or replace function private.require_group_room(p_group uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select count(*) from public.fishing_group_members m where m.group_id = p_group and m.state = 'active') >= 50 then
    raise exception 'group is full' using errcode = '54000';
  end if;
end;
$$;

create or replace function private.require_group_allowance(p_user uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select count(*) from public.fishing_group_members m
        join public.fishing_groups g on g.id = m.group_id
       where m.user_id = p_user and m.state = 'active' and g.state = 'active') >= 30 then
    raise exception 'too many groups' using errcode = '54000';
  end if;
end;
$$;

revoke all on function private.require_group(uuid, text, boolean) from public, anon, authenticated;
revoke all on function private.group_name(text) from public, anon, authenticated;
revoke all on function private.require_group_room(uuid) from public, anon, authenticated;
revoke all on function private.require_group_allowance(uuid) from public, anon, authenticated;

-- Groups -----------------------------------------------------------------------------

-- Creates a group with the caller as admin. A retry with the same key
-- returns the same group.
create or replace function public.create_fishing_group(
  p_client_key uuid, p_name text, p_currency text, p_my_name text, p_about text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_my_name text := private.group_name(p_my_name);
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.flag_enabled('groups.private') then
    raise exception 'groups are switched off' using errcode = '55000';
  end if;
  if p_client_key is null then
    raise exception 'client key required' using errcode = '22023';
  end if;
  select g.id into v_id from public.fishing_groups g where g.created_by = v_uid and g.client_key = p_client_key;
  if v_id is not null then
    return v_id;
  end if;
  perform private.require_group_allowance(v_uid);
  insert into public.fishing_groups (name, about, currency, created_by, client_key)
  values (btrim(p_name), nullif(btrim(p_about), ''), upper(btrim(p_currency)), v_uid, p_client_key)
  on conflict (created_by, client_key) do nothing
  returning id into v_id;
  if v_id is null then
    return (select g.id from public.fishing_groups g where g.created_by = v_uid and g.client_key = p_client_key);
  end if;
  insert into public.fishing_group_members (group_id, user_id, kind, name, role)
  values (v_id, v_uid, 'account', v_my_name, 'admin');
  return v_id;
end;
$$;

-- Groups I am in. A group removed by a moderator stays listed (without its
-- text) so members know what happened.
create or replace function public.my_fishing_groups()
returns table (id uuid, name text, currency text, state text, role text, members integer)
language sql
stable
security definer
set search_path = ''
as $$
  select g.id, case when g.moderation_state = 'visible' then g.name else '' end, g.currency,
         case when g.moderation_state = 'visible' then g.state else 'removed' end, m.role,
         (select count(*)::int from public.fishing_group_members x where x.group_id = g.id and x.state = 'active')
    from public.fishing_group_members m
    join public.fishing_groups g on g.id = m.group_id
   where m.user_id = (select auth.uid()) and m.state = 'active'
     and private.flag_enabled('groups.private')
   order by (g.state = 'active') desc, lower(g.name), g.id;
$$;

create or replace function public.update_fishing_group(p_group uuid, p_name text, p_currency text, p_about text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_group(p_group, 'admin', true);
  update public.fishing_groups
     set name = btrim(p_name), currency = upper(btrim(p_currency)), about = nullif(btrim(p_about), ''), updated_at = now()
   where id = p_group;
end;
$$;

-- An archived group can be read but not changed until it is opened again.
create or replace function public.set_fishing_group_archived(p_group uuid, p_archived boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_group(p_group, 'admin', false);
  if p_archived is null then
    raise exception 'archived must be true or false' using errcode = '22023';
  end if;
  update public.fishing_groups
     set state = case when p_archived then 'archived' else 'active' end, updated_at = now()
   where id = p_group;
end;
$$;

-- Members ----------------------------------------------------------------------------

-- Any member adds a friend who has no account.
create or replace function public.add_named_group_member(p_group uuid, p_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := private.group_name(p_name);
  v_id uuid;
begin
  perform private.require_group(p_group, 'member', true);
  perform private.require_group_room(p_group);
  if exists (select 1 from public.fishing_group_members m
              where m.group_id = p_group and m.state = 'active' and lower(m.name) = lower(v_name)) then
    raise exception 'name already used in this group' using errcode = '23505';
  end if;
  insert into public.fishing_group_members (group_id, kind, name) values (p_group, 'named', v_name)
  returning id into v_id;
  return v_id;
end;
$$;

-- Everyone renames themselves; admins rename friends added by name.
create or replace function public.rename_group_member(p_group uuid, p_member uuid, p_name text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_group(p_group, 'member', true);
  v_name text := private.group_name(p_name);
begin
  update public.fishing_group_members m set name = v_name
   where m.group_id = p_group and m.id = p_member and m.state = 'active'
     and (m.id = v_me.id or (m.kind = 'named' and v_me.role = 'admin'));
  if not found then
    raise exception 'cannot rename this member' using errcode = '42501';
  end if;
end;
$$;

create or replace function public.set_group_member_role(p_group uuid, p_member uuid, p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_group(p_group, 'admin', true);
  if p_role is null or p_role not in ('admin', 'member') then
    raise exception 'unknown role' using errcode = '22023';
  end if;
  if p_role = 'member' and not exists (
       select 1 from public.fishing_group_members m
        where m.group_id = p_group and m.role = 'admin' and m.id <> p_member) then
    raise exception 'a group needs an admin' using errcode = '23514';
  end if;
  update public.fishing_group_members m set role = p_role
   where m.group_id = p_group and m.id = p_member and m.kind = 'account' and m.state = 'active';
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Admins remove somebody else; their personal codes stop working.
create or replace function public.remove_group_member(p_group uuid, p_member uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_group(p_group, 'admin', true);
begin
  if p_member = v_me.id then
    raise exception 'leave the group instead' using errcode = '22023';
  end if;
  update public.fishing_group_members m set state = 'removed'
   where m.group_id = p_group and m.id = p_member and m.state = 'active';
  if not found then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  update public.fishing_group_invites i set revoked_at = now()
   where i.group_id = p_group and i.revoked_at is null
     and (i.member_id = p_member
          or i.created_by = (select m.user_id from public.fishing_group_members m where m.id = p_member));
end;
$$;

-- Leaving always works, also from an archived or removed group or while
-- groups are switched off.
create or replace function public.leave_fishing_group(p_group uuid)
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
  perform 1 from public.fishing_groups g where g.id = p_group for update;
  update public.fishing_group_members m set state = 'left'
   where m.group_id = p_group and m.user_id = v_uid and m.state = 'active';
  if not found then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  update public.fishing_group_invites set revoked_at = now()
   where group_id = p_group and created_by = v_uid and revoked_at is null;
end;
$$;

-- Invites ----------------------------------------------------------------------------

-- Returns a code once; only its hash is stored. Without p_member any member
-- makes a general code (7 days, up to 50 people), which replaces their
-- earlier one. With p_member an admin makes a single-use code for a friend
-- added by name, or for somebody who left or was removed.
create or replace function public.create_fishing_group_invite(p_group uuid, p_member uuid default null)
returns table (code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_uid uuid := (select auth.uid());
  v_code text := private.human_code(10);
begin
  perform private.require_group(p_group, case when p_member is null then 'member' else 'admin' end, true);
  if p_member is not null and not exists (
       select 1 from public.fishing_group_members m
        where m.group_id = p_group and m.id = p_member
          and ((m.kind = 'named' and m.state = 'active') or (m.kind = 'account' and m.state <> 'active'))) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  update public.fishing_group_invites i set revoked_at = now()
   where i.group_id = p_group and i.revoked_at is null
     and ((p_member is null and i.member_id is null and i.created_by = v_uid) or i.member_id = p_member);
  return query
  insert into public.fishing_group_invites (group_id, member_id, code_hash, created_by, max_uses)
  values (p_group, p_member, private.code_hash(v_code), v_uid, case when p_member is null then 50 else 1 end)
  returning v_code, expires_at;
end;
$$;

-- The usable invite behind a code, or an error that gives nothing away.
-- People who blocked each other cannot bring one another into a group.
create or replace function private.usable_group_invite(p_code text, p_lock boolean)
returns public.fishing_group_invites
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_inv public.fishing_group_invites;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.flag_enabled('groups.private') then
    raise exception 'groups are switched off' using errcode = '55000';
  end if;
  select * into v_inv from public.fishing_group_invites where code_hash = private.code_hash(p_code);
  if p_lock and v_inv.id is not null then
    -- Lock order is always group first, then its rows.
    perform 1 from public.fishing_groups g where g.id = v_inv.group_id for update;
    select * into v_inv from public.fishing_group_invites where id = v_inv.id for update;
  end if;
  if v_inv.id is null or v_inv.revoked_at is not null or v_inv.expires_at <= now() or v_inv.uses >= v_inv.max_uses
     or private.blocked_between(v_uid, v_inv.created_by)
     or not exists (select 1 from public.fishing_groups g
                     where g.id = v_inv.group_id and g.state = 'active' and g.moderation_state = 'visible') then
    raise exception 'invite not valid' using errcode = 'P0002';
  end if;
  return v_inv;
end;
$$;

revoke all on function private.usable_group_invite(text, boolean) from public, anon, authenticated;

-- What a code leads to, before joining: no member names except the place
-- that a personal code is for.
create or replace function public.preview_fishing_group_invite(p_code text)
returns table (group_id uuid, group_name text, members integer, place_name text, already_member boolean)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_inv public.fishing_group_invites := private.usable_group_invite(p_code, false);
begin
  return query
  select g.id, g.name,
         (select count(*)::int from public.fishing_group_members m where m.group_id = g.id and m.state = 'active'),
         (select m.name from public.fishing_group_members m where m.id = v_inv.member_id),
         exists (select 1 from public.fishing_group_members m
                  where m.group_id = g.id and m.user_id = (select auth.uid()) and m.state = 'active')
    from public.fishing_groups g where g.id = v_inv.group_id;
end;
$$;

-- Joins with a code. Somebody who left comes back to their old place with any
-- code; somebody who was removed needs a personal code from an admin.
create or replace function public.join_fishing_group(p_code text, p_my_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_name text := private.group_name(p_my_name);
  v_inv public.fishing_group_invites := private.usable_group_invite(p_code, true);
  v_mine public.fishing_group_members;
  v_place public.fishing_group_members;
begin
  select * into v_mine from public.fishing_group_members where group_id = v_inv.group_id and user_id = v_uid;
  if v_mine.state = 'active' then
    if v_inv.member_id is not null then
      raise exception 'already in this group' using errcode = '23505';
    end if;
    return v_inv.group_id;
  end if;
  perform private.require_group_allowance(v_uid);

  if v_inv.member_id is not null then
    select * into v_place from public.fishing_group_members where id = v_inv.member_id;
    if v_place.kind = 'named' and v_place.state = 'active' then
      -- Claiming a friend's place. An old place of their own would clash.
      if v_mine.id is not null then
        raise exception 'already has a place in this group' using errcode = '23505';
      end if;
      update public.fishing_group_members set user_id = v_uid, kind = 'account', name = v_name where id = v_place.id;
    elsif v_place.user_id = v_uid then
      perform private.require_group_room(v_inv.group_id);
      update public.fishing_group_members set state = 'active', name = v_name, joined_at = now() where id = v_place.id;
    else
      raise exception 'invite not valid' using errcode = 'P0002';
    end if;
  elsif v_mine.state = 'removed' then
    raise exception 'removed from this group' using errcode = '42501';
  else
    perform private.require_group_room(v_inv.group_id);
    if v_mine.id is not null then
      update public.fishing_group_members set state = 'active', name = v_name, joined_at = now() where id = v_mine.id;
    else
      insert into public.fishing_group_members (group_id, user_id, kind, name)
      values (v_inv.group_id, v_uid, 'account', v_name);
    end if;
  end if;
  update public.fishing_group_invites set uses = uses + 1 where id = v_inv.id;
  return v_inv.group_id;
end;
$$;

revoke all on function public.create_fishing_group(uuid, text, text, text, text) from public, anon;
revoke all on function public.my_fishing_groups() from public, anon;
revoke all on function public.update_fishing_group(uuid, text, text, text) from public, anon;
revoke all on function public.set_fishing_group_archived(uuid, boolean) from public, anon;
revoke all on function public.add_named_group_member(uuid, text) from public, anon;
revoke all on function public.rename_group_member(uuid, uuid, text) from public, anon;
revoke all on function public.set_group_member_role(uuid, uuid, text) from public, anon;
revoke all on function public.remove_group_member(uuid, uuid) from public, anon;
revoke all on function public.leave_fishing_group(uuid) from public, anon;
revoke all on function public.create_fishing_group_invite(uuid, uuid) from public, anon;
revoke all on function public.preview_fishing_group_invite(text) from public, anon;
revoke all on function public.join_fishing_group(text, text) from public, anon;
grant execute on function public.create_fishing_group(uuid, text, text, text, text) to authenticated;
grant execute on function public.my_fishing_groups() to authenticated;
grant execute on function public.update_fishing_group(uuid, text, text, text) to authenticated;
grant execute on function public.set_fishing_group_archived(uuid, boolean) to authenticated;
grant execute on function public.add_named_group_member(uuid, text) to authenticated;
grant execute on function public.rename_group_member(uuid, uuid, text) to authenticated;
grant execute on function public.set_group_member_role(uuid, uuid, text) to authenticated;
grant execute on function public.remove_group_member(uuid, uuid) to authenticated;
grant execute on function public.leave_fishing_group(uuid) to authenticated;
grant execute on function public.create_fishing_group_invite(uuid, uuid) to authenticated;
grant execute on function public.preview_fishing_group_invite(text) to authenticated;
grant execute on function public.join_fishing_group(text, text) to authenticated;
