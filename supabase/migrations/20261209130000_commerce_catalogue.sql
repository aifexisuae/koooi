-- S10-01 Commerce catalogue and stock (FR-10, doc 03 commerce; SEC: RLS
-- default deny). No payments in the app (anglers pay the shop at pickup),
-- behind the commerce.orders flag, which
-- stays off until the owner enables it. Verified shops list products with
-- one or more variants; prices are integer minor units (paise for INR).
-- Stock lives in inventory (on_hand, reserved; reserved <= on_hand) and
-- every change is recorded in an append-only movement log. Managers write
-- products and prices; any shop staff can count stock in, but stock can
-- never drop below what is reserved for open checkouts. Shop A's staff can
-- never read or change shop B. Tables stay closed; everything goes through
-- these functions. Anglers see in stock / out of stock, never counts.

insert into public.feature_flags (key, enabled, description) values
  ('commerce.orders', false, 'Shop products and orders: reserve online, pay at the shop (no payments in the app)')
on conflict (key) do nothing;

create or replace function private.commerce_on()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.shops_on()
     and coalesce((select f.enabled from public.feature_flags f where f.key = 'commerce.orders'), false);
$$;

revoke all on function private.commerce_on() from public, anon, authenticated;

create table public.products (
  id            uuid primary key default gen_random_uuid(),
  shop_id       uuid not null references public.shops (id) on delete cascade,
  state         text not null default 'draft' check (state in ('draft', 'active', 'archived')),
  pickup        boolean not null default true,
  delivery      boolean not null default false,
  created_by    uuid references auth.users (id) on delete set null,
  published_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (pickup or delivery)
);

create index products_shop on public.products (shop_id, state);

create table public.product_translations (
  product_id   uuid not null references public.products (id) on delete cascade,
  locale       text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  name         text not null check (char_length(btrim(name)) between 2 and 120),
  description  text check (char_length(description) <= 2000),
  primary key (product_id, locale)
);

create table public.product_variants (
  id           uuid primary key default gen_random_uuid(),
  product_id   uuid not null references public.products (id) on delete cascade,
  label        text not null check (char_length(btrim(label)) between 1 and 60),
  sku          text check (sku ~ '^[A-Za-z0-9._-]{1,40}$'),
  price_minor  bigint not null check (price_minor between 1 and 100000000),
  currency     text not null default 'INR' check (currency ~ '^[A-Z]{3}$'),
  active       boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (product_id, label)
);

create unique index product_variants_sku on public.product_variants (product_id, sku) where sku is not null;

create table public.inventory (
  variant_id  uuid primary key references public.product_variants (id) on delete cascade,
  on_hand     integer not null default 0 check (on_hand >= 0),
  reserved    integer not null default 0 check (reserved >= 0),
  updated_at  timestamptz not null default now(),
  check (reserved <= on_hand)
);

create table public.inventory_movements (
  id          bigint generated always as identity primary key,
  variant_id  uuid not null references public.product_variants (id) on delete cascade,
  delta       integer not null check (delta <> 0),
  kind        text not null check (kind in ('count', 'reserve', 'release', 'sold', 'restock')),
  ref_id      uuid,
  note        text check (char_length(note) <= 200),
  by_user     uuid references auth.users (id) on delete set null,
  at          timestamptz not null default now()
);

create index inventory_movements_variant on public.inventory_movements (variant_id, at desc);

alter table public.products enable row level security;
alter table public.product_translations enable row level security;
alter table public.product_variants enable row level security;
alter table public.inventory enable row level security;
alter table public.inventory_movements enable row level security;

-- Append-only tables, even for definer functions. Trigger arguments name
-- user-reference columns that may only be cleared (set to null), so that
-- deleting an account (right to erasure) still works and leaves the record.
create or replace function private.no_update_delete()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_old jsonb;
  v_new jsonb;
  v_col text;
begin
  if tg_op = 'UPDATE' and tg_nargs > 0 then
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
    foreach v_col in array tg_argv loop
      if v_new -> v_col is distinct from v_old -> v_col and v_new -> v_col <> 'null'::jsonb then
        raise exception '% is append-only', tg_table_name using errcode = '42501';
      end if;
      v_old := v_old - v_col;
      v_new := v_new - v_col;
    end loop;
    if v_old = v_new then
      return new;
    end if;
  end if;
  raise exception '% is append-only', tg_table_name using errcode = '42501';
end;
$$;

revoke all on function private.no_update_delete() from public, anon, authenticated;

create trigger inventory_movements_append_only
  before update or delete on public.inventory_movements
  for each row execute function private.no_update_delete('by_user');

-- The shop that owns a product, or an error.
create or replace function private.product_shop(p_product uuid)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_shop uuid;
begin
  select p.shop_id into v_shop from public.products p where p.id = p_product;
  if v_shop is null then
    raise exception 'product not found' using errcode = 'P0002';
  end if;
  return v_shop;
end;
$$;

revoke all on function private.product_shop(uuid) from public, anon, authenticated;

-- Create or edit a product (managers). Texts: {"en": {"name", "description"}, ...}.
create or replace function public.save_product(
  p_shop uuid, p_product uuid, p_texts jsonb, p_pickup boolean default true, p_delivery boolean default false)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_shop(p_shop, 'manager');
  v_id uuid := p_product;
  v_locale text;
  v_text jsonb;
begin
  if jsonb_typeof(p_texts) <> 'object' or not exists (select 1 from jsonb_object_keys(p_texts)) then
    raise exception 'add a name in at least one language' using errcode = '22023';
  end if;
  if v_id is null then
    insert into public.products (shop_id, pickup, delivery, created_by)
    values (p_shop, coalesce(p_pickup, true), coalesce(p_delivery, false), v_uid)
    returning id into v_id;
  else
    update public.products
       set pickup = coalesce(p_pickup, true), delivery = coalesce(p_delivery, false), updated_at = now()
     where id = v_id and shop_id = p_shop and state <> 'archived';
    if not found then
      raise exception 'product not found' using errcode = 'P0002';
    end if;
    delete from public.product_translations where product_id = v_id;
  end if;
  for v_locale, v_text in select * from jsonb_each(p_texts) loop
    if coalesce(btrim(v_text ->> 'name'), '') <> '' then
      insert into public.product_translations (product_id, locale, name, description)
      values (v_id, v_locale, btrim(v_text ->> 'name'), nullif(btrim(v_text ->> 'description'), ''));
    end if;
  end loop;
  if not exists (select 1 from public.product_translations t where t.product_id = v_id) then
    raise exception 'add a name in at least one language' using errcode = '22023';
  end if;
  return v_id;
end;
$$;

-- Create or edit a variant (managers). New variants start with no stock.
create or replace function public.save_variant(
  p_product uuid, p_variant uuid, p_label text, p_price_minor bigint, p_sku text default null,
  p_active boolean default true)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop uuid := private.product_shop(p_product);
  v_id uuid := p_variant;
begin
  perform private.require_shop(v_shop, 'manager');
  if v_id is null then
    insert into public.product_variants (product_id, label, sku, price_minor, active)
    values (p_product, btrim(p_label), nullif(btrim(p_sku), ''), p_price_minor, coalesce(p_active, true))
    returning id into v_id;
    insert into public.inventory (variant_id) values (v_id);
  else
    update public.product_variants
       set label = btrim(p_label), sku = nullif(btrim(p_sku), ''), price_minor = p_price_minor,
           active = coalesce(p_active, true), updated_at = now()
     where id = v_id and product_id = p_product;
    if not found then
      raise exception 'variant not found' using errcode = 'P0002';
    end if;
  end if;
  return v_id;
end;
$$;

-- Publish (verified shop, ml + en names, an active variant) or archive.
create or replace function public.set_product_state(p_product uuid, p_state text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop uuid := private.product_shop(p_product);
begin
  perform private.require_shop(v_shop, 'manager');
  if p_state not in ('active', 'archived') then
    raise exception 'state must be active or archived' using errcode = '22023';
  end if;
  if p_state = 'active' then
    if not exists (select 1 from public.shops s where s.id = v_shop and s.state = 'verified') then
      raise exception 'only verified shops can sell products' using errcode = '42501';
    end if;
    if (select count(*) from public.product_translations t
         where t.product_id = p_product and t.locale in ('ml', 'en')) < 2 then
      raise exception 'add a Malayalam and an English name first' using errcode = '23514';
    end if;
    if not exists (select 1 from public.product_variants v where v.product_id = p_product and v.active) then
      raise exception 'add a price first' using errcode = '23514';
    end if;
  end if;
  update public.products
     set state = p_state, updated_at = now(),
         published_at = case when p_state = 'active' then coalesce(published_at, now()) else published_at end
   where id = p_product and state <> 'archived';
  if not found then
    raise exception 'archived products cannot change' using errcode = '23514';
  end if;
end;
$$;

-- Count stock in or out (any shop staff). Never below what open checkouts hold.
create or replace function public.adjust_stock(p_variant uuid, p_delta integer, p_note text default null)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop uuid;
  v_uid uuid;
  v_on_hand integer;
begin
  select p.shop_id into v_shop
    from public.product_variants v join public.products p on p.id = v.product_id
   where v.id = p_variant;
  if v_shop is null then
    raise exception 'variant not found' using errcode = 'P0002';
  end if;
  v_uid := private.require_shop(v_shop, 'counter');
  if p_delta is null or p_delta = 0 or abs(p_delta) > 100000 then
    raise exception 'change must be a non-zero whole number' using errcode = '22023';
  end if;
  update public.inventory
     set on_hand = on_hand + p_delta, updated_at = now()
   where variant_id = p_variant and on_hand + p_delta >= reserved
  returning on_hand into v_on_hand;
  if v_on_hand is null then
    raise exception 'stock cannot drop below what is reserved' using errcode = '23514';
  end if;
  insert into public.inventory_movements (variant_id, delta, kind, note, by_user)
  values (p_variant, p_delta, 'count', nullif(btrim(p_note), ''), v_uid);
  return v_on_hand;
end;
$$;

-- A shop's products for its staff, with texts, variants and stock.
create or replace function public.shop_products(p_shop uuid)
returns table (id uuid, state text, name text, texts jsonb, pickup boolean, delivery boolean,
               variants jsonb, updated_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'counter');
  return query
  select p.id, p.state,
         coalesce((select t.name from public.product_translations t where t.product_id = p.id and t.locale = 'en'),
                  (select t.name from public.product_translations t where t.product_id = p.id order by t.locale limit 1)),
         (select jsonb_object_agg(t.locale, jsonb_build_object('name', t.name, 'description', t.description))
            from public.product_translations t where t.product_id = p.id),
         p.pickup, p.delivery,
         coalesce((select jsonb_agg(jsonb_build_object(
                    'id', v.id, 'label', v.label, 'sku', v.sku, 'price_minor', v.price_minor,
                    'currency', v.currency, 'active', v.active,
                    'on_hand', i.on_hand, 'reserved', i.reserved) order by v.price_minor, v.label)
                     from public.product_variants v join public.inventory i on i.variant_id = v.id
                    where v.product_id = p.id), '[]'::jsonb),
         p.updated_at
    from public.products p
   where p.shop_id = p_shop
   order by case p.state when 'active' then 1 when 'draft' then 2 else 3 end, p.updated_at desc
   limit 500;
end;
$$;

-- Public catalogue (anyone, commerce on): active products of verified shops.
create or replace function public.list_products(
  p_locale text default 'ml', p_shop_slug text default null, p_product_id uuid default null)
returns table (id uuid, shop_id uuid, shop_slug text, shop_name text, name text, description text, text_locale text,
               pickup boolean, delivery boolean, variants jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, s.id, s.slug, s.name, tx.name, tx.description, tx.locale, p.pickup and s.pickup, p.delivery and s.delivery,
         (select jsonb_agg(jsonb_build_object(
                   'id', v.id, 'label', v.label, 'price_minor', v.price_minor, 'currency', v.currency,
                   'in_stock', i.on_hand - i.reserved > 0) order by v.price_minor, v.label)
            from public.product_variants v join public.inventory i on i.variant_id = v.id
           where v.product_id = p.id and v.active)
    from public.products p
    join public.shops s on s.id = p.shop_id
    cross join lateral (
      select t.locale, t.name, t.description from public.product_translations t
       where t.product_id = p.id
       order by (t.locale = p_locale) desc, (t.locale = 'en') desc, (t.locale = 'ml') desc
       limit 1) tx
   where private.commerce_on() and s.state = 'verified' and p.state = 'active'
     and exists (select 1 from public.product_variants v where v.product_id = p.id and v.active)
     and (p_shop_slug is null or s.slug = p_shop_slug)
     and (p_product_id is null or p.id = p_product_id)
   order by p.published_at desc
   limit 200;
$$;

revoke all on function public.save_product(uuid, uuid, jsonb, boolean, boolean) from public, anon;
revoke all on function public.save_variant(uuid, uuid, text, bigint, text, boolean) from public, anon;
revoke all on function public.set_product_state(uuid, text) from public, anon;
revoke all on function public.adjust_stock(uuid, integer, text) from public, anon;
revoke all on function public.shop_products(uuid) from public, anon;
revoke all on function public.list_products(text, text, uuid) from public;

grant execute on function public.save_product(uuid, uuid, jsonb, boolean, boolean) to authenticated;
grant execute on function public.save_variant(uuid, uuid, text, bigint, text, boolean) to authenticated;
grant execute on function public.set_product_state(uuid, text) to authenticated;
grant execute on function public.adjust_stock(uuid, integer, text) to authenticated;
grant execute on function public.shop_products(uuid) to authenticated;
grant execute on function public.list_products(text, text, uuid) to anon, authenticated;
