-- S6-07 Support tickets (FR-19). Members open a ticket with a category,
-- subject and message, follow the thread and reply; support staff (role
-- support or admin, with MFA and a reason) work a queue and answer. A staff
-- answer notifies the member in the inbox (category support, always on).
-- Staff never see a member's email or location here, only their display
-- name. Tables stay closed.

create table public.tickets (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  category    text not null check (category in ('account', 'app_problem', 'safety', 'privacy', 'other')),
  subject     text not null check (char_length(btrim(subject)) between 3 and 120),
  state       text not null default 'open' check (state in ('open', 'answered', 'closed')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index tickets_user on public.tickets (user_id, updated_at desc);
create index tickets_queue on public.tickets (state, updated_at);

create table public.ticket_messages (
  id          uuid primary key default gen_random_uuid(),
  ticket_id   uuid not null references public.tickets (id) on delete cascade,
  author_id   uuid references auth.users (id) on delete set null,
  from_staff  boolean not null default false,
  body        text not null check (char_length(btrim(body)) between 2 and 4000),
  created_at  timestamptz not null default now()
);

create index ticket_messages_ticket on public.ticket_messages (ticket_id, created_at);

alter table public.tickets enable row level security;
alter table public.ticket_messages enable row level security;

-- Support answers reach the inbox; this category cannot be switched off.
alter table public.notifications drop constraint notifications_category_check;
alter table public.notifications add constraint notifications_category_check
  check (category in ('social', 'moderation', 'support'));
alter table public.notifications drop constraint notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('comment', 'like', 'follow', 'removed', 'appeal_upheld', 'appeal_overturned', 'ticket_reply'));
alter table public.notifications add column ticket_id uuid references public.tickets (id) on delete cascade;

create or replace function public.open_ticket(p_category text, p_subject text, p_body text)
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
  if (select count(*) from public.tickets t where t.user_id = v_uid and t.created_at > now() - interval '1 day') >= 5 then
    raise exception 'too many tickets today' using errcode = '54000';
  end if;
  insert into public.tickets (user_id, category, subject)
  values (v_uid, p_category, btrim(p_subject))
  returning id into v_id;
  insert into public.ticket_messages (ticket_id, author_id, body)
  values (v_id, v_uid, btrim(p_body));
  return v_id;
end;
$$;

create or replace function public.my_tickets()
returns table (id uuid, category text, subject text, state text, created_at timestamptz, updated_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select t.id, t.category, t.subject, t.state, t.created_at, t.updated_at
    from public.tickets t
   where t.user_id = (select auth.uid())
   order by t.updated_at desc
   limit 100;
$$;

-- The thread of one of my tickets. Staff names are never shown.
create or replace function public.my_ticket_messages(p_ticket_id uuid)
returns table (id uuid, from_staff boolean, body text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select m.id, m.from_staff, m.body, m.created_at
    from public.ticket_messages m
    join public.tickets t on t.id = m.ticket_id
   where t.id = p_ticket_id and t.user_id = (select auth.uid())
   order by m.created_at;
$$;

-- Reply to my ticket (reopens it), or close it.
create or replace function public.reply_ticket(p_ticket_id uuid, p_body text)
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
  update public.tickets set state = 'open', updated_at = now()
   where id = p_ticket_id and user_id = v_uid;
  if not found then
    raise exception 'ticket not found' using errcode = 'P0002';
  end if;
  insert into public.ticket_messages (ticket_id, author_id, body)
  values (p_ticket_id, v_uid, btrim(p_body));
end;
$$;

create or replace function public.close_ticket(p_ticket_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.tickets set state = 'closed', updated_at = now()
   where id = p_ticket_id and user_id = (select auth.uid());
  if not found then
    raise exception 'ticket not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Staff queue: open tickets first, oldest first.
create or replace function public.admin_ticket_queue(p_state text default 'open', p_reason text default 'support queue review')
returns table (id uuid, category text, subject text, state text, member_name text,
               messages integer, created_at timestamptz, updated_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('support', p_reason);
  return query
  select t.id, t.category, t.subject, t.state, pr.display_name,
         (select count(*)::int from public.ticket_messages m where m.ticket_id = t.id),
         t.created_at, t.updated_at
    from public.tickets t
    left join public.profiles pr on pr.id = t.user_id
   where p_state is null or t.state = p_state
   order by t.updated_at
   limit 200;
end;
$$;

create or replace function public.admin_ticket_messages(p_ticket_id uuid, p_reason text default 'support thread review')
returns table (id uuid, from_staff boolean, body text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('support', p_reason);
  return query
  select m.id, m.from_staff, m.body, m.created_at
    from public.ticket_messages m
   where m.ticket_id = p_ticket_id
   order by m.created_at;
end;
$$;

-- Answer (state answered, member notified) or close a ticket. Audited.
create or replace function public.admin_answer_ticket(p_ticket_id uuid, p_body text, p_close boolean, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('support', p_reason);
  v_member uuid;
begin
  update public.tickets
     set state = case when p_close then 'closed' else 'answered' end, updated_at = now()
   where id = p_ticket_id
  returning user_id into v_member;
  if v_member is null then
    raise exception 'ticket not found' using errcode = 'P0002';
  end if;
  if coalesce(btrim(p_body), '') <> '' then
    insert into public.ticket_messages (ticket_id, author_id, from_staff, body)
    values (p_ticket_id, v_uid, true, btrim(p_body));
    insert into public.notifications (user_id, category, kind, ticket_id)
    values (v_member, 'support', 'ticket_reply', p_ticket_id);
  end if;
  perform private.write_audit(case when p_close then 'ticket.close' else 'ticket.answer' end,
    'ticket', p_ticket_id::text, p_reason, null, null);
end;
$$;

-- The inbox now also returns the ticket a support answer belongs to.
drop function public.my_notifications(integer);
create function public.my_notifications(p_limit integer default 50)
returns table (id uuid, category text, kind text, post_id uuid, ticket_id uuid, count integer,
               created_at timestamptz, read boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select n.id, n.category, n.kind, n.post_id, n.ticket_id, n.count, n.created_at, n.read_at is not null
    from public.notifications n
   where n.user_id = (select auth.uid())
   order by n.created_at desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100);
$$;

revoke all on function public.my_notifications(integer) from public, anon;
revoke all on function public.open_ticket(text, text, text) from public, anon;
revoke all on function public.my_tickets() from public, anon;
revoke all on function public.my_ticket_messages(uuid) from public, anon;
revoke all on function public.reply_ticket(uuid, text) from public, anon;
revoke all on function public.close_ticket(uuid) from public, anon;
revoke all on function public.admin_ticket_queue(text, text) from public, anon;
revoke all on function public.admin_ticket_messages(uuid, text) from public, anon;
revoke all on function public.admin_answer_ticket(uuid, text, boolean, text) from public, anon;
grant execute on function public.my_notifications(integer) to authenticated;
grant execute on function public.open_ticket(text, text, text) to authenticated;
grant execute on function public.my_tickets() to authenticated;
grant execute on function public.my_ticket_messages(uuid) to authenticated;
grant execute on function public.reply_ticket(uuid, text) to authenticated;
grant execute on function public.close_ticket(uuid) to authenticated;
grant execute on function public.admin_ticket_queue(text, text) to authenticated;
grant execute on function public.admin_ticket_messages(uuid, text) to authenticated;
grant execute on function public.admin_answer_ticket(uuid, text, boolean, text) to authenticated;
