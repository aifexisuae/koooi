-- G3-01 Closing expenses and recording payments (group expenses spec v1.1
-- section 4; phone only).
-- The organiser or an admin closes a ledger once every challenge is settled.
-- Closing keeps the fewest-payments plan as it is at that moment; expenses can
-- no longer change. People pay each other outside Koooi and record it here,
-- all at once or in parts.
-- * Only the person who receives the money confirms it (owner decision). When
--   that person has no account (a friend added by name, a former member), the
--   organiser or an admin does, and not the payer if somebody else can.
-- * Only confirmed payments change a balance. A confirmed payment can be
--   reversed with a reason; nothing is erased.
-- * Reopening needs a reason. Confirmed payments stay and count in the next plan.
-- * Somebody who left or was removed still sees their own part of a ledger,
--   and can pay and confirm.
-- Tables stay closed; everything goes through the functions below, and only
-- while groups.expenses is on. No money moves through Koooi.
-- Recreated with payments added: ledger_balances, get_group_ledger,
-- my_group_balances. Rollback: switch groups.expenses off.

create table public.group_settlements (
  id             uuid primary key default gen_random_uuid(),
  group_id       uuid not null,
  ledger_id      uuid not null,
  state          text not null default 'active' check (state in ('active', 'superseded')),
  proven         boolean not null,
  finalised_by   uuid not null,
  finalised_at   timestamptz not null default now(),
  superseded_at  timestamptz,
  unique (group_id, id),
  foreign key (group_id, ledger_id) references public.group_ledgers (group_id, id) on delete cascade,
  foreign key (group_id, finalised_by) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create unique index group_settlements_active on public.group_settlements (ledger_id) where state = 'active';

create table public.group_settlement_items (
  id             uuid primary key default gen_random_uuid(),
  group_id       uuid not null,
  settlement_id  uuid not null,
  from_member    uuid not null,
  to_member      uuid not null check (to_member <> from_member),
  amount_minor   bigint not null check (amount_minor > 0),
  unique (group_id, id),
  foreign key (group_id, settlement_id) references public.group_settlements (group_id, id) on delete cascade,
  foreign key (group_id, from_member) references public.fishing_group_members (group_id, id) deferrable initially deferred,
  foreign key (group_id, to_member) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_settlement_items_settlement on public.group_settlement_items (settlement_id);

create table public.group_payments (
  id             uuid primary key default gen_random_uuid(),
  group_id       uuid not null,
  ledger_id      uuid not null,
  item_id        uuid not null,
  from_member    uuid not null,
  to_member      uuid not null,
  amount_minor   bigint not null check (amount_minor > 0),
  paid_on        date not null,
  method         text not null check (method in ('cash', 'bank', 'app', 'other')),
  note           text check (char_length(note) <= 200),
  state          text not null check (state in ('pending', 'confirmed', 'disputed', 'cancelled', 'reversed')),
  -- Why it was disputed or reversed.
  reason         text check (char_length(btrim(reason)) between 3 and 300),
  created_by     uuid not null,
  client_key     uuid not null,
  confirmed_by   uuid,
  confirmed_at   timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (created_by, client_key),
  foreign key (group_id, ledger_id) references public.group_ledgers (group_id, id) on delete cascade,
  foreign key (group_id, item_id) references public.group_settlement_items (group_id, id) on delete cascade,
  foreign key (group_id, from_member) references public.fishing_group_members (group_id, id) deferrable initially deferred,
  foreign key (group_id, to_member) references public.fishing_group_members (group_id, id) deferrable initially deferred,
  foreign key (group_id, created_by) references public.fishing_group_members (group_id, id) deferrable initially deferred,
  foreign key (group_id, confirmed_by) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_payments_ledger on public.group_payments (ledger_id);
create index group_payments_item on public.group_payments (item_id);

alter table public.group_settlements enable row level security;
alter table public.group_settlement_items enable row level security;
alter table public.group_payments enable row level security;

-- A ledger with confirmed payments keeps its currency, whatever the group
-- chooses later.
create or replace function private.keep_ledger_currency()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (select 1 from public.group_payments p where p.ledger_id = old.id and p.state = 'confirmed') then
    new.currency := old.currency;
  end if;
  return new;
end;
$$;

revoke all on function private.keep_ledger_currency() from public, anon, authenticated;

create trigger group_ledgers_keep_currency before update of currency on public.group_ledgers
  for each row when (old.currency is distinct from new.currency) execute function private.keep_ledger_currency();

-- Helpers ----------------------------------------------------------------------------

-- Net is paid minus share, plus what was sent, minus what was received:
-- positive is owed money, negative owes it.
drop function private.ledger_balances(uuid);
create function private.ledger_balances(p_ledger uuid)
returns table (member_id uuid, paid bigint, share bigint, sent bigint, received bigint, net bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select m.member_id, sum(m.paid)::bigint, sum(m.share)::bigint, sum(m.sent)::bigint, sum(m.received)::bigint,
         (sum(m.paid) - sum(m.share) + sum(m.sent) - sum(m.received))::bigint
    from (select p.member_id, case e.kind when 'refund' then -p.amount_minor else p.amount_minor end as paid,
                 0 as share, 0 as sent, 0 as received
            from public.group_expenses e join public.group_expense_payers p on p.expense_id = e.id
           where e.ledger_id = p_ledger and e.state = 'active'
          union all
          select s.member_id, 0, case e.kind when 'refund' then -s.amount_minor else s.amount_minor end, 0, 0
            from public.group_expenses e join public.group_expense_splits s on s.expense_id = e.id
           where e.ledger_id = p_ledger and e.state = 'active'
          union all
          select p.from_member, 0, 0, p.amount_minor, 0
            from public.group_payments p where p.ledger_id = p_ledger and p.state = 'confirmed'
          union all
          select p.to_member, 0, 0, 0, p.amount_minor
            from public.group_payments p where p.ledger_id = p_ledger and p.state = 'confirmed') m
   group by m.member_id;
$$;

-- The caller's place for a ledger. Active members always; somebody who left
-- or was removed only where they have a part in the money. p_lock takes the
-- same group lock as every other change. Works in archived groups too, so
-- people can still pay each other back.
create or replace function private.ledger_viewer(p_group uuid, p_ledger uuid, p_lock boolean)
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
  perform private.require_group_expenses_on();
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if not private.flag_enabled('groups.private') then
    raise exception 'groups are switched off' using errcode = '55000';
  end if;
  if p_lock then
    select * into v_group from public.fishing_groups where id = p_group for update;
  else
    select * into v_group from public.fishing_groups where id = p_group;
  end if;
  select * into v_me from public.fishing_group_members m
   where m.group_id = p_group and m.user_id = v_uid;
  if v_group.id is null or v_me.id is null or v_group.moderation_state <> 'visible'
     or (v_me.state <> 'active'
         and not exists (select 1 from private.ledger_balances(p_ledger) b where b.member_id = v_me.id)) then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  return v_me;
end;
$$;

-- May p_me say that money from p_from reached p_to?
create or replace function private.may_confirm_payment(p_ledger uuid, p_from uuid, p_to uuid, p_me uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when exists (select 1 from public.fishing_group_members m where m.id = p_to and m.user_id is not null)
      then p_me = p_to
    else exists (select 1 from public.fishing_group_members m where m.id = p_me and m.state = 'active')
      and private.runs_ledger(p_ledger, p_me)
      and (p_me <> p_from or not exists (
             select 1 from public.fishing_group_members o
              where o.group_id = (select l.group_id from public.group_ledgers l where l.id = p_ledger)
                and o.id <> p_from and o.state = 'active' and o.user_id is not null
                and private.runs_ledger(p_ledger, o.id)))
    end;
$$;

-- Whoever recorded it; the organiser or an admin once that account is gone.
create or replace function private.may_cancel_payment(p_ledger uuid, p_author uuid, p_me uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_author = p_me
      or (private.runs_ledger(p_ledger, p_me)
          and exists (select 1 from public.fishing_group_members m where m.id = p_me and m.state = 'active')
          and exists (select 1 from public.fishing_group_members m where m.id = p_author and m.user_id is null));
$$;

create or replace function private.payment_json(p_payment uuid, p_me uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id, 'item', p.item_id, 'from', p.from_member, 'to', p.to_member, 'amount', p.amount_minor,
    'paid_on', p.paid_on, 'method', p.method, 'note', p.note, 'state', p.state, 'reason', p.reason,
    'created_by', p.created_by, 'confirmed_by', p.confirmed_by,
    'may_confirm', private.may_confirm_payment(p.ledger_id, p.from_member, p.to_member, p_me),
    'may_cancel', private.may_cancel_payment(p.ledger_id, p.created_by, p_me))
    from public.group_payments p where p.id = p_payment;
$$;

-- A payment the caller wants to act on, with the group locked. Payments of an
-- earlier plan can only change while the ledger is open.
create or replace function private.require_payment(p_payment uuid, p_role text)
returns public.group_payments
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pay public.group_payments;
  v_me public.fishing_group_members;
begin
  perform private.require_group_expenses_on();
  select * into v_pay from public.group_payments where id = p_payment;
  if v_pay.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  v_me := private.ledger_viewer(v_pay.group_id, v_pay.ledger_id, true);
  select * into v_pay from public.group_payments where id = p_payment;
  if (p_role = 'confirm' and not private.may_confirm_payment(v_pay.ledger_id, v_pay.from_member, v_pay.to_member, v_me.id))
     or (p_role = 'cancel' and not private.may_cancel_payment(v_pay.ledger_id, v_pay.created_by, v_me.id)) then
    raise exception 'not your payment' using errcode = '42501';
  end if;
  if (select l.state from public.group_ledgers l where l.id = v_pay.ledger_id) = 'finalised'
     and not exists (select 1 from public.group_settlement_items i
                       join public.group_settlements s on s.id = i.settlement_id
                      where i.id = v_pay.item_id and s.state = 'active') then
    raise exception 'this payment belongs to an earlier plan' using errcode = '55000';
  end if;
  return v_pay;
end;
$$;

revoke all on function private.ledger_balances(uuid) from public, anon, authenticated;
revoke all on function private.ledger_viewer(uuid, uuid, boolean) from public, anon, authenticated;
revoke all on function private.may_confirm_payment(uuid, uuid, uuid, uuid) from public, anon, authenticated;
revoke all on function private.may_cancel_payment(uuid, uuid, uuid) from public, anon, authenticated;
revoke all on function private.payment_json(uuid, uuid) from public, anon, authenticated;
revoke all on function private.require_payment(uuid, text) from public, anon, authenticated;

-- Closing ----------------------------------------------------------------------------

-- p_version must be the ledger version the person was looking at.
create or replace function public.close_group_ledger(p_group uuid, p_trip uuid, p_version integer)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members;
  v_ledger public.group_ledgers;
  v_plan jsonb;
  v_id uuid;
begin
  perform private.require_group_expenses_on();
  v_me := private.require_group(p_group, 'member', true);
  select * into v_ledger from public.group_ledgers l
   where l.group_id = p_group and l.trip_id is not distinct from p_trip;
  if v_ledger.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  if not private.runs_ledger(v_ledger.id, v_me.id) then
    raise exception 'organiser or admin required' using errcode = '42501';
  end if;
  if v_ledger.state <> 'open' then
    raise exception 'expenses are closed' using errcode = '55000';
  end if;
  if v_ledger.version is distinct from p_version then
    raise exception 'expenses were changed by someone else' using errcode = '40001';
  end if;
  if not exists (select 1 from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active') then
    raise exception 'nothing to close' using errcode = '22023';
  end if;
  if exists (select 1 from public.group_expense_flags f join public.group_expenses e on e.id = f.expense_id
              where e.ledger_id = v_ledger.id and e.state = 'active' and f.state = 'open')
     or exists (select 1 from public.group_payments p where p.ledger_id = v_ledger.id and p.state = 'pending') then
    raise exception 'settle what is open first' using errcode = '55006';
  end if;
  select private.fewest_payments(array_agg(b.member_id), array_agg(b.net)) into v_plan
    from private.ledger_balances(v_ledger.id) b;
  insert into public.group_settlements (group_id, ledger_id, proven, finalised_by)
  values (p_group, v_ledger.id, (v_plan ->> 'proven')::boolean, v_me.id)
  returning id into v_id;
  insert into public.group_settlement_items (group_id, settlement_id, from_member, to_member, amount_minor)
  select p_group, v_id, x."from", x."to", x.amount
    from jsonb_to_recordset(v_plan -> 'items') as x("from" uuid, "to" uuid, amount bigint);
  update public.group_ledgers set state = 'finalised' where id = v_ledger.id;
  -- The full picture at this moment, for the history.
  perform private.write_group_history(p_group, v_ledger.id, null, v_me.id, 'closed', jsonb_build_object(
    'settlement', v_id, 'plan', v_plan,
    'balances', (select jsonb_agg(to_jsonb(b) order by b.member_id) from private.ledger_balances(v_ledger.id) b)));
end;
$$;

create or replace function public.reopen_group_ledger(p_group uuid, p_trip uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members;
  v_ledger public.group_ledgers;
begin
  perform private.require_group_expenses_on();
  v_me := private.require_group(p_group, 'member', true);
  select * into v_ledger from public.group_ledgers l
   where l.group_id = p_group and l.trip_id is not distinct from p_trip;
  if v_ledger.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  if not private.runs_ledger(v_ledger.id, v_me.id) then
    raise exception 'organiser or admin required' using errcode = '42501';
  end if;
  if char_length(btrim(coalesce(p_reason, ''))) not between 3 and 300 then
    raise exception 'say why' using errcode = '22023';
  end if;
  if v_ledger.state = 'open' then
    return;
  end if;
  update public.group_settlements set state = 'superseded', superseded_at = now()
   where ledger_id = v_ledger.id and state = 'active';
  update public.group_ledgers set state = 'open' where id = v_ledger.id;
  perform private.write_group_history(p_group, v_ledger.id, null, v_me.id, 'reopened',
                                      jsonb_build_object('reason', btrim(p_reason)));
end;
$$;

-- Payments ---------------------------------------------------------------------------

-- Records all or part of one payment of the plan. The payer does, or whoever
-- may confirm it (then it counts at once), or the organiser or an admin for a
-- payer without an account. A retry with the same key adds nothing.
create or replace function public.record_group_payment(
  p_item uuid, p_client_key uuid, p_amount bigint, p_paid_on date, p_method text, p_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item public.group_settlement_items;
  v_plan public.group_settlements;
  v_me public.fishing_group_members;
  v_confirm boolean;
  v_id uuid;
begin
  perform private.require_group_expenses_on();
  select * into v_item from public.group_settlement_items where id = p_item;
  select * into v_plan from public.group_settlements where id = v_item.settlement_id;
  if v_item.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  v_me := private.ledger_viewer(v_item.group_id, v_plan.ledger_id, true);
  if p_client_key is null then
    raise exception 'client key required' using errcode = '22023';
  end if;
  select p.id into v_id from public.group_payments p where p.created_by = v_me.id and p.client_key = p_client_key;
  if v_id is not null then
    return v_id;
  end if;
  v_confirm := private.may_confirm_payment(v_plan.ledger_id, v_item.from_member, v_item.to_member, v_me.id);
  if v_me.id <> v_item.from_member and not v_confirm
     and not (v_me.state = 'active' and private.runs_ledger(v_plan.ledger_id, v_me.id)
              and exists (select 1 from public.fishing_group_members m
                           where m.id = v_item.from_member and m.user_id is null)) then
    raise exception 'not your payment' using errcode = '42501';
  end if;
  -- Read again under the lock: it may have been reopened meanwhile.
  if (select s.state from public.group_settlements s where s.id = v_plan.id) <> 'active' then
    raise exception 'this plan was replaced' using errcode = '55000';
  end if;
  if p_amount is null or p_amount < 1 or p_amount + coalesce((
       select sum(p.amount_minor) from public.group_payments p
        where p.item_id = p_item and p.state in ('pending', 'confirmed')), 0) > v_item.amount_minor then
    raise exception 'more than what is left to pay' using errcode = '22023';
  end if;
  if p_paid_on is null or p_paid_on > (now() + interval '1 day')::date then
    raise exception 'not a date in the future' using errcode = '22023';
  end if;
  insert into public.group_payments (
    group_id, ledger_id, item_id, from_member, to_member, amount_minor, paid_on, method, note, state,
    created_by, client_key, confirmed_by, confirmed_at)
  values (v_item.group_id, v_plan.ledger_id, p_item, v_item.from_member, v_item.to_member, p_amount, p_paid_on,
          p_method, nullif(btrim(p_note), ''), case when v_confirm then 'confirmed' else 'pending' end,
          v_me.id, p_client_key, case when v_confirm then v_me.id end, case when v_confirm then now() end)
  returning id into v_id;
  perform private.write_group_history(v_item.group_id, v_plan.ledger_id, null, v_me.id,
    case when v_confirm then 'payment_confirmed' else 'payment_recorded' end, private.payment_json(v_id, v_me.id));
  return v_id;
end;
$$;

-- "I got it." Confirming twice changes nothing.
create or replace function public.confirm_group_payment(p_payment uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pay public.group_payments := private.require_payment(p_payment, 'confirm');
  v_me public.fishing_group_members := private.ledger_viewer(v_pay.group_id, v_pay.ledger_id, true);
begin
  if v_pay.state = 'confirmed' then
    return;
  end if;
  if v_pay.state not in ('pending', 'disputed') then
    raise exception 'payment is over' using errcode = '55000';
  end if;
  if v_pay.amount_minor + coalesce((select sum(p.amount_minor) from public.group_payments p
       where p.item_id = v_pay.item_id and p.id <> p_payment and p.state in ('pending', 'confirmed')), 0)
     > (select i.amount_minor from public.group_settlement_items i where i.id = v_pay.item_id) then
    raise exception 'more than what is left to pay' using errcode = '22023';
  end if;
  update public.group_payments
     set state = 'confirmed', reason = null, confirmed_by = v_me.id, confirmed_at = now(), updated_at = now()
   where id = p_payment;
  perform private.write_group_history(v_pay.group_id, v_pay.ledger_id, null, v_me.id, 'payment_confirmed',
                                      private.payment_json(p_payment, v_me.id));
end;
$$;

-- "I did not get it", before confirming.
create or replace function public.dispute_group_payment(p_payment uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pay public.group_payments := private.require_payment(p_payment, 'confirm');
  v_me public.fishing_group_members := private.ledger_viewer(v_pay.group_id, v_pay.ledger_id, true);
begin
  if v_pay.state = 'disputed' then
    return;
  end if;
  if v_pay.state <> 'pending' then
    raise exception 'payment is over' using errcode = '55000';
  end if;
  if char_length(btrim(coalesce(p_reason, ''))) < 3 then
    raise exception 'say why' using errcode = '22023';
  end if;
  update public.group_payments set state = 'disputed', reason = btrim(p_reason), updated_at = now() where id = p_payment;
  perform private.write_group_history(v_pay.group_id, v_pay.ledger_id, null, v_me.id, 'payment_disputed',
                                      private.payment_json(p_payment, v_me.id));
end;
$$;

-- Whoever recorded it takes it back while it is not confirmed.
create or replace function public.cancel_group_payment(p_payment uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pay public.group_payments := private.require_payment(p_payment, 'cancel');
  v_me public.fishing_group_members := private.ledger_viewer(v_pay.group_id, v_pay.ledger_id, true);
begin
  if v_pay.state = 'cancelled' then
    return;
  end if;
  if v_pay.state not in ('pending', 'disputed') then
    raise exception 'payment is over' using errcode = '55000';
  end if;
  update public.group_payments set state = 'cancelled', updated_at = now() where id = p_payment;
  perform private.write_group_history(v_pay.group_id, v_pay.ledger_id, null, v_me.id, 'payment_cancelled',
                                      private.payment_json(p_payment, v_me.id));
end;
$$;

-- A confirmed payment that turns out wrong (a mistake, a bounced transfer).
-- The same person who may confirm it reverses it and says why.
create or replace function public.reverse_group_payment(p_payment uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pay public.group_payments := private.require_payment(p_payment, 'confirm');
  v_me public.fishing_group_members := private.ledger_viewer(v_pay.group_id, v_pay.ledger_id, true);
begin
  if v_pay.state = 'reversed' then
    return;
  end if;
  if v_pay.state <> 'confirmed' then
    raise exception 'payment is not confirmed' using errcode = '55000';
  end if;
  if char_length(btrim(coalesce(p_reason, ''))) < 3 then
    raise exception 'say why' using errcode = '22023';
  end if;
  update public.group_payments set state = 'reversed', reason = btrim(p_reason), updated_at = now() where id = p_payment;
  perform private.write_group_history(v_pay.group_id, v_pay.ledger_id, null, v_me.id, 'payment_reversed',
                                      private.payment_json(p_payment, v_me.id));
end;
$$;

-- Reading ----------------------------------------------------------------------------

-- One ledger: a trip's, or the group's general costs when p_trip is null.
-- Active members see all of it; somebody who left sees only what involves
-- them. "payments" is the suggestion while open; "settlement" is the plan once
-- closed; "recorded" is what people say they paid.
create or replace function public.get_group_ledger(p_group uuid, p_trip uuid default null)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members;
  v_ledger public.group_ledgers;
  v_currency text;
  v_plan jsonb;
  v_all boolean;
  v_closed boolean;
begin
  select * into v_ledger from public.group_ledgers l
   where l.group_id = p_group and l.trip_id is not distinct from p_trip;
  v_me := private.ledger_viewer(p_group, v_ledger.id, false);
  if p_trip is not null and not exists (select 1 from public.group_trips t where t.id = p_trip and t.group_id = p_group) then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  v_all := v_me.state = 'active';
  v_closed := coalesce(v_ledger.state = 'finalised', false);
  select g.currency into v_currency from public.fishing_groups g where g.id = p_group;
  if exists (select 1 from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active')
     or exists (select 1 from public.group_payments p where p.ledger_id = v_ledger.id and p.state = 'confirmed') then
    v_currency := v_ledger.currency;
  end if;
  if v_closed then
    v_plan := '{"items": [], "proven": true}';
  else
    select private.fewest_payments(array_agg(b.member_id), array_agg(b.net)) into v_plan
      from private.ledger_balances(v_ledger.id) b;
  end if;
  return jsonb_build_object(
    'group_name', (select g.name from public.fishing_groups g where g.id = p_group),
    'trip_name', (select t.name from public.group_trips t where t.id = p_trip),
    'me', v_me.id,
    'currency', v_currency,
    'decimals', private.currency_decimals(v_currency),
    'state', coalesce(v_ledger.state, 'open'),
    'version', coalesce(v_ledger.version, 0),
    'i_run_it', v_all and (v_me.role = 'admin' or exists (
      select 1 from public.group_trips t where t.id = p_trip and t.organiser_id = v_me.id)),
    'total', coalesce((select sum(case e.kind when 'refund' then -e.amount_minor else e.amount_minor end)
                         from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active'), 0),
    'balances', coalesce((select jsonb_agg(jsonb_build_object(
                            'member', b.member_id, 'paid', b.paid, 'share', b.share, 'sent', b.sent,
                            'received', b.received, 'net', b.net)
                            order by b.net desc, b.member_id)
                            from private.ledger_balances(v_ledger.id) b
                           where v_all or b.member_id = v_me.id), '[]'::jsonb),
    'payments', coalesce((select jsonb_agg(x) from jsonb_array_elements(v_plan -> 'items') x
                           where v_all or v_me.id::text in (x ->> 'from', x ->> 'to')), '[]'::jsonb),
    'fewest_proven', v_plan -> 'proven',
    'settlement', (select jsonb_build_object(
                     'proven', s.proven, 'closed_by', s.finalised_by, 'closed_at', s.finalised_at,
                     'items', coalesce((select jsonb_agg(jsonb_build_object(
                        'id', i.id, 'from', i.from_member, 'to', i.to_member, 'amount', i.amount_minor,
                        'confirmed', coalesce((select sum(p.amount_minor) from public.group_payments p
                                                where p.item_id = i.id and p.state = 'confirmed'), 0),
                        'pending', coalesce((select sum(p.amount_minor) from public.group_payments p
                                              where p.item_id = i.id and p.state = 'pending'), 0),
                        'may_record', v_me.id = i.from_member
                          or private.may_confirm_payment(v_ledger.id, i.from_member, i.to_member, v_me.id)
                          or (v_all and private.runs_ledger(v_ledger.id, v_me.id)
                              and exists (select 1 from public.fishing_group_members m
                                           where m.id = i.from_member and m.user_id is null)),
                        'may_confirm', private.may_confirm_payment(v_ledger.id, i.from_member, i.to_member, v_me.id))
                        order by i.amount_minor desc, i.id)
                        from public.group_settlement_items i
                       where i.settlement_id = s.id and (v_all or v_me.id in (i.from_member, i.to_member))), '[]'::jsonb))
                     from public.group_settlements s where s.ledger_id = v_ledger.id and s.state = 'active'),
    'recorded', coalesce((select jsonb_agg(private.payment_json(p.id, v_me.id) order by p.created_at desc, p.id)
                            from public.group_payments p
                           where p.ledger_id = v_ledger.id and p.state <> 'cancelled'
                             and (v_all or v_me.id in (p.from_member, p.to_member))), '[]'::jsonb),
    'people', coalesce((select jsonb_agg(jsonb_build_object('id', m.id, 'name', m.name) order by m.id)
                          from public.fishing_group_members m
                         where m.id in (select b.member_id from private.ledger_balances(v_ledger.id) b)), '[]'::jsonb),
    'expense_count', (select count(*) from public.group_expenses e
                       where e.ledger_id = v_ledger.id and e.state = 'active'),
    'expenses', coalesce((select jsonb_agg(private.expense_json(e.id) order by e.spent_on desc, e.created_at desc, e.id)
                            from (select * from public.group_expenses x
                                   where x.ledger_id = v_ledger.id and x.state = 'active'
                                     and (v_all
                                          or exists (select 1 from public.group_expense_splits s
                                                      where s.expense_id = x.id and s.member_id = v_me.id)
                                          or exists (select 1 from public.group_expense_payers p
                                                      where p.expense_id = x.id and p.member_id = v_me.id))
                                   order by x.spent_on desc, x.created_at desc, x.id limit 500) e), '[]'::jsonb));
end;
$$;

-- What happened to a ledger, newest first, 50 at a time. Members only.
create or replace function public.get_group_history(p_group uuid, p_trip uuid default null, p_before bigint default null)
returns table (id bigint, at timestamptz, actor uuid, action text, detail jsonb)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_group_expenses_on();
  perform private.require_group(p_group, 'member', false);
  return query
  select h.id, h.created_at, h.actor_id, h.action,
         -- A challenge names its expense.
         h.detail || case when h.detail ? 'flag' then jsonb_build_object(
           'description', (select e.description from public.group_expenses e where e.id = h.expense_id)) else '{}'::jsonb end
    from public.group_history h
    join public.group_ledgers l on l.id = h.ledger_id
   where l.group_id = p_group and l.trip_id is not distinct from p_trip
     and (p_before is null or h.id < p_before)
   order by h.id desc limit 50;
end;
$$;

-- My balance in each ledger of a group, for the group screen. Currencies are
-- never added together.
create or replace function public.my_group_balances(p_group uuid)
returns table (trip_id uuid, currency text, decimals integer, state text, total bigint, my_net bigint)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_me public.fishing_group_members;
begin
  perform private.require_group_expenses_on();
  v_me := private.require_group(p_group, 'member', false);
  return query
  select l.trip_id, l.currency, private.currency_decimals(l.currency), l.state,
         coalesce((select sum(case e.kind when 'refund' then -e.amount_minor else e.amount_minor end)::bigint
            from public.group_expenses e where e.ledger_id = l.id and e.state = 'active'), 0)::bigint,
         coalesce((select b.net from private.ledger_balances(l.id) b where b.member_id = v_me.id), 0)
    from public.group_ledgers l
   where l.group_id = p_group
     and (exists (select 1 from public.group_expenses e where e.ledger_id = l.id and e.state = 'active')
          or exists (select 1 from public.group_payments p where p.ledger_id = l.id and p.state = 'confirmed'));
end;
$$;

-- Groups I left or was removed from where my balance is not zero yet, or a
-- payment waits for me.
create or replace function public.my_open_past_ledgers()
returns table (group_id uuid, group_name text, trip_id uuid, trip_name text, currency text, decimals integer, my_net bigint)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  perform private.require_group_expenses_on();
  return query
  select g.id, g.name, l.trip_id, t.name, l.currency, private.currency_decimals(l.currency), b.net
    from public.fishing_group_members m
    join public.fishing_groups g on g.id = m.group_id and g.moderation_state = 'visible'
    join public.group_ledgers l on l.group_id = g.id
    left join public.group_trips t on t.id = l.trip_id
    cross join lateral private.ledger_balances(l.id) b
   where m.user_id = v_uid and m.state <> 'active' and b.member_id = m.id
     and (b.net <> 0 or exists (select 1 from public.group_payments p
                                 where p.ledger_id = l.id and p.state = 'pending' and p.to_member = m.id))
   order by g.name, t.starts_at nulls first, l.id;
end;
$$;

revoke all on function public.close_group_ledger(uuid, uuid, integer) from public, anon;
revoke all on function public.reopen_group_ledger(uuid, uuid, text) from public, anon;
revoke all on function public.record_group_payment(uuid, uuid, bigint, date, text, text) from public, anon;
revoke all on function public.confirm_group_payment(uuid) from public, anon;
revoke all on function public.dispute_group_payment(uuid, text) from public, anon;
revoke all on function public.cancel_group_payment(uuid) from public, anon;
revoke all on function public.reverse_group_payment(uuid, text) from public, anon;
revoke all on function public.get_group_history(uuid, uuid, bigint) from public, anon;
revoke all on function public.my_open_past_ledgers() from public, anon;
grant execute on function public.close_group_ledger(uuid, uuid, integer) to authenticated;
grant execute on function public.reopen_group_ledger(uuid, uuid, text) to authenticated;
grant execute on function public.record_group_payment(uuid, uuid, bigint, date, text, text) to authenticated;
grant execute on function public.confirm_group_payment(uuid) to authenticated;
grant execute on function public.dispute_group_payment(uuid, text) to authenticated;
grant execute on function public.cancel_group_payment(uuid) to authenticated;
grant execute on function public.reverse_group_payment(uuid, text) to authenticated;
grant execute on function public.get_group_history(uuid, uuid, bigint) to authenticated;
grant execute on function public.my_open_past_ledgers() to authenticated;

-- The data export includes my payments; otherwise unchanged.
create or replace function private.export_my_groups(p_uid uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'group', g.name, 'my_name', m.name, 'role', m.role, 'state', m.state,
           'joined_at', m.joined_at, 'ended_at', m.ended_at,
           'trips', coalesce((select jsonb_agg(jsonb_build_object(
                                'name', t.name, 'starts_at', t.starts_at, 'ends_at', t.ends_at,
                                'state', t.state, 'organiser', t.organiser_id = m.id)
                                order by t.starts_at)
                                from public.group_trip_members x
                                join public.group_trips t on t.id = x.trip_id
                               where x.member_id = m.id), '[]'::jsonb),
           'expenses', coalesce((select jsonb_agg(jsonb_build_object(
                                   'trip', t.name, 'kind', e.kind, 'description', e.description,
                                   'category', e.category, 'spent_on', e.spent_on, 'currency', l.currency,
                                   'amount_minor', e.amount_minor, 'i_paid_minor', coalesce(p.amount_minor, 0),
                                   'my_share_minor', coalesce(s.amount_minor, 0), 'note', e.note,
                                   'added_by_me', e.created_by = m.id)
                                   order by e.spent_on, e.created_at)
                                   from public.group_expenses e
                                   join public.group_ledgers l on l.id = e.ledger_id
                                   left join public.group_trips t on t.id = l.trip_id
                                   left join public.group_expense_payers p on p.expense_id = e.id and p.member_id = m.id
                                   left join public.group_expense_splits s on s.expense_id = e.id and s.member_id = m.id
                                  where e.group_id = m.group_id and e.state = 'active'
                                    and (e.created_by = m.id or p.member_id is not null or s.member_id is not null)),
                                '[]'::jsonb),
           'payments', coalesce((select jsonb_agg(jsonb_build_object(
                                   'trip', t.name, 'i_paid', p.from_member = m.id, 'currency', l.currency,
                                   'amount_minor', p.amount_minor, 'paid_on', p.paid_on, 'method', p.method,
                                   'note', p.note, 'state', p.state)
                                   order by p.paid_on, p.created_at)
                                   from public.group_payments p
                                   join public.group_ledgers l on l.id = p.ledger_id
                                   left join public.group_trips t on t.id = l.trip_id
                                  where m.id in (p.from_member, p.to_member)), '[]'::jsonb))
           order by m.joined_at), '[]'::jsonb)
    from public.fishing_group_members m
    join public.fishing_groups g on g.id = m.group_id
   where m.user_id = p_uid;
$$;

revoke all on function private.export_my_groups(uuid) from public, anon, authenticated;
