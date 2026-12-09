-- S10-06 Admin finance (FR-22, doc 08 §4, SOURCE_BASELINE §6 "operator
-- reconciliation view"). Platform admins with a multi-factor session and a
-- stated reason read money totals (from the ledger only), orders and the
-- reconciliation queue, resolve queue items, set a shop's commission rate
-- (placeholder rates until the owner decides) and refund outside the shop's
-- window. Every write is audited. Test money only.

-- Totals per currency for a date range.
create or replace function public.admin_finance_summary(p_from date, p_to date, p_reason text)
returns table (currency text, paid_orders integer, gross_minor bigint, refunds_minor bigint,
               commission_minor bigint, seller_minor bigint, captured_minor bigint,
               open_reconciliation integer, refunds_processing integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  with l as (
    select x.currency,
           count(distinct x.order_id) filter (where x.entry_type = 'sale')::int as paid_orders,
           coalesce(sum(x.basis_minor) filter (where x.entry_type = 'sale'), 0)::bigint as gross,
           coalesce(-sum(x.basis_minor) filter (where x.entry_type = 'refund'), 0)::bigint as refunds,
           sum(x.commission_minor)::bigint as commission, sum(x.seller_minor)::bigint as seller
      from public.commission_ledger x
     where x.created_at >= p_from and x.created_at < p_to + 1
     group by x.currency),
  p as (
    select y.currency, sum(y.amount_minor)::bigint as captured
      from public.payments y
     where y.state = 'captured' and y.captured_at >= p_from and y.captured_at < p_to + 1
     group by y.currency)
  select coalesce(l.currency, p.currency), coalesce(l.paid_orders, 0), coalesce(l.gross, 0), coalesce(l.refunds, 0),
         coalesce(l.commission, 0), coalesce(l.seller, 0), coalesce(p.captured, 0),
         (select count(*)::int from public.payment_reconciliation r where r.state = 'open'),
         (select count(*)::int from public.refunds f where f.state = 'processing')
    from l full join p on p.currency = l.currency;
end;
$$;

-- Totals per shop for a date range, with the shop's current rate.
create or replace function public.admin_finance_by_shop(p_from date, p_to date, p_reason text)
returns table (shop_id uuid, shop_name text, currency text, paid_orders integer, gross_minor bigint,
               refunds_minor bigint, commission_minor bigint, seller_minor bigint, current_rate_bps integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select s.id, s.name, x.currency,
         count(distinct x.order_id) filter (where x.entry_type = 'sale')::int,
         coalesce(sum(x.basis_minor) filter (where x.entry_type = 'sale'), 0)::bigint,
         coalesce(-sum(x.basis_minor) filter (where x.entry_type = 'refund'), 0)::bigint,
         sum(x.commission_minor)::bigint, sum(x.seller_minor)::bigint,
         private.shop_rate_bps(s.id)
    from public.commission_ledger x join public.shops s on s.id = x.shop_id
   where x.created_at >= p_from and x.created_at < p_to + 1
   group by s.id, s.name, x.currency
   order by 5 desc
   limit 500;
end;
$$;

-- Orders across shops (newest first), with payments and refunds.
create or replace function public.admin_orders(p_state text, p_shop uuid, p_reason text)
returns table (id uuid, ref text, state text, shop_name text, total_minor bigint, currency text,
               created_at timestamptz, paid_at timestamptz, payments jsonb, refunds jsonb, detail jsonb)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select o.id, o.ref, o.state, s.name, o.total_minor, o.currency, o.created_at, o.paid_at,
         coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'provider', p.provider, 'provider_ref', p.provider_ref,
                    'state', p.state, 'amount_minor', p.amount_minor, 'captured_at', p.captured_at) order by p.created_at)
                     from public.payments p where p.order_id = o.id), '[]'::jsonb),
         coalesce((select jsonb_agg(jsonb_build_object('id', f.id, 'state', f.state, 'amount_minor', f.amount_minor,
                    'reason', f.reason, 'actor', f.actor, 'created_at', f.created_at) order by f.created_at)
                     from public.refunds f where f.order_id = o.id), '[]'::jsonb),
         private.order_json(o.id)
    from public.orders o join public.shops s on s.id = o.shop_id
   where (p_state is null or o.state = p_state) and (p_shop is null or o.shop_id = p_shop)
   order by o.created_at desc
   limit 200;
end;
$$;

create or replace function public.admin_reconciliation(p_state text, p_reason text)
returns table (id uuid, reason text, state text, provider text, provider_ref text, amount_minor bigint,
               currency text, order_id uuid, order_ref text, order_state text, order_total_minor bigint,
               resolution text, created_at timestamptz, resolved_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('admin', p_reason);
  return query
  select r.id, r.reason, r.state, r.provider, r.provider_ref, r.amount_minor, r.currency,
         o.id, o.ref, o.state, o.total_minor, r.resolution, r.created_at, r.resolved_at
    from public.payment_reconciliation r left join public.orders o on o.id = r.order_id
   where p_state is null or r.state = p_state
   order by r.created_at
   limit 500;
end;
$$;

-- Close a queue item with what was done (for example, refunded at the provider).
create or replace function public.admin_resolve_reconciliation(p_id uuid, p_resolution text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('admin', p_reason);
begin
  if p_resolution is null or char_length(btrim(p_resolution)) < 5 then
    raise exception 'describe what was done' using errcode = '22023';
  end if;
  update public.payment_reconciliation
     set state = 'resolved', resolution = btrim(p_resolution), resolved_by = v_uid, resolved_at = now()
   where id = p_id and state = 'open';
  if not found then
    raise exception 'open item not found' using errcode = 'P0002';
  end if;
  perform private.write_audit('reconciliation.resolve', 'payment_reconciliation', p_id::text, p_reason,
    jsonb_build_object('state', 'open'), jsonb_build_object('state', 'resolved', 'resolution', btrim(p_resolution)));
end;
$$;

-- Set a shop's agreed rate from now on (earlier orders keep theirs).
create or replace function public.admin_set_commission_rate(p_shop uuid, p_rate_bps integer, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_staff('admin', p_reason);
  v_before integer;
begin
  if not exists (select 1 from public.shops s where s.id = p_shop) then
    raise exception 'shop not found' using errcode = 'P0002';
  end if;
  if p_rate_bps is null or p_rate_bps not between 0 and 5000 then
    raise exception 'rate must be between 0 and 5000 basis points' using errcode = '22023';
  end if;
  v_before := private.shop_rate_bps(p_shop);
  insert into public.shop_commission_rates (shop_id, rate_bps, set_by, note) values (p_shop, p_rate_bps, v_uid, btrim(p_reason));
  perform private.write_audit('commission.set_rate', 'shop', p_shop::text, p_reason,
    jsonb_build_object('rate_bps', v_before), jsonb_build_object('rate_bps', p_rate_bps));
end;
$$;

-- Refund as KOOOI (outside the shop's window), through the same provider path.
create or replace function public.admin_refund(p_order uuid, p_items jsonb, p_reason text, p_restock boolean default false)
returns table (refund_id uuid, provider text, payment_id uuid, provider_ref text, amount_minor bigint, currency text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  r record;
begin
  perform private.require_staff('admin', p_reason);
  if not exists (select 1 from public.orders o where o.id = p_order) then
    raise exception 'order not found' using errcode = 'P0002';
  end if;
  select * into r from private.open_refund(p_order, p_items, p_reason, p_restock, 'admin');
  perform private.write_audit('order.refund', 'order', p_order::text, p_reason, null,
    jsonb_build_object('refund_id', r.refund_id, 'amount_minor', r.amount_minor, 'restock', coalesce(p_restock, false)));
  return query select r.refund_id, r.provider, r.payment_id, r.provider_ref, r.amount_minor, r.currency;
end;
$$;

revoke all on function public.admin_finance_summary(date, date, text) from public, anon;
revoke all on function public.admin_finance_by_shop(date, date, text) from public, anon;
revoke all on function public.admin_orders(text, uuid, text) from public, anon;
revoke all on function public.admin_reconciliation(text, text) from public, anon;
revoke all on function public.admin_resolve_reconciliation(uuid, text, text) from public, anon;
revoke all on function public.admin_set_commission_rate(uuid, integer, text) from public, anon;
revoke all on function public.admin_refund(uuid, jsonb, text, boolean) from public, anon;

grant execute on function public.admin_finance_summary(date, date, text) to authenticated;
grant execute on function public.admin_finance_by_shop(date, date, text) to authenticated;
grant execute on function public.admin_orders(text, uuid, text) to authenticated;
grant execute on function public.admin_reconciliation(text, text) to authenticated;
grant execute on function public.admin_resolve_reconciliation(uuid, text, text) to authenticated;
grant execute on function public.admin_set_commission_rate(uuid, integer, text) to authenticated;
grant execute on function public.admin_refund(uuid, jsonb, text, boolean) to authenticated;
