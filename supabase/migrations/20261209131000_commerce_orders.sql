-- S10-02 Orders: reserve online, pay at the shop (FR-10, doc 03 commerce,
-- SOURCE_BASELINE §6). Owner decision 9 Dec 2026: KOOOI launches free, so
-- no payments go through the app; the angler pays the shop at pickup.
-- Behind commerce.checkout (off). One shop per order, pickup only.
-- Placing an order is one server transaction: it checks the shop, products
-- and variants, snapshots names and prices, and holds stock with a
-- conditional update (reserved never exceeds on_hand), all or nothing. A
-- retry with the same client key returns the same order. Shop staff accept,
-- mark ready (which restarts the pickup window) and mark collected (the
-- stock is then sold), or decline with a reason. The buyer can cancel until
-- the order is ready. Orders not collected within commerce.pickup_days
-- (placeholder 3) expire. Held stock is released exactly once on decline,
-- cancel or expiry. Every state change is logged in an append-only
-- order_events table. Tables stay closed.

insert into public.app_config (key, value, value_type, is_public, description) values
  ('commerce.pickup_days', '3', 'integer', true,
   'Days an order waits for pickup before it expires (placeholder until the owner decides)'),
  ('commerce.max_order_lines', '20', 'integer', true, 'Most distinct items in one order')
on conflict (key) do nothing;

create or replace function private.config_int(p_key text, p_default integer)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select (c.value #>> '{}')::integer from public.app_config c
                    where c.key = p_key and c.value_type = 'integer'), p_default);
$$;

revoke all on function private.config_int(text, integer) from public, anon, authenticated;

create table public.orders (
  id              uuid primary key default gen_random_uuid(),
  ref             text not null unique,
  buyer_id        uuid references auth.users (id) on delete set null,
  shop_id         uuid not null references public.shops (id) on delete restrict,
  client_key      uuid not null,
  state           text not null default 'placed' check (state in (
                    'placed', 'accepted', 'ready', 'collected', 'declined', 'cancelled', 'expired')),
  fulfilment      text not null default 'pickup' check (fulfilment in ('pickup')),
  currency        text not null check (currency ~ '^[A-Z]{3}$'),
  subtotal_minor  bigint not null check (subtotal_minor > 0),
  discount_minor  bigint not null default 0 check (discount_minor >= 0),
  shipping_minor  bigint not null default 0 check (shipping_minor >= 0),
  total_minor     bigint not null check (total_minor > 0),
  expires_at      timestamptz not null,
  ready_at        timestamptz,
  closed_at       timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (buyer_id, client_key),
  check (total_minor = subtotal_minor - discount_minor + shipping_minor)
);

create index orders_buyer on public.orders (buyer_id, created_at desc);
create index orders_shop on public.orders (shop_id, state, created_at desc);
create index orders_open on public.orders (expires_at) where state in ('placed', 'accepted', 'ready');

create table public.order_items (
  id                uuid primary key default gen_random_uuid(),
  order_id          uuid not null references public.orders (id) on delete cascade,
  variant_id        uuid references public.product_variants (id) on delete set null,
  product_name      text not null,
  variant_label     text not null,
  unit_price_minor  bigint not null check (unit_price_minor > 0),
  qty               integer not null check (qty between 1 and 20),
  line_minor        bigint not null check (line_minor = unit_price_minor * qty),
  unique (order_id, variant_id)
);

create table public.reservations (
  order_id    uuid not null references public.orders (id) on delete cascade,
  variant_id  uuid not null references public.product_variants (id) on delete cascade,
  qty         integer not null check (qty > 0),
  state       text not null default 'held' check (state in ('held', 'released', 'sold')),
  expires_at  timestamptz not null,
  closed_at   timestamptz,
  primary key (order_id, variant_id)
);

create index reservations_held on public.reservations (expires_at) where state = 'held';

create table public.order_events (
  id          bigint generated always as identity primary key,
  order_id    uuid not null references public.orders (id) on delete cascade,
  from_state  text,
  to_state    text not null,
  actor       text not null check (actor in ('buyer', 'shop', 'system', 'admin')),
  by_user     uuid references auth.users (id) on delete set null,
  note        text check (char_length(note) <= 300),
  at          timestamptz not null default now()
);

create index order_events_order on public.order_events (order_id, at);

create trigger order_events_append_only
  before update or delete on public.order_events
  for each row execute function private.no_update_delete('by_user');

alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.reservations enable row level security;
alter table public.order_events enable row level security;

-- Move an order to a new state and log it. Caller has locked the row.
create or replace function private.order_transition(
  p_order uuid, p_from text[], p_to text, p_actor text, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_state text;
begin
  select o.state into v_state from public.orders o where o.id = p_order for update;
  if v_state is null then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  if not (v_state = any (p_from)) then
    raise exception 'order is % and cannot become %', v_state, p_to using errcode = '55000';
  end if;
  update public.orders
     set state = p_to, updated_at = now(),
         ready_at = case when p_to = 'ready' then now() else ready_at end,
         expires_at = case when p_to = 'ready'
                           then now() + make_interval(days => private.config_int('commerce.pickup_days', 3))
                           else expires_at end,
         closed_at = case when p_to in ('collected', 'declined', 'cancelled', 'expired') then now() else closed_at end
   where id = p_order;
  insert into public.order_events (order_id, from_state, to_state, actor, by_user, note)
  values (p_order, v_state, p_to, p_actor, auth.uid(), nullif(btrim(p_note), ''));
end;
$$;

-- Give back every held unit of an order (exactly once per reservation).
create or replace function private.release_holds(p_order uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r record;
begin
  for r in
    update public.reservations
       set state = 'released', closed_at = now()
     where order_id = p_order and state = 'held'
    returning variant_id, qty
  loop
    update public.inventory set reserved = reserved - r.qty, updated_at = now() where variant_id = r.variant_id;
    insert into public.inventory_movements (variant_id, delta, kind, ref_id)
    values (r.variant_id, -r.qty, 'release', p_order);
  end loop;
end;
$$;

-- Turn every hold of an order into a sale (on collection at the shop).
create or replace function private.sell_holds(p_order uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r record;
begin
  for r in
    update public.reservations
       set state = 'sold', closed_at = now()
     where order_id = p_order and state = 'held'
    returning variant_id, qty
  loop
    update public.inventory
       set on_hand = on_hand - r.qty, reserved = reserved - r.qty, updated_at = now()
     where variant_id = r.variant_id;
    insert into public.inventory_movements (variant_id, delta, kind, ref_id)
    values (r.variant_id, -r.qty, 'sold', p_order);
  end loop;
end;
$$;

revoke all on function private.order_transition(uuid, text[], text, text, text) from public, anon, authenticated;
revoke all on function private.release_holds(uuid) from public, anon, authenticated;
revoke all on function private.sell_holds(uuid) from public, anon, authenticated;

-- Place an order for one shop's items: [{"variant_id": uuid, "qty": int}, ...].
create or replace function public.place_order(p_shop uuid, p_items jsonb, p_client_key uuid)
returns table (order_id uuid, ref text, total_minor bigint, currency text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_order uuid;
  v_expires timestamptz := now() + make_interval(days => private.config_int('commerce.pickup_days', 3));
  v_lines integer;
  v_items jsonb;
  v_currencies integer;
  v_subtotal bigint;
  v_currency text;
  r record;
begin
  if v_uid is null then
    raise exception 'sign in to order' using errcode = '42501';
  end if;
  if not private.commerce_on() then
    raise exception 'ordering is not available' using errcode = '42501';
  end if;
  if p_client_key is null then
    raise exception 'client key required' using errcode = '22023';
  end if;

  -- Retries return the order already made for this key.
  return query
    select o.id, o.ref, o.total_minor, o.currency, o.expires_at
      from public.orders o where o.buyer_id = v_uid and o.client_key = p_client_key;
  if found then
    return;
  end if;

  if not exists (select 1 from public.shops s where s.id = p_shop and s.state = 'verified' and s.pickup) then
    raise exception 'this shop is not taking orders' using errcode = '42501';
  end if;
  if jsonb_typeof(p_items) <> 'array' then
    raise exception 'items must be a list' using errcode = '22023';
  end if;

  begin
    select coalesce(jsonb_agg(jsonb_build_object('variant_id', x.variant_id, 'qty', x.qty) order by x.variant_id), '[]'::jsonb)
      into v_items
      from (select (e ->> 'variant_id')::uuid as variant_id, sum((e ->> 'qty')::integer)::integer as qty
              from jsonb_array_elements(p_items) e
             group by 1) x;
  exception when invalid_text_representation or numeric_value_out_of_range then
    raise exception 'items are not valid' using errcode = '22023';
  end;

  v_lines := jsonb_array_length(v_items);
  if v_lines = 0 or v_lines > private.config_int('commerce.max_order_lines', 20) then
    raise exception 'add between 1 and % items', private.config_int('commerce.max_order_lines', 20) using errcode = '22023';
  end if;
  if exists (select 1 from jsonb_to_recordset(v_items) as l(variant_id uuid, qty integer) where l.variant_id is null or l.qty is null or l.qty not between 1 and 20) then
    raise exception 'each quantity must be between 1 and 20' using errcode = '22023';
  end if;
  if exists (
    select 1 from jsonb_to_recordset(v_items) as l(variant_id uuid, qty integer)
     where not exists (
       select 1 from public.product_variants v join public.products p on p.id = v.product_id
        where v.id = l.variant_id and v.active and p.state = 'active' and p.shop_id = p_shop and p.pickup)) then
    raise exception 'an item is no longer sold by this shop' using errcode = '22023';
  end if;
  select count(distinct v.currency), min(v.currency), sum(v.price_minor * l.qty)
    into v_currencies, v_currency, v_subtotal
    from jsonb_to_recordset(v_items) as l(variant_id uuid, qty integer) join public.product_variants v on v.id = l.variant_id;
  if v_currencies <> 1 then
    raise exception 'items must share one currency' using errcode = '22023';
  end if;

  insert into public.orders (ref, buyer_id, shop_id, client_key, currency, subtotal_minor, total_minor, expires_at)
  values ('K-' || private.human_code(8), v_uid, p_shop, p_client_key, v_currency, v_subtotal, v_subtotal, v_expires)
  returning id into v_order;

  -- Hold stock in a fixed order so concurrent checkouts cannot deadlock.
  for r in select l.variant_id, l.qty from jsonb_to_recordset(v_items) as l(variant_id uuid, qty integer) order by l.variant_id loop
    update public.inventory
       set reserved = reserved + r.qty, updated_at = now()
     where variant_id = r.variant_id and on_hand - reserved >= r.qty;
    if not found then
      raise exception 'not enough stock' using errcode = '23514', detail = r.variant_id::text;
    end if;
    insert into public.reservations (order_id, variant_id, qty, expires_at)
    values (v_order, r.variant_id, r.qty, v_expires);
    insert into public.inventory_movements (variant_id, delta, kind, ref_id, by_user)
    values (r.variant_id, r.qty, 'reserve', v_order, v_uid);
  end loop;

  insert into public.order_items (order_id, variant_id, product_name, variant_label, unit_price_minor, qty, line_minor)
  select v_order, v.id,
         coalesce((select t.name from public.product_translations t where t.product_id = v.product_id and t.locale = 'en'),
                  (select t.name from public.product_translations t where t.product_id = v.product_id order by t.locale limit 1)),
         v.label, v.price_minor, l.qty, v.price_minor * l.qty
    from jsonb_to_recordset(v_items) as l(variant_id uuid, qty integer) join public.product_variants v on v.id = l.variant_id;

  insert into public.order_events (order_id, to_state, actor, by_user)
  values (v_order, 'placed', 'buyer', v_uid);

  return query
    select o.id, o.ref, o.total_minor, o.currency, o.expires_at from public.orders o where o.id = v_order;
end;
$$;

-- The buyer cancels before the order is ready; held stock goes back.
create or replace function public.cancel_order(p_order uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not exists (
       select 1 from public.orders o where o.id = p_order and o.buyer_id = auth.uid()) then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  perform private.order_transition(p_order, array['placed', 'accepted'], 'cancelled', 'buyer');
  perform private.release_holds(p_order);
end;
$$;

-- Expiry worker (service role only): expire orders not collected in time
-- and release their stock. Safe to run often and concurrently.
create or replace function public.expire_orders(p_limit integer default 500)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order uuid;
  v_count integer := 0;
begin
  for v_order in
    select o.id from public.orders o
     where o.state in ('placed', 'accepted', 'ready') and o.expires_at <= now()
     order by o.expires_at
     limit least(greatest(coalesce(p_limit, 500), 1), 5000)
     for update skip locked
  loop
    perform private.order_transition(v_order, array['placed', 'accepted', 'ready'], 'expired', 'system');
    perform private.release_holds(v_order);
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

-- An order as JSON, for its buyer or its shop's staff.
create or replace function private.order_json(p_order uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', o.id, 'ref', o.ref, 'state', o.state, 'fulfilment', o.fulfilment, 'currency', o.currency,
    'subtotal_minor', o.subtotal_minor, 'discount_minor', o.discount_minor,
    'shipping_minor', o.shipping_minor, 'total_minor', o.total_minor,
    'expires_at', o.expires_at, 'ready_at', o.ready_at, 'created_at', o.created_at,
    'pay_at_shop', true,
    'shop', jsonb_build_object('id', s.id, 'slug', s.slug, 'name', s.name, 'address', s.address,
                               'phone', s.phone, 'hours', s.hours),
    'items', coalesce((select jsonb_agg(jsonb_build_object(
               'id', i.id, 'product_name', i.product_name, 'variant_label', i.variant_label,
               'unit_price_minor', i.unit_price_minor, 'qty', i.qty, 'line_minor', i.line_minor)
               order by i.product_name, i.variant_label)
               from public.order_items i where i.order_id = o.id), '[]'::jsonb),
    'events', coalesce((select jsonb_agg(jsonb_build_object('state', e.to_state, 'actor', e.actor, 'at', e.at)
               order by e.at, e.id)
               from public.order_events e where e.order_id = o.id), '[]'::jsonb))
    from public.orders o join public.shops s on s.id = o.shop_id
   where o.id = p_order;
$$;

revoke all on function private.order_json(uuid) from public, anon, authenticated;

-- The signed-in buyer's orders (newest first) or one of them.
create or replace function public.my_orders(p_order uuid default null)
returns setof jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.order_json(o.id)
    from public.orders o
   where o.buyer_id = auth.uid() and (p_order is null or o.id = p_order)
   order by o.created_at desc
   limit 100;
$$;

-- A shop's orders for its staff. Buyers appear by display name only.
create or replace function public.shop_orders(p_shop uuid, p_state text default null)
returns table (id uuid, ref text, state text, buyer_name text, total_minor bigint, currency text,
               item_count integer, created_at timestamptz, expires_at timestamptz, detail jsonb)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'counter');
  return query
  select o.id, o.ref, o.state,
         (select p.display_name from public.profiles p where p.id = o.buyer_id),
         o.total_minor, o.currency,
         (select coalesce(sum(i.qty), 0)::int from public.order_items i where i.order_id = o.id),
         o.created_at, o.expires_at, private.order_json(o.id)
    from public.orders o
   where o.shop_id = p_shop
     and (p_state is null or o.state = p_state)
   order by case o.state when 'placed' then 1 when 'accepted' then 2 when 'ready' then 3 else 4 end,
            o.created_at desc
   limit 200;
end;
$$;

-- Shop staff move an order along (accepted, ready, collected) or decline
-- it with a reason. Collection is when the angler pays and the stock is sold.
create or replace function public.set_order_state(p_order uuid, p_state text, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop uuid;
  v_from text[];
begin
  select o.shop_id into v_shop from public.orders o where o.id = p_order;
  if v_shop is null then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  perform private.require_shop(v_shop, 'counter');
  v_from := case p_state
              when 'accepted'  then array['placed']
              when 'ready'     then array['accepted']
              when 'collected' then array['ready']
              when 'declined'  then array['placed', 'accepted', 'ready']
            end;
  if v_from is null then
    raise exception 'state must be accepted, ready, collected or declined' using errcode = '22023';
  end if;
  if p_state = 'declined' and char_length(btrim(coalesce(p_note, ''))) < 3 then
    raise exception 'give the customer a reason' using errcode = '22023';
  end if;
  perform private.order_transition(p_order, v_from, p_state, 'shop', p_note);
  if p_state = 'collected' then
    perform private.sell_holds(p_order);
  elsif p_state = 'declined' then
    perform private.release_holds(p_order);
  end if;
end;
$$;

-- Orders across shops for platform admins (MFA, reason). Read only.
create or replace function public.admin_orders(p_state text, p_shop uuid, p_reason text)
returns table (id uuid, ref text, state text, shop_name text, total_minor bigint, currency text,
               created_at timestamptz, closed_at timestamptz, detail jsonb)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select o.id, o.ref, o.state, s.name, o.total_minor, o.currency, o.created_at, o.closed_at, private.order_json(o.id)
    from public.orders o join public.shops s on s.id = o.shop_id
   where (p_state is null or o.state = p_state) and (p_shop is null or o.shop_id = p_shop)
   order by o.created_at desc
   limit 200;
end;
$$;

-- Order counts per shop and state for admins (MFA, reason).
create or replace function public.admin_order_summary(p_from date, p_to date, p_reason text)
returns table (shop_id uuid, shop_name text, state text, orders integer, value_minor bigint, currency text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select s.id, s.name, o.state, count(*)::int, sum(o.total_minor)::bigint, o.currency
    from public.orders o join public.shops s on s.id = o.shop_id
   where o.created_at >= p_from and o.created_at < p_to + 1
   group by s.id, s.name, o.state, o.currency
   order by s.name, o.state
   limit 2000;
end;
$$;

revoke all on function public.place_order(uuid, jsonb, uuid) from public, anon;
revoke all on function public.cancel_order(uuid) from public, anon;
revoke all on function public.expire_orders(integer) from public, anon, authenticated;
revoke all on function public.admin_orders(text, uuid, text) from public, anon;
revoke all on function public.admin_order_summary(date, date, text) from public, anon;
revoke all on function public.my_orders(uuid) from public, anon;
revoke all on function public.shop_orders(uuid, text) from public, anon;
revoke all on function public.set_order_state(uuid, text, text) from public, anon;

grant execute on function public.place_order(uuid, jsonb, uuid) to authenticated;
grant execute on function public.cancel_order(uuid) to authenticated;
grant execute on function public.expire_orders(integer) to service_role;
grant execute on function public.admin_orders(text, uuid, text) to authenticated;
grant execute on function public.admin_order_summary(date, date, text) to authenticated;
grant execute on function public.my_orders(uuid) to authenticated;
grant execute on function public.shop_orders(uuid, text) to authenticated;
grant execute on function public.set_order_state(uuid, text, text) to authenticated;
