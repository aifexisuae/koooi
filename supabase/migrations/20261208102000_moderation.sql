-- S6-04 Moderation (FR-15, FR-19). Moderators (role moderator or admin,
-- with MFA and a reason) work a queue of reported or auto-hidden posts and
-- comments, and remove or restore them. Every decision is recorded and
-- audited. Authors see decisions about their own content and can appeal a
-- removal once; an appeal is decided by a different moderator from the one
-- who removed the item. Tables stay closed; everything goes through the
-- functions below.

create table public.moderation_actions (
  id            uuid primary key default gen_random_uuid(),
  target_kind   text not null check (target_kind in ('post', 'comment')),
  target_id     uuid not null,
  author_id     uuid references auth.users (id) on delete cascade,
  decision      text not null check (decision in ('remove', 'restore')),
  reason        text not null check (char_length(btrim(reason)) >= 5),
  moderator_id  uuid references auth.users (id) on delete set null,
  created_at    timestamptz not null default now()
);

create index moderation_actions_target on public.moderation_actions (target_kind, target_id, created_at desc);
create index moderation_actions_author on public.moderation_actions (author_id, created_at desc);

create table public.appeals (
  id             uuid primary key default gen_random_uuid(),
  action_id      uuid not null unique references public.moderation_actions (id) on delete cascade,
  appellant_id   uuid not null references auth.users (id) on delete cascade,
  body           text not null check (char_length(btrim(body)) between 10 and 1000),
  state          text not null default 'open' check (state in ('open', 'upheld', 'overturned')),
  reviewer_id    uuid references auth.users (id) on delete set null,
  decision_note  text,
  created_at     timestamptz not null default now(),
  decided_at     timestamptz,
  check ((state = 'open') = (decided_at is null))
);

create index appeals_open on public.appeals (created_at) where state = 'open';

alter table public.moderation_actions enable row level security;
alter table public.appeals enable row level security;

-- Sets the moderation state of a post or comment; returns its author.
create or replace function private.set_moderation_state(p_kind text, p_id uuid, p_state text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_author uuid;
begin
  if p_kind = 'post' then
    update public.posts set moderation_state = p_state, updated_at = now()
     where id = p_id and deleted_at is null
    returning author_id into v_author;
  elsif p_kind = 'comment' then
    update public.post_comments set moderation_state = p_state
     where id = p_id and deleted_at is null
    returning author_id into v_author;
  end if;
  if v_author is null then
    raise exception 'not found' using errcode = 'P0002';
  end if;
  return v_author;
end;
$$;

revoke all on function private.set_moderation_state(text, uuid, text) from public, anon, authenticated;

-- Queue: items with open reports, or hidden by reports, oldest first.
-- Moderators see the content and report reasons, never the reporters.
create or replace function public.admin_moderation_queue(p_reason text default 'moderation queue review')
returns table (
  target_kind text, target_id uuid, moderation_state text, body text,
  district_name text, post_id uuid, author_name text, open_reports integer,
  reasons text[], first_reported_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('moderator', p_reason);
  return query
  with open_r as (
    select r.target_kind, r.target_id, count(*)::int as n,
           array_agg(distinct r.reason order by r.reason) as reasons,
           min(r.created_at) as first_at
      from public.reports r
     where r.state = 'open'
     group by r.target_kind, r.target_id
  )
  select 'post'::text, p.id, p.moderation_state, p.body, coalesce(rt.name, rg.code), p.id,
         pr.display_name, coalesce(o.n, 0), coalesce(o.reasons, '{}'), coalesce(o.first_at, p.updated_at)
    from public.posts p
    join public.regions rg on rg.id = p.region_id
    left join public.region_translations rt on rt.region_id = rg.id and rt.locale = 'en'
    left join public.profiles pr on pr.id = p.author_id
    left join open_r o on o.target_kind = 'post' and o.target_id = p.id
   where p.deleted_at is null and (o.n is not null or p.moderation_state = 'hidden')
  union all
  select 'comment'::text, c.id, c.moderation_state, c.body, coalesce(rt.name, rg.code), c.post_id,
         pr.display_name, coalesce(o.n, 0), coalesce(o.reasons, '{}'), coalesce(o.first_at, c.created_at)
    from public.post_comments c
    join public.posts p on p.id = c.post_id
    join public.regions rg on rg.id = p.region_id
    left join public.region_translations rt on rt.region_id = rg.id and rt.locale = 'en'
    left join public.profiles pr on pr.id = c.author_id
    left join open_r o on o.target_kind = 'comment' and o.target_id = c.id
   where c.deleted_at is null and (o.n is not null or c.moderation_state = 'hidden')
   order by 10
   limit 200;
end;
$$;

-- Remove or restore an item. Open reports close as actioned (remove) or
-- dismissed (restore).
create or replace function public.admin_moderate(p_kind text, p_id uuid, p_decision text, p_reason text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('moderator', p_reason);
  v_author uuid;
  v_id uuid;
begin
  if p_decision not in ('remove', 'restore') then
    raise exception 'decision must be remove or restore' using errcode = '22023';
  end if;
  v_author := private.set_moderation_state(p_kind, p_id,
    case p_decision when 'remove' then 'removed' else 'visible' end);
  update public.reports
     set state = case p_decision when 'remove' then 'actioned' else 'dismissed' end,
         resolved_at = now()
   where target_kind = p_kind and target_id = p_id and state = 'open';
  insert into public.moderation_actions (target_kind, target_id, author_id, decision, reason, moderator_id)
  values (p_kind, p_id, v_author, p_decision, btrim(p_reason), v_uid)
  returning id into v_id;
  perform private.write_audit('moderation.' || p_decision, p_kind, p_id::text, p_reason, null,
    jsonb_build_object('action', v_id));
  return v_id;
end;
$$;

-- An author's own removals, with appeal state.
create or replace function public.my_moderation_notices()
returns table (
  action_id uuid, target_kind text, excerpt text, reason text, decided_at timestamptz,
  appeal_state text, can_appeal boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select a.id, a.target_kind,
         left(coalesce(p.body, c.body, ''), 140),
         a.reason, a.created_at, ap.state,
         ap.id is null and a.created_at > now() - interval '30 days'
           and coalesce(p.moderation_state, c.moderation_state) = 'removed'
    from public.moderation_actions a
    left join public.posts p on a.target_kind = 'post' and p.id = a.target_id
    left join public.post_comments c on a.target_kind = 'comment' and c.id = a.target_id
    left join public.appeals ap on ap.action_id = a.id
   where a.author_id = (select auth.uid())
     and a.decision = 'remove'
     and coalesce(p.deleted_at, c.deleted_at) is null
   order by a.created_at desc
   limit 50;
$$;

-- Appeal a removal once, within 30 days.
create or replace function public.appeal_moderation(p_action_id uuid, p_body text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.my_moderation_notices() n
     where n.action_id = p_action_id and n.can_appeal) then
    raise exception 'nothing to appeal' using errcode = 'P0002';
  end if;
  if char_length(btrim(coalesce(p_body, ''))) not between 10 and 1000 then
    raise exception 'appeal must be 10 to 1000 characters' using errcode = '22023';
  end if;
  insert into public.appeals (action_id, appellant_id, body)
  values (p_action_id, v_uid, btrim(p_body))
  returning id into v_id;
  return v_id;
end;
$$;

-- Open appeals. can_decide is false for the moderator who removed the item.
create or replace function public.admin_appeal_queue(p_reason text default 'appeal queue review')
returns table (
  appeal_id uuid, target_kind text, target_id uuid, excerpt text, removal_reason text,
  appeal_body text, appealed_at timestamptz, can_decide boolean)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('moderator', p_reason);
begin
  return query
  select ap.id, a.target_kind, a.target_id,
         left(coalesce(p.body, c.body, ''), 280), a.reason, ap.body, ap.created_at,
         a.moderator_id is distinct from v_uid
    from public.appeals ap
    join public.moderation_actions a on a.id = ap.action_id
    left join public.posts p on a.target_kind = 'post' and p.id = a.target_id
    left join public.post_comments c on a.target_kind = 'comment' and c.id = a.target_id
   where ap.state = 'open'
   order by ap.created_at
   limit 200;
end;
$$;

-- Decide an appeal (a different moderator from the remover). Overturning
-- restores the item.
create or replace function public.admin_decide_appeal(p_appeal_id uuid, p_decision text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('moderator', p_reason);
  v_action public.moderation_actions;
begin
  if p_decision not in ('uphold', 'overturn') then
    raise exception 'decision must be uphold or overturn' using errcode = '22023';
  end if;
  select a.* into v_action
    from public.appeals ap join public.moderation_actions a on a.id = ap.action_id
   where ap.id = p_appeal_id and ap.state = 'open'
   for update of ap;
  if v_action.id is null then
    raise exception 'appeal not found' using errcode = 'P0002';
  end if;
  if v_action.moderator_id = v_uid then
    raise exception 'a different moderator must decide this appeal' using errcode = '42501';
  end if;
  update public.appeals
     set state = case p_decision when 'uphold' then 'upheld' else 'overturned' end,
         reviewer_id = v_uid, decision_note = btrim(p_reason), decided_at = now()
   where id = p_appeal_id;
  if p_decision = 'overturn' then
    perform private.set_moderation_state(v_action.target_kind, v_action.target_id, 'visible');
    insert into public.moderation_actions (target_kind, target_id, author_id, decision, reason, moderator_id)
    values (v_action.target_kind, v_action.target_id, v_action.author_id, 'restore', btrim(p_reason), v_uid);
  end if;
  perform private.write_audit('moderation.appeal_' || p_decision, 'appeal', p_appeal_id::text, p_reason, null,
    jsonb_build_object('action', v_action.id));
end;
$$;

revoke all on function public.admin_moderation_queue(text) from public, anon;
revoke all on function public.admin_moderate(text, uuid, text, text) from public, anon;
revoke all on function public.my_moderation_notices() from public, anon;
revoke all on function public.appeal_moderation(uuid, text) from public, anon;
revoke all on function public.admin_appeal_queue(text) from public, anon;
revoke all on function public.admin_decide_appeal(uuid, text, text) from public, anon;
grant execute on function public.admin_moderation_queue(text) to authenticated;
grant execute on function public.admin_moderate(text, uuid, text, text) to authenticated;
grant execute on function public.my_moderation_notices() to authenticated;
grant execute on function public.appeal_moderation(uuid, text) to authenticated;
grant execute on function public.admin_appeal_queue(text) to authenticated;
grant execute on function public.admin_decide_appeal(uuid, text, text) to authenticated;
