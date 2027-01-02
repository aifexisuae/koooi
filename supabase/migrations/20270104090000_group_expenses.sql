-- G2-01 Shared expenses for private groups (group expenses spec v1.1 FR03,
-- FR04 and section 3; phone only).
-- A ledger holds the money of one trip, or the group's general costs (no
-- trip). Each ledger has one currency. Amounts are whole minor units (fils,
-- paise, baisa), never decimals. An expense says who paid and how the cost is
-- shared; a refund is the same thing with the money going the other way.
-- Nothing is ever erased: a deleted expense keeps its row, and every change
-- is written to group_history.
--
-- Balances and the fewest-payments plan are worked out from the expenses each
-- time, so there is no stored balance that could drift or be edited.
-- No money moves through Koooi.
--
-- Member references are checked at commit: when the last account leaves, the
-- whole group goes, members and money records in any order.
--
-- Tables stay closed; everything goes through the functions below.
-- Off until the owner turns on groups.expenses (groups.private as well).
-- Rollback: switch the flag off. private.set_trip_people is replaced: a person
-- who has expenses on a trip can no longer be taken off it.

insert into public.feature_flags (key, enabled, description) values
  ('groups.expenses', false, 'Shared expenses in private groups (phone only)')
on conflict (key) do nothing;

create table public.group_ledgers (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null references public.fishing_groups (id) on delete cascade,
  trip_id     uuid unique,
  currency    text not null check (currency ~ '^[A-Z]{3}$'),
  state       text not null default 'open' check (state in ('open', 'finalised')),
  version     integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (group_id, id),
  foreign key (group_id, trip_id) references public.group_trips (group_id, id) on delete cascade
);

create unique index group_ledgers_general on public.group_ledgers (group_id) where trip_id is null;

create table public.group_expenses (
  id            uuid primary key default gen_random_uuid(),
  group_id      uuid not null,
  ledger_id     uuid not null,
  kind          text not null default 'expense' check (kind in ('expense', 'refund')),
  description   text not null check (char_length(btrim(description)) between 1 and 120),
  category      text not null check (category in (
                  'boat', 'fuel', 'bait', 'tackle', 'food', 'ice', 'transport', 'accommodation', 'permits', 'other')),
  spent_on      date not null,
  amount_minor  bigint not null check (amount_minor between 1 and 100000000000),
  split_method  text not null check (split_method in ('equal', 'exact', 'percent', 'shares')),
  note          text check (char_length(note) <= 500),
  created_by    uuid not null,
  client_key    uuid not null,
  version       integer not null default 1,
  state         text not null default 'active' check (state in ('active', 'deleted')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (group_id, id),
  unique (created_by, client_key),
  foreign key (group_id, ledger_id) references public.group_ledgers (group_id, id) on delete cascade,
  foreign key (group_id, created_by) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_expenses_ledger on public.group_expenses (ledger_id, spent_on desc);

create table public.group_expense_payers (
  group_id      uuid not null,
  expense_id    uuid not null,
  member_id     uuid not null,
  amount_minor  bigint not null check (amount_minor > 0),
  primary key (expense_id, member_id),
  foreign key (group_id, expense_id) references public.group_expenses (group_id, id) on delete cascade,
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create table public.group_expense_splits (
  group_id      uuid not null,
  expense_id    uuid not null,
  member_id     uuid not null,
  -- What was entered: 1 for equal, minor units for exact, hundredths of a
  -- percent for percent, parts for shares.
  value         bigint not null check (value > 0),
  amount_minor  bigint not null check (amount_minor >= 0),
  primary key (expense_id, member_id),
  foreign key (group_id, expense_id) references public.group_expenses (group_id, id) on delete cascade,
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_expense_payers_member on public.group_expense_payers (group_id, member_id);
create index group_expense_splits_member on public.group_expense_splits (group_id, member_id);

-- "I don't agree with this": raised by somebody the expense involves.
create table public.group_expense_flags (
  id            uuid primary key default gen_random_uuid(),
  group_id      uuid not null,
  expense_id    uuid not null,
  member_id     uuid not null,
  reason        text not null check (char_length(btrim(reason)) between 3 and 300),
  state         text not null default 'open' check (state in ('open', 'settled')),
  settled_by    uuid,
  settled_note  text check (char_length(settled_note) <= 300),
  created_at    timestamptz not null default now(),
  settled_at    timestamptz,
  foreign key (group_id, expense_id) references public.group_expenses (group_id, id) on delete cascade,
  foreign key (group_id, member_id) references public.fishing_group_members (group_id, id) deferrable initially deferred,
  foreign key (group_id, settled_by) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create unique index group_expense_flags_open on public.group_expense_flags (expense_id, member_id) where state = 'open';

-- What happened to the money records, by member id (never an account).
create table public.group_history (
  id          bigint generated always as identity primary key,
  group_id    uuid not null references public.fishing_groups (id) on delete cascade,
  ledger_id   uuid,
  expense_id  uuid,
  actor_id    uuid,
  action      text not null,
  detail      jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now(),
  foreign key (group_id, ledger_id) references public.group_ledgers (group_id, id) on delete cascade,
  foreign key (group_id, actor_id) references public.fishing_group_members (group_id, id) deferrable initially deferred
);

create index group_history_ledger on public.group_history (ledger_id, id desc);

alter table public.group_ledgers enable row level security;
alter table public.group_expenses enable row level security;
alter table public.group_expense_payers enable row level security;
alter table public.group_expense_splits enable row level security;
alter table public.group_expense_flags enable row level security;
alter table public.group_history enable row level security;

-- Money ------------------------------------------------------------------------------

-- Decimals of a currency (ISO 4217); two unless listed.
create or replace function private.currency_decimals(p_currency text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case
    when p_currency in ('BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND') then 3
    when p_currency in ('BIF', 'CLP', 'DJF', 'GNF', 'ISK', 'JPY', 'KMF', 'KRW', 'PYG', 'RWF', 'UGX', 'UYI',
                        'VND', 'VUV', 'XAF', 'XOF', 'XPF') then 0
    else 2 end;
$$;

-- Shares p_amount out. Every minor unit goes to somebody: what is left after
-- rounding down goes one by one to the largest remainders, then by member id,
-- so the same input always gives the same answer.
create or replace function private.split_amounts(p_amount bigint, p_method text, p_splits jsonb)
returns table (member_id uuid, value bigint, amount_minor bigint)
language plpgsql
immutable
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_count integer;
  v_people integer;
  v_sum numeric;
  v_low bigint;
  v_high bigint;
begin
  if p_amount is null or p_amount not between 1 and 100000000000 then
    raise exception 'amount out of range' using errcode = '22023';
  end if;
  if p_method is null or p_method not in ('equal', 'exact', 'percent', 'shares') then
    raise exception 'unknown split' using errcode = '22023';
  end if;
  if p_splits is null or jsonb_typeof(p_splits) <> 'array' or jsonb_array_length(p_splits) not between 1 and 100 then
    raise exception 'choose who shares this' using errcode = '22023';
  end if;
  select count(*), count(distinct x.member), sum(x.value), min(x.value), max(x.value)
    into v_count, v_people, v_sum, v_low, v_high
    from jsonb_to_recordset(p_splits) as x(member uuid, value bigint);
  if v_people <> v_count then
    raise exception 'each person once' using errcode = '22023';
  end if;
  if p_method = 'equal' then
    v_sum := v_count;
  elsif v_low is null or v_low < 1
     or exists (select 1 from jsonb_to_recordset(p_splits) as x(value bigint) where x.value is null)
     or (p_method = 'exact' and v_sum <> p_amount)
     or (p_method = 'percent' and v_sum <> 10000)
     or (p_method = 'shares' and v_high > 1000) then
    raise exception 'split does not add up' using errcode = '22023';
  end if;
  return query
  with w as (
    select x.member, case when p_method = 'equal' then 1 else x.value end as value
      from jsonb_to_recordset(p_splits) as x(member uuid, value bigint)
  ), f as (
    select w.member, w.value,
           div(p_amount::numeric * w.value, v_sum)::bigint as base,
           mod(p_amount::numeric * w.value, v_sum) as rest
      from w
  ), ranked as (
    select f.*, row_number() over (order by f.rest desc, f.member) as place,
           p_amount - sum(f.base) over () as spare
      from f
  )
  select r.member, r.value::bigint, (r.base + case when r.place <= r.spare then 1 else 0 end)::bigint
    from ranked r order by r.member;
end;
$$;

-- The fewest payments that clear the balances (positive: to receive).
-- Two people with exactly opposite balances can always be paired without
-- losing the minimum, so they go first. For the rest: the minimum is the
-- number of people minus the largest number of groups whose balances add up to
-- zero, found exactly over all subsets for up to 16 people. Above that, a
-- valid plan is returned with proven = false.
create or replace function private.fewest_payments(p_members uuid[], p_net bigint[])
returns jsonb
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_items jsonb := '[]'::jsonb;
  v_ids uuid[];
  v_net bigint[];
  v_n integer;
  v_full integer;
  v_sum bigint[];
  v_best integer[];
  v_mask integer;
  v_low integer;
  v_zero integer;
  v_group integer[] := '{}';
  v_proven boolean := true;
  i integer;
  j integer;
  b integer;
  v_pay bigint;
  v_found boolean;
begin
  if coalesce((select sum(x) from unnest(p_net) x), 0) <> 0 then
    raise exception 'balances do not add up to zero' using errcode = 'XX000';
  end if;
  select array_agg(m order by m), array_agg(n order by m) into v_ids, v_net
    from unnest(p_members, p_net) as u(m, n) where n <> 0;
  v_n := coalesce(cardinality(v_ids), 0);

  for i in 1..v_n loop
    continue when v_net[i] = 0;
    for j in i + 1..v_n loop
      if v_net[j] = -v_net[i] then
        v_items := v_items || jsonb_build_object(
          'from', case when v_net[i] < 0 then v_ids[i] else v_ids[j] end,
          'to', case when v_net[i] < 0 then v_ids[j] else v_ids[i] end,
          'amount', abs(v_net[i]));
        v_net[i] := 0;
        v_net[j] := 0;
        exit;
      end if;
    end loop;
  end loop;
  select array_agg(m order by m), array_agg(n order by m) into v_ids, v_net
    from unnest(v_ids, v_net) as u(m, n) where n <> 0;
  v_n := coalesce(cardinality(v_ids), 0);
  if v_n = 0 then
    return jsonb_build_object('items', v_items, 'proven', true);
  end if;

  if v_n <= 16 then
    -- v_best[mask + 1]: most zero-sum groups met while adding people one by one.
    v_full := (1 << v_n) - 1;
    v_sum := array_fill(0::bigint, array[v_full + 1]);
    v_best := array_fill(0, array[v_full + 1]);
    for v_mask in 1..v_full loop
      v_low := 0;
      while (v_mask >> v_low) & 1 = 0 loop v_low := v_low + 1; end loop;
      v_sum[v_mask + 1] := v_sum[(v_mask & (v_mask - 1)) + 1] + v_net[v_low + 1];
      b := 0;
      for i in v_low..v_n - 1 loop
        if (v_mask >> i) & 1 = 1 and v_best[(v_mask # (1 << i)) + 1] > b then
          b := v_best[(v_mask # (1 << i)) + 1];
        end if;
      end loop;
      v_best[v_mask + 1] := b + case when v_sum[v_mask + 1] = 0 then 1 else 0 end;
    end loop;
    -- Walk back; each zero-sum mask starts a new group.
    v_mask := v_full;
    v_group := array_fill(0, array[v_n]);
    j := 0;
    while v_mask <> 0 loop
      v_zero := case when v_sum[v_mask + 1] = 0 then 1 else 0 end;
      j := j + v_zero;
      for i in 0..v_n - 1 loop
        if (v_mask >> i) & 1 = 1 and v_best[(v_mask # (1 << i)) + 1] + v_zero = v_best[v_mask + 1] then
          v_group[i + 1] := j;
          v_mask := v_mask # (1 << i);
          exit;
        end if;
      end loop;
    end loop;
  else
    v_proven := false;
    v_group := array_fill(1, array[v_n]);
    j := 1;
  end if;

  -- Inside a group: the largest debt pays the largest credit; every payment
  -- clears at least one person.
  for b in 1..j loop
    loop
      select x.i into i from unnest(v_net, v_group) with ordinality as x(n, g, i)
       where x.g = b and x.n < 0 order by x.n, x.i limit 1;
      v_found := found;
      exit when not v_found;
      select x.i into v_low from unnest(v_net, v_group) with ordinality as x(n, g, i)
       where x.g = b and x.n > 0 order by x.n desc, x.i limit 1;
      v_pay := least(-v_net[i], v_net[v_low]);
      v_items := v_items || jsonb_build_object('from', v_ids[i], 'to', v_ids[v_low], 'amount', v_pay);
      v_net[i] := v_net[i] + v_pay;
      v_net[v_low] := v_net[v_low] - v_pay;
    end loop;
  end loop;
  return jsonb_build_object('items', v_items, 'proven', v_proven);
end;
$$;

-- Net is paid minus share: positive is owed money, negative owes it.
create or replace function private.ledger_balances(p_ledger uuid)
returns table (member_id uuid, paid bigint, share bigint, net bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select m.member_id, sum(m.paid)::bigint, sum(m.share)::bigint, (sum(m.paid) - sum(m.share))::bigint
    from (select p.member_id, case e.kind when 'refund' then -p.amount_minor else p.amount_minor end as paid, 0 as share
            from public.group_expenses e join public.group_expense_payers p on p.expense_id = e.id
           where e.ledger_id = p_ledger and e.state = 'active'
          union all
          select s.member_id, 0, case e.kind when 'refund' then -s.amount_minor else s.amount_minor end
            from public.group_expenses e join public.group_expense_splits s on s.expense_id = e.id
           where e.ledger_id = p_ledger and e.state = 'active') m
   group by m.member_id;
$$;

revoke all on function private.currency_decimals(text) from public, anon, authenticated;
revoke all on function private.split_amounts(bigint, text, jsonb) from public, anon, authenticated;
revoke all on function private.fewest_payments(uuid[], bigint[]) from public, anon, authenticated;
revoke all on function private.ledger_balances(uuid) from public, anon, authenticated;

-- Helpers ----------------------------------------------------------------------------

create or replace function private.require_group_expenses_on()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.flag_enabled('groups.expenses') then
    raise exception 'group expenses are switched off' using errcode = '55000';
  end if;
end;
$$;

create or replace function private.expense_json(p_expense uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', e.id, 'kind', e.kind, 'description', e.description, 'category', e.category, 'spent_on', e.spent_on,
    'amount', e.amount_minor, 'method', e.split_method, 'note', e.note, 'created_by', e.created_by,
    'created_at', e.created_at, 'version', e.version, 'state', e.state,
    'payers', (select jsonb_agg(jsonb_build_object('member', p.member_id, 'amount', p.amount_minor) order by p.member_id)
                 from public.group_expense_payers p where p.expense_id = e.id),
    'splits', (select jsonb_agg(jsonb_build_object('member', s.member_id, 'value', s.value, 'amount', s.amount_minor)
                                order by s.member_id)
                 from public.group_expense_splits s where s.expense_id = e.id),
    'flags', coalesce((select jsonb_agg(jsonb_build_object('id', f.id, 'member', f.member_id, 'reason', f.reason,
                                                           'created_at', f.created_at) order by f.created_at, f.id)
                         from public.group_expense_flags f where f.expense_id = e.id and f.state = 'open'), '[]'::jsonb))
    from public.group_expenses e where e.id = p_expense;
$$;

create or replace function private.write_group_history(
  p_group uuid, p_ledger uuid, p_expense uuid, p_actor uuid, p_action text, p_detail jsonb)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.group_history (group_id, ledger_id, expense_id, actor_id, action, detail)
  values (p_group, p_ledger, p_expense, p_actor, p_action, coalesce(p_detail, '{}'::jsonb));
  update public.group_ledgers set version = version + 1, updated_at = now() where id = p_ledger;
$$;

-- Checks and stores what an expense says. Newly named people must be in the
-- group now (and on the trip, for a trip); people already on the expense stay.
create or replace function private.write_expense(p_expense uuid, p_data jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses;
  v_trip uuid;
  v_payers jsonb := p_data -> 'payers';
  v_paid numeric;
begin
  select * into v_expense from public.group_expenses where id = p_expense;
  select l.trip_id into v_trip from public.group_ledgers l where l.id = v_expense.ledger_id;
  if v_payers is null or jsonb_typeof(v_payers) <> 'array' or jsonb_array_length(v_payers) not between 1 and 50 then
    raise exception 'say who paid' using errcode = '22023';
  end if;
  select sum(x.amount) into v_paid from jsonb_to_recordset(v_payers) as x(member uuid, amount bigint);
  if v_paid is distinct from v_expense.amount_minor
     or exists (select 1 from jsonb_to_recordset(v_payers) as x(member uuid, amount bigint)
                 where x.amount is null or x.amount < 1)
     or (select count(*) <> count(distinct x.member) from jsonb_to_recordset(v_payers) as x(member uuid)) then
    raise exception 'payments do not add up' using errcode = '22023';
  end if;
  if exists (
    select 1 from (select x.member from jsonb_to_recordset(v_payers) as x(member uuid)
                   union select x.member from jsonb_to_recordset(p_data -> 'splits') as x(member uuid)) n
     where not exists (select 1 from public.fishing_group_members m
                        where m.id = n.member and m.group_id = v_expense.group_id and m.state = 'active'
                          and (v_trip is null or exists (select 1 from public.group_trip_members t
                                                          where t.trip_id = v_trip and t.member_id = m.id)))
       and not exists (select 1 from public.group_expense_payers p where p.expense_id = p_expense and p.member_id = n.member)
       and not exists (select 1 from public.group_expense_splits s where s.expense_id = p_expense and s.member_id = n.member)) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  delete from public.group_expense_payers where expense_id = p_expense;
  delete from public.group_expense_splits where expense_id = p_expense;
  insert into public.group_expense_payers (group_id, expense_id, member_id, amount_minor)
  select v_expense.group_id, p_expense, x.member, x.amount
    from jsonb_to_recordset(v_payers) as x(member uuid, amount bigint);
  insert into public.group_expense_splits (group_id, expense_id, member_id, value, amount_minor)
  select v_expense.group_id, p_expense, s.member_id, s.value, s.amount_minor
    from private.split_amounts(v_expense.amount_minor, v_expense.split_method, p_data -> 'splits') s;
end;
$$;

-- An expense somebody in the group wants to change something about.
create or replace function private.require_expense(p_expense uuid)
returns public.group_expenses
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses;
begin
  perform private.require_group_expenses_on();
  select * into v_expense from public.group_expenses where id = p_expense;
  if v_expense.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  perform private.require_group(v_expense.group_id, 'member', true);
  -- Read again under the group lock taken by require_group.
  select * into v_expense from public.group_expenses where id = p_expense;
  if v_expense.state = 'deleted' then
    raise exception 'expense was deleted' using errcode = 'P0002';
  end if;
  if (select l.state from public.group_ledgers l where l.id = v_expense.ledger_id) <> 'open' then
    raise exception 'expenses are closed' using errcode = '55000';
  end if;
  return v_expense;
end;
$$;

-- True for a group admin or the organiser of the ledger's trip.
create or replace function private.runs_ledger(p_ledger uuid, p_member uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.fishing_group_members m where m.id = p_member and m.role = 'admin')
      or exists (select 1 from public.group_ledgers l join public.group_trips t on t.id = l.trip_id
                  where l.id = p_ledger and t.organiser_id = p_member);
$$;

create or replace function private.require_expense_editor(p_expense uuid, p_version integer)
returns public.group_expenses
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses := private.require_expense(p_expense);
  v_me public.fishing_group_members := private.require_group(v_expense.group_id, 'member', true);
begin
  if v_expense.created_by <> v_me.id and not private.runs_ledger(v_expense.ledger_id, v_me.id) then
    raise exception 'not your expense' using errcode = '42501';
  end if;
  if v_expense.version is distinct from p_version then
    raise exception 'expense was changed by someone else' using errcode = '40001';
  end if;
  return v_expense;
end;
$$;

revoke all on function private.require_group_expenses_on() from public, anon, authenticated;
revoke all on function private.expense_json(uuid) from public, anon, authenticated;
revoke all on function private.write_group_history(uuid, uuid, uuid, uuid, text, jsonb) from public, anon, authenticated;
revoke all on function private.write_expense(uuid, jsonb) from public, anon, authenticated;
revoke all on function private.require_expense(uuid) from public, anon, authenticated;
revoke all on function private.runs_ledger(uuid, uuid) from public, anon, authenticated;
revoke all on function private.require_expense_editor(uuid, integer) from public, anon, authenticated;

-- Somebody with expenses on a trip stays on it.
create or replace function private.set_trip_people(p_group uuid, p_trip uuid, p_members uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(cardinality(p_members), 0) = 0 then
    raise exception 'choose who is coming' using errcode = '22023';
  end if;
  if exists (
    select 1 from unnest(p_members) as x(id)
     where not exists (select 1 from public.fishing_group_members m
                        where m.id = x.id and m.group_id = p_group and m.state = 'active')
       and not exists (select 1 from public.group_trip_members t where t.trip_id = p_trip and t.member_id = x.id)) then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  if exists (
    select 1 from public.group_ledgers l
      join public.group_expenses e on e.ledger_id = l.id and e.state = 'active'
      join (select p.expense_id, p.member_id from public.group_expense_payers p
            union select s.expense_id, s.member_id from public.group_expense_splits s) x on x.expense_id = e.id
     where l.trip_id = p_trip and x.member_id <> all (p_members)) then
    raise exception 'this person has expenses on the trip' using errcode = '55006';
  end if;
  delete from public.group_trip_members t where t.trip_id = p_trip and t.member_id <> all (p_members);
  insert into public.group_trip_members (group_id, trip_id, member_id)
  select distinct p_group, p_trip, x.id from unnest(p_members) as x(id)
  on conflict (trip_id, member_id) do nothing;
end;
$$;

-- Changing expenses ------------------------------------------------------------------

-- How an amount would be shared, before saving it.
create or replace function public.preview_group_split(p_amount bigint, p_method text, p_splits jsonb)
returns table (member_id uuid, amount_minor bigint)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  return query select s.member_id, s.amount_minor from private.split_amounts(p_amount, p_method, p_splits) s;
end;
$$;

-- p_data: kind, description, category, spent_on, amount, method, note,
-- payers [{member, amount}], splits [{member, value}]. On a trip, people on
-- it, its organiser and admins add expenses; otherwise any member. A retry
-- with the same key returns the same expense.
create or replace function public.create_group_expense(p_group uuid, p_trip uuid, p_client_key uuid, p_data jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members;
  v_ledger public.group_ledgers;
  v_currency text;
  v_id uuid;
begin
  perform private.require_group_expenses_on();
  v_me := private.require_group(p_group, 'member', true);
  if p_client_key is null then
    raise exception 'client key required' using errcode = '22023';
  end if;
  select e.id into v_id from public.group_expenses e where e.created_by = v_me.id and e.client_key = p_client_key;
  if v_id is not null then
    return v_id;
  end if;
  if p_trip is not null then
    if not exists (select 1 from public.group_trips t where t.id = p_trip and t.group_id = p_group) then
      raise exception 'group not found' using errcode = 'P0002';
    end if;
    if v_me.role <> 'admin'
       and not exists (select 1 from public.group_trips t where t.id = p_trip and t.organiser_id = v_me.id)
       and not exists (select 1 from public.group_trip_members t where t.trip_id = p_trip and t.member_id = v_me.id) then
      raise exception 'not on this trip' using errcode = '42501';
    end if;
  end if;
  if (select count(*) from public.group_expenses e
       where e.created_by = v_me.id and e.created_at > now() - interval '1 day') >= 300 then
    raise exception 'too many expenses today' using errcode = '54000';
  end if;
  select g.currency into v_currency from public.fishing_groups g where g.id = p_group;
  select * into v_ledger from public.group_ledgers l
   where l.group_id = p_group and l.trip_id is not distinct from p_trip;
  if v_ledger.id is null then
    insert into public.group_ledgers (group_id, trip_id, currency) values (p_group, p_trip, v_currency)
    returning * into v_ledger;
  elsif v_ledger.state <> 'open' then
    raise exception 'expenses are closed' using errcode = '55000';
  elsif v_ledger.currency <> v_currency
    and not exists (select 1 from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active') then
    -- Nothing counted yet: follow the group's currency.
    update public.group_ledgers set currency = v_currency where id = v_ledger.id;
  end if;
  insert into public.group_expenses (
    group_id, ledger_id, kind, description, category, spent_on, amount_minor, split_method, note, created_by, client_key)
  values (p_group, v_ledger.id, p_data ->> 'kind', btrim(p_data ->> 'description'), p_data ->> 'category',
          (p_data ->> 'spent_on')::date, (p_data ->> 'amount')::bigint, p_data ->> 'method',
          nullif(btrim(p_data ->> 'note'), ''), v_me.id, p_client_key)
  returning id into v_id;
  perform private.write_expense(v_id, p_data);
  perform private.write_group_history(p_group, v_ledger.id, v_id, v_me.id, 'expense_added', private.expense_json(v_id));
  return v_id;
end;
$$;

-- The person who added it, the trip's organiser or an admin. p_version must
-- be the version they were looking at.
create or replace function public.update_group_expense(p_expense uuid, p_version integer, p_data jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses := private.require_expense_editor(p_expense, p_version);
  v_me public.fishing_group_members := private.require_group(v_expense.group_id, 'member', true);
begin
  update public.group_expenses
     set kind = p_data ->> 'kind', description = btrim(p_data ->> 'description'), category = p_data ->> 'category',
         spent_on = (p_data ->> 'spent_on')::date, amount_minor = (p_data ->> 'amount')::bigint,
         split_method = p_data ->> 'method', note = nullif(btrim(p_data ->> 'note'), ''),
         version = version + 1, updated_at = now()
   where id = p_expense;
  perform private.write_expense(p_expense, p_data);
  perform private.write_group_history(v_expense.group_id, v_expense.ledger_id, p_expense, v_me.id, 'expense_changed',
                                      private.expense_json(p_expense));
  return v_expense.version + 1;
end;
$$;

create or replace function public.delete_group_expense(p_expense uuid, p_version integer)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses := private.require_expense_editor(p_expense, p_version);
  v_me public.fishing_group_members := private.require_group(v_expense.group_id, 'member', true);
begin
  update public.group_expenses set state = 'deleted', version = version + 1, updated_at = now() where id = p_expense;
  perform private.write_group_history(v_expense.group_id, v_expense.ledger_id, p_expense, v_me.id, 'expense_deleted',
                                      private.expense_json(p_expense));
end;
$$;

-- Somebody who paid or shares an expense says it is wrong.
create or replace function public.flag_group_expense(p_expense uuid, p_reason text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_expense public.group_expenses := private.require_expense(p_expense);
  v_me public.fishing_group_members := private.require_group(v_expense.group_id, 'member', true);
  v_id uuid;
begin
  if not exists (select 1 from public.group_expense_splits s where s.expense_id = p_expense and s.member_id = v_me.id)
     and not exists (select 1 from public.group_expense_payers p where p.expense_id = p_expense and p.member_id = v_me.id) then
    raise exception 'not part of this expense' using errcode = '42501';
  end if;
  select f.id into v_id from public.group_expense_flags f
   where f.expense_id = p_expense and f.member_id = v_me.id and f.state = 'open';
  if v_id is not null then
    return v_id;
  end if;
  insert into public.group_expense_flags (group_id, expense_id, member_id, reason)
  values (v_expense.group_id, p_expense, v_me.id, btrim(p_reason))
  returning id into v_id;
  perform private.write_group_history(v_expense.group_id, v_expense.ledger_id, p_expense, v_me.id, 'flag_raised',
                                      jsonb_build_object('flag', v_id, 'reason', btrim(p_reason)));
  return v_id;
end;
$$;

-- The person who raised it takes it back, or the organiser or an admin
-- settles it and says why.
create or replace function public.settle_expense_flag(p_flag uuid, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_flag public.group_expense_flags;
  v_expense public.group_expenses;
  v_me public.fishing_group_members;
begin
  select * into v_flag from public.group_expense_flags where id = p_flag;
  if v_flag.id is null then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  v_expense := private.require_expense(v_flag.expense_id);
  v_me := private.require_group(v_expense.group_id, 'member', true);
  if v_flag.member_id <> v_me.id then
    if not private.runs_ledger(v_expense.ledger_id, v_me.id) then
      raise exception 'organiser or admin required' using errcode = '42501';
    end if;
    if char_length(btrim(coalesce(p_note, ''))) < 3 then
      raise exception 'say why' using errcode = '22023';
    end if;
  end if;
  update public.group_expense_flags
     set state = 'settled', settled_by = v_me.id, settled_note = nullif(btrim(p_note), ''), settled_at = now()
   where id = p_flag and state = 'open';
  if not found then
    return;
  end if;
  perform private.write_group_history(v_expense.group_id, v_expense.ledger_id, v_expense.id, v_me.id, 'flag_settled',
                                      jsonb_build_object('flag', p_flag, 'note', nullif(btrim(p_note), '')));
end;
$$;

-- Reading ----------------------------------------------------------------------------

-- One ledger: a trip's, or the group's general costs when p_trip is null.
-- Any active member may read it. The payments are a suggestion until the
-- ledger is closed.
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
begin
  perform private.require_group_expenses_on();
  v_me := private.require_group(p_group, 'member', false);
  if p_trip is not null and not exists (select 1 from public.group_trips t where t.id = p_trip and t.group_id = p_group) then
    raise exception 'group not found' using errcode = 'P0002';
  end if;
  select * into v_ledger from public.group_ledgers l
   where l.group_id = p_group and l.trip_id is not distinct from p_trip;
  select g.currency into v_currency from public.fishing_groups g where g.id = p_group;
  if exists (select 1 from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active') then
    v_currency := v_ledger.currency;
  end if;
  select private.fewest_payments(array_agg(b.member_id), array_agg(b.net)) into v_plan
    from private.ledger_balances(v_ledger.id) b;
  return jsonb_build_object(
    'currency', v_currency,
    'decimals', private.currency_decimals(v_currency),
    'state', coalesce(v_ledger.state, 'open'),
    'version', coalesce(v_ledger.version, 0),
    'i_run_it', v_me.role = 'admin' or exists (
      select 1 from public.group_trips t where t.id = p_trip and t.organiser_id = v_me.id),
    'total', coalesce((select sum(case e.kind when 'refund' then -e.amount_minor else e.amount_minor end)
                         from public.group_expenses e where e.ledger_id = v_ledger.id and e.state = 'active'), 0),
    'balances', coalesce((select jsonb_agg(jsonb_build_object(
                            'member', b.member_id, 'paid', b.paid, 'share', b.share, 'net', b.net)
                            order by b.net desc, b.member_id)
                            from private.ledger_balances(v_ledger.id) b), '[]'::jsonb),
    'payments', v_plan -> 'items',
    'fewest_proven', v_plan -> 'proven',
    'expense_count', (select count(*) from public.group_expenses e
                       where e.ledger_id = v_ledger.id and e.state = 'active'),
    'expenses', coalesce((select jsonb_agg(private.expense_json(e.id) order by e.spent_on desc, e.created_at desc, e.id)
                            from (select * from public.group_expenses x
                                   where x.ledger_id = v_ledger.id and x.state = 'active'
                                   order by x.spent_on desc, x.created_at desc, x.id limit 500) e), '[]'::jsonb));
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
         (select sum(case e.kind when 'refund' then -e.amount_minor else e.amount_minor end)::bigint
            from public.group_expenses e where e.ledger_id = l.id and e.state = 'active'),
         coalesce((select b.net from private.ledger_balances(l.id) b where b.member_id = v_me.id), 0)
    from public.group_ledgers l
   where l.group_id = p_group
     and exists (select 1 from public.group_expenses e where e.ledger_id = l.id and e.state = 'active');
end;
$$;

revoke all on function public.preview_group_split(bigint, text, jsonb) from public, anon;
revoke all on function public.create_group_expense(uuid, uuid, uuid, jsonb) from public, anon;
revoke all on function public.update_group_expense(uuid, integer, jsonb) from public, anon;
revoke all on function public.delete_group_expense(uuid, integer) from public, anon;
revoke all on function public.flag_group_expense(uuid, text) from public, anon;
revoke all on function public.settle_expense_flag(uuid, text) from public, anon;
revoke all on function public.get_group_ledger(uuid, uuid) from public, anon;
revoke all on function public.my_group_balances(uuid) from public, anon;
grant execute on function public.preview_group_split(bigint, text, jsonb) to authenticated;
grant execute on function public.create_group_expense(uuid, uuid, uuid, jsonb) to authenticated;
grant execute on function public.update_group_expense(uuid, integer, jsonb) to authenticated;
grant execute on function public.delete_group_expense(uuid, integer) to authenticated;
grant execute on function public.flag_group_expense(uuid, text) to authenticated;
grant execute on function public.settle_expense_flag(uuid, text) to authenticated;
grant execute on function public.get_group_ledger(uuid, uuid) to authenticated;
grant execute on function public.my_group_balances(uuid) to authenticated;
