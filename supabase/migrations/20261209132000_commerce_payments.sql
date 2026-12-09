-- S10-03 Test payments (FR-10, doc 06 payments, SOURCE_BASELINE §6). Test
-- money only: the provider is set in commerce.payment_provider and starts
-- as 'mock' (no external account). The buyer starts a payment for their own
-- unpaid order; the browser or app never marks anything paid. Provider
-- events reach record_payment_event only through the payments Edge
-- Function after its signature check (service role only). Each provider
-- event id is processed once; a second capture of the same payment changes
-- nothing. A capture that matches the order and arrives while its stock is
-- still held marks the order paid and turns holds into sales. A capture for
-- an expired or cancelled order, an unknown payment or a different amount
-- goes to the reconciliation queue for an admin (S10-06), never silently
-- dropped. No card details are stored; tables stay closed.

insert into public.app_config (key, value, value_type, is_public, description) values
  ('commerce.payment_provider', '"mock"', 'string', false,
   'Payment provider for checkout: mock (test only) until the owner approves a provider')
on conflict (key) do nothing;

create table public.payments (
  id            uuid primary key default gen_random_uuid(),
  order_id      uuid not null references public.orders (id) on delete restrict,
  provider      text not null check (provider ~ '^[a-z_]{2,20}$'),
  provider_ref  text check (char_length(provider_ref) <= 100),
  amount_minor  bigint not null check (amount_minor > 0),
  currency      text not null check (currency ~ '^[A-Z]{3}$'),
  fee_minor     bigint check (fee_minor >= 0),
  state         text not null default 'created' check (state in ('created', 'captured', 'failed')),
  created_at    timestamptz not null default now(),
  captured_at   timestamptz,
  updated_at    timestamptz not null default now(),
  unique (provider, provider_ref)
);

create index payments_order on public.payments (order_id, created_at desc);

create table public.provider_events (
  id            bigint generated always as identity primary key,
  provider      text not null,
  event_id      text not null check (char_length(event_id) between 1 and 200),
  event_type    text not null check (char_length(event_type) <= 60),
  payment_id    uuid references public.payments (id) on delete set null,
  digest        text not null check (digest ~ '^[0-9a-f]{64}$'),
  outcome       text not null,
  received_at   timestamptz not null default now(),
  unique (provider, event_id)
);

create table public.payment_reconciliation (
  id            uuid primary key default gen_random_uuid(),
  payment_id    uuid references public.payments (id) on delete set null,
  order_id      uuid references public.orders (id) on delete set null,
  provider      text not null,
  provider_ref  text,
  amount_minor  bigint,
  currency      text,
  reason        text not null check (reason in ('paid_after_expiry', 'amount_mismatch', 'unknown_payment')),
  state         text not null default 'open' check (state in ('open', 'resolved')),
  resolution    text check (char_length(resolution) <= 500),
  resolved_by   uuid references auth.users (id) on delete set null,
  resolved_at   timestamptz,
  created_at    timestamptz not null default now()
);

create index payment_reconciliation_open on public.payment_reconciliation (state, created_at);

-- Provider events are append-only: the only change allowed is writing the
-- outcome once, while the row is still 'processing'.
create or replace function private.provider_events_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and old.outcome = 'processing' and new.outcome <> 'processing'
     and (new.provider, new.event_id, new.event_type, new.digest, new.received_at)
         is not distinct from (old.provider, old.event_id, old.event_type, old.digest, old.received_at) then
    return new;
  end if;
  raise exception 'provider_events is append-only' using errcode = '42501';
end;
$$;

revoke all on function private.provider_events_guard() from public, anon, authenticated;

create trigger provider_events_append_only
  before update or delete on public.provider_events
  for each row execute function private.provider_events_guard();

alter table public.payments enable row level security;
alter table public.provider_events enable row level security;
alter table public.payment_reconciliation enable row level security;

-- The buyer starts (or resumes) paying for their own unpaid, unexpired order.
create or replace function public.start_payment(p_order uuid)
returns table (payment_id uuid, provider text, amount_minor bigint, currency text, order_ref text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.orders;
  v_provider text := coalesce((select c.value #>> '{}' from public.app_config c
                                where c.key = 'commerce.payment_provider'), 'mock');
  v_payment uuid;
begin
  if auth.uid() is null or not private.commerce_on() then
    raise exception 'checkout is not available' using errcode = '42501';
  end if;
  select * into v_order from public.orders o where o.id = p_order and o.buyer_id = auth.uid() for update;
  if v_order.id is null then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  if v_order.state <> 'pending_payment' or v_order.expires_at <= now() then
    raise exception 'this order can no longer be paid' using errcode = '55000';
  end if;
  select p.id into v_payment from public.payments p
   where p.order_id = p_order and p.state = 'created' and p.provider = v_provider
   order by p.created_at desc limit 1;
  if v_payment is null then
    insert into public.payments (order_id, provider, amount_minor, currency)
    values (p_order, v_provider, v_order.total_minor, v_order.currency)
    returning id into v_payment;
  end if;
  return query select v_payment, v_provider, v_order.total_minor, v_order.currency, v_order.ref;
end;
$$;

-- The Edge Function links its provider session to the payment (service role).
create or replace function public.link_payment_ref(p_payment uuid, p_provider_ref text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.payments set provider_ref = p_provider_ref, updated_at = now()
   where id = p_payment and state = 'created' and (provider_ref is null or provider_ref = p_provider_ref);
  if not found then
    raise exception 'payment not found or already linked' using errcode = 'P0002';
  end if;
end;
$$;

-- A provider event that the Edge Function has verified (service role only).
-- Returns: duplicate, paid, reconcile, failed or ignored.
create or replace function public.record_payment_event(
  p_provider text, p_event_id text, p_event_type text, p_payment uuid, p_provider_ref text,
  p_amount_minor bigint, p_currency text, p_digest text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event bigint;
  v_pay public.payments;
  v_order public.orders;
  v_outcome text;
  v_held integer;
begin
  insert into public.provider_events (provider, event_id, event_type, payment_id, digest, outcome)
  values (p_provider, p_event_id, p_event_type, null, lower(p_digest), 'processing')
  on conflict (provider, event_id) do nothing
  returning id into v_event;
  if v_event is null then
    return 'duplicate';
  end if;

  select * into v_pay from public.payments p
   where p.provider = p_provider
     and (p.id = p_payment or (p_provider_ref is not null and p.provider_ref = p_provider_ref))
   order by (p.id = p_payment) desc
   limit 1
   for update;

  if p_event_type = 'payment.failed' then
    if v_pay.id is not null and v_pay.state = 'created' then
      update public.payments set state = 'failed', updated_at = now() where id = v_pay.id;
      v_outcome := 'failed';
    else
      v_outcome := 'ignored';
    end if;
  elsif p_event_type <> 'payment.captured' then
    v_outcome := 'ignored';
  elsif v_pay.id is null then
    insert into public.payment_reconciliation (provider, provider_ref, amount_minor, currency, reason)
    values (p_provider, p_provider_ref, p_amount_minor, p_currency, 'unknown_payment');
    v_outcome := 'reconcile';
  elsif v_pay.state = 'captured' then
    v_outcome := 'duplicate';
  else
    update public.payments
       set state = 'captured', captured_at = now(), updated_at = now(),
           provider_ref = coalesce(provider_ref, p_provider_ref)
     where id = v_pay.id;
    select * into v_order from public.orders o where o.id = v_pay.order_id for update;
    select count(*) into v_held from public.reservations r where r.order_id = v_order.id and r.state = 'held';
    if p_amount_minor is distinct from v_order.total_minor or p_currency is distinct from v_order.currency then
      insert into public.payment_reconciliation (payment_id, order_id, provider, provider_ref, amount_minor, currency, reason)
      values (v_pay.id, v_order.id, p_provider, p_provider_ref, p_amount_minor, p_currency, 'amount_mismatch');
      v_outcome := 'reconcile';
    elsif v_order.state = 'pending_payment' and v_held > 0 then
      perform private.order_transition(v_order.id, array['pending_payment'], 'paid', 'provider');
      perform private.sell_holds(v_order.id);
      v_outcome := 'paid';
    else
      insert into public.payment_reconciliation (payment_id, order_id, provider, provider_ref, amount_minor, currency, reason)
      values (v_pay.id, v_order.id, p_provider, p_provider_ref, p_amount_minor, p_currency, 'paid_after_expiry');
      v_outcome := 'reconcile';
    end if;
  end if;

  -- The event row is append-only; its outcome is written once, here.
  update public.provider_events set outcome = v_outcome, payment_id = v_pay.id where id = v_event;
  return v_outcome;
end;
$$;

revoke all on function public.start_payment(uuid) from public, anon;
revoke all on function public.link_payment_ref(uuid, text) from public, anon, authenticated;
revoke all on function public.record_payment_event(text, text, text, uuid, text, bigint, text, text) from public, anon, authenticated;

grant execute on function public.start_payment(uuid) to authenticated;
grant execute on function public.link_payment_ref(uuid, text) to service_role;
grant execute on function public.record_payment_event(text, text, text, uuid, text, bigint, text, text) to service_role;
