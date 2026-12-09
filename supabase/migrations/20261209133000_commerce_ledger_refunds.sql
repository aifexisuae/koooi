-- S10-04 Commission ledger and refunds (FR-10, doc 08 §4, SOURCE_BASELINE
-- §6). Test money only. PLACEHOLDER RULES until the owner decides them
-- (doc 08 §6): commission 500 bps (5%) of item price, shipping excluded,
-- no tax lines; refunds by shop managers within 7 days of payment, whole
-- units, never more than was paid.
--
-- Ledger: integer minor units and basis points. The rate is snapshotted per
-- order when it is paid (shop agreement, else the default) and commission is
-- rounded half up per item. A paid order writes one 'sale' row per item; a
-- refund writes 'refund' rows that reverse the commission in proportion, but
-- only after the provider confirms the refund. Rows are never changed.
-- Refunds go through the payments Edge Function (provider call) and a
-- verified provider event, the same path as payments. A fully refunded
-- order becomes 'refunded'. Restocking is the shop's choice per refund.

insert into public.app_config (key, value, value_type, is_public, description) values
  ('commerce.default_commission_bps', '500', 'integer', false,
   'Platform commission on item price in basis points (placeholder until the owner decides)'),
  ('commerce.refund_window_days', '7', 'integer', true,
   'Days after payment a shop can refund (placeholder until the owner decides)')
on conflict (key) do nothing;

alter table public.orders drop constraint orders_state_check;
alter table public.orders add constraint orders_state_check check (state in (
  'pending_payment', 'paid', 'accepted', 'ready', 'collected', 'cancelled', 'expired', 'refunded'));
alter table public.orders add column commission_bps integer check (commission_bps between 0 and 5000);

-- Per-shop agreed rate (admins set it; S10-06). Latest effective row wins.
create table public.shop_commission_rates (
  id              bigint generated always as identity primary key,
  shop_id         uuid not null references public.shops (id) on delete cascade,
  rate_bps        integer not null check (rate_bps between 0 and 5000),
  effective_from  timestamptz not null default now(),
  set_by          uuid references auth.users (id) on delete set null,
  note            text check (char_length(note) <= 300),
  created_at      timestamptz not null default now()
);

create index shop_commission_rates_shop on public.shop_commission_rates (shop_id, effective_from desc);

create table public.refunds (
  id            uuid primary key default gen_random_uuid(),
  order_id      uuid not null references public.orders (id) on delete restrict,
  payment_id    uuid not null references public.payments (id) on delete restrict,
  amount_minor  bigint not null check (amount_minor > 0),
  currency      text not null,
  reason        text not null check (char_length(btrim(reason)) between 3 and 300),
  restock       boolean not null default false,
  state         text not null default 'processing' check (state in ('processing', 'succeeded', 'failed')),
  provider_ref  text check (char_length(provider_ref) <= 100),
  actor         text not null check (actor in ('shop', 'admin')),
  requested_by  uuid references auth.users (id) on delete set null,
  created_at    timestamptz not null default now(),
  completed_at  timestamptz
);

create index refunds_order on public.refunds (order_id);

create table public.refund_items (
  refund_id      uuid not null references public.refunds (id) on delete cascade,
  order_item_id  uuid not null references public.order_items (id) on delete restrict,
  qty            integer not null check (qty > 0),
  amount_minor   bigint not null check (amount_minor > 0),
  primary key (refund_id, order_item_id)
);

create table public.commission_ledger (
  id              bigint generated always as identity primary key,
  shop_id         uuid not null references public.shops (id) on delete restrict,
  order_id        uuid not null references public.orders (id) on delete restrict,
  order_item_id   uuid not null references public.order_items (id) on delete restrict,
  refund_id       uuid references public.refunds (id) on delete restrict,
  entry_type      text not null check (entry_type in ('sale', 'refund')),
  currency        text not null,
  basis_minor     bigint not null,
  rate_bps        integer not null,
  commission_minor bigint not null,
  seller_minor    bigint not null,
  created_at      timestamptz not null default now(),
  check (seller_minor = basis_minor - commission_minor),
  check ((entry_type = 'sale') = (basis_minor > 0 and refund_id is null))
);

create index commission_ledger_shop on public.commission_ledger (shop_id, created_at);
create index commission_ledger_order on public.commission_ledger (order_id);

create trigger commission_ledger_append_only
  before update or delete on public.commission_ledger
  for each row execute function private.no_update_delete();
create trigger shop_commission_rates_append_only
  before update or delete on public.shop_commission_rates
  for each row execute function private.no_update_delete('set_by');

alter table public.shop_commission_rates enable row level security;
alter table public.refunds enable row level security;
alter table public.refund_items enable row level security;
alter table public.commission_ledger enable row level security;

-- Half-up commission on a basis (sign kept).
create or replace function private.commission_of(p_basis bigint, p_bps integer)
returns bigint
language sql
immutable
set search_path = ''
as $$
  select sign(p_basis)::bigint * ((abs(p_basis) * p_bps + 5000) / 10000);
$$;

create or replace function private.shop_rate_bps(p_shop uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select r.rate_bps from public.shop_commission_rates r
      where r.shop_id = p_shop and r.effective_from <= now()
      order by r.effective_from desc, r.id desc limit 1),
    private.config_int('commerce.default_commission_bps', 500));
$$;

-- Units of an order item already refunded or being refunded.
create or replace function private.refunded_qty(p_item uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(sum(ri.qty), 0)::integer
    from public.refund_items ri join public.refunds r on r.id = ri.refund_id
   where ri.order_item_id = p_item and r.state <> 'failed';
$$;

revoke all on function private.refunded_qty(uuid) from public, anon, authenticated;
revoke all on function private.commission_of(bigint, integer) from public, anon, authenticated;
revoke all on function private.shop_rate_bps(uuid) from public, anon, authenticated;

-- When an order becomes paid: snapshot the rate and write sale rows.
create or replace function private.on_order_paid()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_bps integer := private.shop_rate_bps(new.shop_id);
begin
  update public.orders set commission_bps = v_bps where id = new.id;
  insert into public.commission_ledger (shop_id, order_id, order_item_id, entry_type, currency, basis_minor,
                                        rate_bps, commission_minor, seller_minor)
  select new.shop_id, new.id, i.id, 'sale', new.currency, i.line_minor, v_bps,
         private.commission_of(i.line_minor, v_bps), i.line_minor - private.commission_of(i.line_minor, v_bps)
    from public.order_items i where i.order_id = new.id;
  return null;
end;
$$;

revoke all on function private.on_order_paid() from public, anon, authenticated;

create trigger orders_paid_ledger
  after update of state on public.orders
  for each row when (new.state = 'paid' and old.state = 'pending_payment')
  execute function private.on_order_paid();

-- A shop manager (or an admin, S10-06) asks for a refund. Items:
-- [{"item_id": uuid, "qty": int}, ...] or null for everything not yet
-- refunded. Returns what the Edge Function needs to call the provider.
create or replace function private.open_refund(
  p_order uuid, p_items jsonb, p_reason text, p_restock boolean, p_actor text)
returns table (refund_id uuid, provider text, payment_id uuid, provider_ref text, amount_minor bigint, currency text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.orders;
  v_pay public.payments;
  v_refund uuid;
  v_amount bigint;
  v_lines jsonb;
begin
  select * into v_order from public.orders o where o.id = p_order for update;
  if v_order.state not in ('paid', 'accepted', 'ready', 'collected') then
    raise exception 'only paid orders can be refunded' using errcode = '55000';
  end if;
  if p_actor = 'shop' and v_order.paid_at < now() - make_interval(days => private.config_int('commerce.refund_window_days', 7)) then
    raise exception 'the refund window has passed; ask KOOOI support' using errcode = '55000';
  end if;
  if exists (select 1 from public.refunds r where r.order_id = p_order and r.state = 'processing') then
    raise exception 'a refund for this order is already in progress' using errcode = '55000';
  end if;
  select * into v_pay from public.payments p where p.order_id = p_order and p.state = 'captured'
   order by p.captured_at limit 1;
  if v_pay.id is null then
    raise exception 'no captured payment for this order' using errcode = '55000';
  end if;
  if p_reason is null or char_length(btrim(p_reason)) < 3 then
    raise exception 'give a reason' using errcode = '22023';
  end if;

  -- Wanted units per item (all still-refundable units when p_items is null).
  begin
    select coalesce(jsonb_agg(jsonb_build_object('order_item_id', i.id, 'qty', w.qty,
                                                 'amount_minor', i.unit_price_minor * w.qty)), '[]'::jsonb)
      into v_lines
      from public.order_items i
      join (
        select (e ->> 'item_id')::uuid as item_id, sum((e ->> 'qty')::integer)::integer as qty
          from jsonb_array_elements(coalesce(p_items, '[]'::jsonb)) e group by 1
        union all
        select i2.id, (i2.qty - private.refunded_qty(i2.id))::integer
          from public.order_items i2 where p_items is null and i2.order_id = p_order
      ) w on w.item_id = i.id
     where i.order_id = p_order and w.qty > 0;
  exception when invalid_text_representation or numeric_value_out_of_range then
    raise exception 'items are not valid' using errcode = '22023';
  end;
  if jsonb_array_length(v_lines) = 0 then
    raise exception 'nothing to refund' using errcode = '22023';
  end if;
  if p_items is not null and jsonb_array_length(v_lines) <>
       (select count(distinct e ->> 'item_id') from jsonb_array_elements(p_items) e) then
    raise exception 'an item is not part of this order' using errcode = '22023';
  end if;
  if exists (
    select 1 from jsonb_to_recordset(v_lines) as l(order_item_id uuid, qty integer, amount_minor bigint)
      join public.order_items i on i.id = l.order_item_id
     where l.qty > i.qty - private.refunded_qty(i.id)) then
    raise exception 'cannot refund more than was paid' using errcode = '23514';
  end if;

  select sum(l.amount_minor) into v_amount from jsonb_to_recordset(v_lines) as l(order_item_id uuid, qty integer, amount_minor bigint);
  insert into public.refunds (order_id, payment_id, amount_minor, currency, reason, restock, actor, requested_by)
  values (p_order, v_pay.id, v_amount, v_order.currency, btrim(p_reason), coalesce(p_restock, false), p_actor, auth.uid())
  returning id into v_refund;
  insert into public.refund_items (refund_id, order_item_id, qty, amount_minor)
  select v_refund, l.order_item_id, l.qty, l.amount_minor from jsonb_to_recordset(v_lines) as l(order_item_id uuid, qty integer, amount_minor bigint);
  insert into public.order_events (order_id, from_state, to_state, actor, by_user, note)
  values (p_order, v_order.state, v_order.state, p_actor, auth.uid(), 'refund requested: ' || btrim(p_reason));

  return query select v_refund, v_pay.provider, v_pay.id, v_pay.provider_ref, v_amount, v_order.currency;
end;
$$;

revoke all on function private.open_refund(uuid, jsonb, text, boolean, text) from public, anon, authenticated;

create or replace function public.request_refund(
  p_order uuid, p_items jsonb, p_reason text, p_restock boolean default false)
returns table (refund_id uuid, provider text, payment_id uuid, provider_ref text, amount_minor bigint, currency text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop uuid;
begin
  select o.shop_id into v_shop from public.orders o where o.id = p_order;
  if v_shop is null then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  perform private.require_shop(v_shop, 'manager');
  return query select * from private.open_refund(p_order, p_items, p_reason, p_restock, 'shop');
end;
$$;

-- Provider confirms or fails a refund (service role, after signature check).
-- Returns: duplicate, refunded, failed or ignored.
create or replace function public.record_refund_event(
  p_provider text, p_event_id text, p_event_type text, p_refund uuid, p_provider_ref text,
  p_amount_minor bigint, p_digest text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event bigint;
  v_refund public.refunds;
  v_order public.orders;
  v_outcome text;
  r record;
begin
  insert into public.provider_events (provider, event_id, event_type, digest, outcome)
  values (p_provider, p_event_id, p_event_type, lower(p_digest), 'processing')
  on conflict (provider, event_id) do nothing
  returning id into v_event;
  if v_event is null then
    return 'duplicate';
  end if;

  select * into v_refund from public.refunds f where f.id = p_refund for update;
  if v_refund.id is null or v_refund.state <> 'processing'
     or not exists (select 1 from public.payments p where p.id = v_refund.payment_id and p.provider = p_provider) then
    v_outcome := 'ignored';
  elsif p_event_type = 'refund.failed' then
    update public.refunds set state = 'failed', completed_at = now(), provider_ref = coalesce(p_provider_ref, provider_ref)
     where id = v_refund.id;
    v_outcome := 'failed';
  elsif p_event_type = 'refund.succeeded' and p_amount_minor = v_refund.amount_minor then
    update public.refunds set state = 'succeeded', completed_at = now(), provider_ref = coalesce(p_provider_ref, provider_ref)
     where id = v_refund.id;
    select * into v_order from public.orders o where o.id = v_refund.order_id for update;
    -- Reverse commission per item in proportion to the refunded basis.
    insert into public.commission_ledger (shop_id, order_id, order_item_id, refund_id, entry_type, currency,
                                          basis_minor, rate_bps, commission_minor, seller_minor)
    select v_order.shop_id, v_order.id, ri.order_item_id, v_refund.id, 'refund', v_order.currency,
           -ri.amount_minor, v_order.commission_bps,
           private.commission_of(-ri.amount_minor, v_order.commission_bps),
           -ri.amount_minor - private.commission_of(-ri.amount_minor, v_order.commission_bps)
      from public.refund_items ri where ri.refund_id = v_refund.id;
    if v_refund.restock then
      for r in
        select i.variant_id, ri.qty from public.refund_items ri join public.order_items i on i.id = ri.order_item_id
         where ri.refund_id = v_refund.id and i.variant_id is not null
      loop
        update public.inventory set on_hand = on_hand + r.qty, updated_at = now() where variant_id = r.variant_id;
        insert into public.inventory_movements (variant_id, delta, kind, ref_id)
        values (r.variant_id, r.qty, 'restock', v_refund.id);
      end loop;
    end if;
    if (select coalesce(sum(f.amount_minor), 0) from public.refunds f
         where f.order_id = v_order.id and f.state = 'succeeded') >= v_order.total_minor then
      perform private.order_transition(v_order.id, array['paid', 'accepted', 'ready', 'collected'], 'refunded', 'provider');
    end if;
    v_outcome := 'refunded';
  elsif p_event_type = 'refund.succeeded' then
    -- Amount differs from what was asked: leave it processing for an admin.
    insert into public.payment_reconciliation (payment_id, order_id, provider, provider_ref, amount_minor, currency, reason)
    values (v_refund.payment_id, v_refund.order_id, p_provider, p_provider_ref, p_amount_minor, v_refund.currency, 'amount_mismatch');
    v_outcome := 'reconcile';
  else
    v_outcome := 'ignored';
  end if;

  update public.provider_events set outcome = v_outcome where id = v_event;
  return v_outcome;
end;
$$;

-- A shop's money summary for its staff (managers): gross, commission,
-- refunds and what the shop is owed, from the ledger only.
create or replace function public.shop_finance(p_shop uuid, p_from date, p_to date)
returns table (currency text, orders integer, gross_minor bigint, refunds_minor bigint,
               commission_minor bigint, seller_minor bigint)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'manager');
  return query
  select l.currency, count(distinct l.order_id)::int,
         coalesce(sum(l.basis_minor) filter (where l.entry_type = 'sale'), 0)::bigint,
         coalesce(-sum(l.basis_minor) filter (where l.entry_type = 'refund'), 0)::bigint,
         sum(l.commission_minor)::bigint, sum(l.seller_minor)::bigint
    from public.commission_ledger l
   where l.shop_id = p_shop and l.created_at >= p_from and l.created_at < p_to + 1
   group by l.currency;
end;
$$;

revoke all on function public.request_refund(uuid, jsonb, text, boolean) from public, anon;
revoke all on function public.record_refund_event(text, text, text, uuid, text, bigint, text) from public, anon, authenticated;
revoke all on function public.shop_finance(uuid, date, date) from public, anon;

grant execute on function public.request_refund(uuid, jsonb, text, boolean) to authenticated;
grant execute on function public.record_refund_event(text, text, text, uuid, text, bigint, text) to service_role;
grant execute on function public.shop_finance(uuid, date, date) to authenticated;
