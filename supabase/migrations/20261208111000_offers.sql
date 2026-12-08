-- S7-03/S7-04 Offers, claims and counter redemption (FR-10, FR-11).
-- Managers write offers in any of ml/en/hi/ar (ml and en needed to
-- publish), with price, validity window, stock indication, pickup/delivery,
-- terms and a sponsored label. Verified shops only publish. Anglers claim
-- an offer and get a short single-use code (stored as a hash; shown once,
-- re-issue rotates it). Counter staff redeem the code for their own shop
-- and may enter the purchase amount to verify a non-checkout sale. The
-- redeem is one conditional UPDATE, so concurrent attempts succeed once.
-- The funnel keeps clicks, claims, redemptions and verified purchases
-- apart: clicks never count as sales. Everything public needs the
-- shops.offers flag.

create table public.offers (
  id              uuid primary key default gen_random_uuid(),
  shop_id         uuid not null references public.shops (id) on delete cascade,
  state           text not null default 'draft' check (state in ('draft', 'published', 'archived')),
  price           numeric(10, 2) check (price >= 0),
  original_price  numeric(10, 2) check (original_price >= 0),
  starts_at       timestamptz not null default now(),
  ends_at         timestamptz not null,
  stock           text not null default 'in_stock' check (stock in ('in_stock', 'limited', 'out_of_stock')),
  fulfilment      text not null default 'pickup' check (fulfilment in ('pickup', 'delivery', 'both')),
  sponsored       boolean not null default false,
  max_claims      integer check (max_claims between 1 and 100000),
  claim_days      integer not null default 7 check (claim_days between 1 and 60),
  created_by      uuid references auth.users (id) on delete set null,
  published_at    timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check (ends_at > starts_at),
  check (ends_at <= starts_at + interval '180 days')
);

create index offers_shop on public.offers (shop_id, state);
create index offers_live on public.offers (state, ends_at);

create table public.offer_translations (
  offer_id  uuid not null references public.offers (id) on delete cascade,
  locale    text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  title     text not null check (char_length(btrim(title)) between 3 and 100),
  details   text check (char_length(details) <= 1000),
  terms     text check (char_length(terms) <= 1000),
  primary key (offer_id, locale)
);

create table public.offer_claims (
  id              uuid primary key default gen_random_uuid(),
  offer_id        uuid not null references public.offers (id) on delete cascade,
  shop_id         uuid not null references public.shops (id) on delete cascade,
  user_id         uuid references auth.users (id) on delete set null,
  code_hash       bytea not null unique,
  code_hint       text not null check (code_hint ~ '^[A-Z0-9]{2}$'),
  state           text not null default 'claimed' check (state in ('claimed', 'redeemed', 'cancelled')),
  expires_at      timestamptz not null,
  redeemed_at     timestamptz,
  redeemed_by     uuid references auth.users (id) on delete set null,
  purchase_amount numeric(10, 2) check (purchase_amount >= 0 and purchase_amount <= 1000000),
  created_at      timestamptz not null default now()
);

create index offer_claims_user on public.offer_claims (user_id, created_at desc);
create index offer_claims_offer on public.offer_claims (offer_id, state);
create index offer_claims_shop on public.offer_claims (shop_id, redeemed_at desc);

-- Clicks per offer per day; counted apart from claims and redemptions.
create table public.offer_clicks (
  offer_id  uuid not null references public.offers (id) on delete cascade,
  day       date not null default current_date,
  clicks    integer not null default 0,
  primary key (offer_id, day)
);

-- Failed redeem attempts per shop, to stop code guessing at the counter.
create table private.redeem_failures (
  shop_id   uuid not null references public.shops (id) on delete cascade,
  at        timestamptz not null default now()
);
create index redeem_failures_shop on private.redeem_failures (shop_id, at desc);

alter table public.offers enable row level security;
alter table public.offer_translations enable row level security;
alter table public.offer_claims enable row level security;
alter table public.offer_clicks enable row level security;

-- Live = flag on, shop verified, offer published and inside its window.
create or replace function private.offer_live(p_offer uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.shops_on() and exists (
    select 1 from public.offers o join public.shops s on s.id = o.shop_id
     where o.id = p_offer and o.state = 'published' and s.state = 'verified'
       and now() >= o.starts_at and now() < o.ends_at);
$$;

revoke all on function private.offer_live(uuid) from public, anon, authenticated;

-- Create or edit an offer (managers). Texts: {"en": {"title", "details", "terms"}, ...}.
-- Editing a published offer keeps it published.
create or replace function public.save_offer(
  p_shop uuid, p_offer uuid, p_texts jsonb, p_price numeric, p_original_price numeric,
  p_starts_at timestamptz, p_ends_at timestamptz, p_stock text, p_fulfilment text,
  p_sponsored boolean, p_max_claims integer, p_claim_days integer default 7)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_shop(p_shop, 'manager');
  v_id uuid := p_offer;
  v_locale text;
  v_text jsonb;
begin
  if jsonb_typeof(p_texts) <> 'object' or not exists (select 1 from jsonb_object_keys(p_texts)) then
    raise exception 'add a title in at least one language' using errcode = '22023';
  end if;
  if v_id is null then
    insert into public.offers (shop_id, price, original_price, starts_at, ends_at, stock, fulfilment,
                               sponsored, max_claims, claim_days, created_by)
    values (p_shop, p_price, p_original_price, coalesce(p_starts_at, now()), p_ends_at,
            coalesce(p_stock, 'in_stock'), coalesce(p_fulfilment, 'pickup'), coalesce(p_sponsored, false),
            p_max_claims, coalesce(p_claim_days, 7), v_uid)
    returning id into v_id;
  else
    update public.offers
       set price = p_price, original_price = p_original_price, starts_at = coalesce(p_starts_at, starts_at),
           ends_at = p_ends_at, stock = coalesce(p_stock, 'in_stock'), fulfilment = coalesce(p_fulfilment, 'pickup'),
           sponsored = coalesce(p_sponsored, false), max_claims = p_max_claims,
           claim_days = coalesce(p_claim_days, 7), updated_at = now()
     where id = v_id and shop_id = p_shop and state <> 'archived';
    if not found then
      raise exception 'offer not found' using errcode = 'P0002';
    end if;
    delete from public.offer_translations where offer_id = v_id;
  end if;
  for v_locale, v_text in select * from jsonb_each(p_texts) loop
    if coalesce(btrim(v_text ->> 'title'), '') <> '' then
      insert into public.offer_translations (offer_id, locale, title, details, terms)
      values (v_id, v_locale, btrim(v_text ->> 'title'), nullif(btrim(v_text ->> 'details'), ''),
              nullif(btrim(v_text ->> 'terms'), ''));
    end if;
  end loop;
  if not exists (select 1 from public.offer_translations t where t.offer_id = v_id) then
    raise exception 'add a title in at least one language' using errcode = '22023';
  end if;
  return v_id;
end;
$$;

-- Publish (verified shop, ml + en titles, still running) or archive.
create or replace function public.set_offer_state(p_offer uuid, p_state text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_offer public.offers;
begin
  select * into v_offer from public.offers where id = p_offer for update;
  if v_offer.id is null then
    raise exception 'offer not found' using errcode = 'P0002';
  end if;
  perform private.require_shop(v_offer.shop_id, 'manager');
  if p_state = 'published' then
    if (select s.state from public.shops s where s.id = v_offer.shop_id) <> 'verified' then
      raise exception 'shop is not verified yet' using errcode = '42501';
    end if;
    if (select count(*) from public.offer_translations t
         where t.offer_id = p_offer and t.locale in ('ml', 'en')) < 2 then
      raise exception 'add the title in Malayalam and English' using errcode = '23514';
    end if;
    if v_offer.ends_at <= now() then
      raise exception 'offer has ended' using errcode = '22023';
    end if;
    update public.offers set state = 'published', published_at = coalesce(published_at, now()), updated_at = now()
     where id = p_offer;
  elsif p_state = 'archived' then
    update public.offers set state = 'archived', updated_at = now() where id = p_offer;
  else
    raise exception 'state must be published or archived' using errcode = '22023';
  end if;
end;
$$;

-- An offer for its staff, with all language texts.
create or replace function public.shop_offers(p_shop uuid)
returns table (id uuid, state text, title text, texts jsonb, price numeric, original_price numeric,
               starts_at timestamptz, ends_at timestamptz, stock text, fulfilment text, sponsored boolean,
               max_claims integer, claim_days integer, claims integer, redemptions integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'counter');
  return query
  select o.id, o.state,
         coalesce((select t.title from public.offer_translations t where t.offer_id = o.id and t.locale = 'en'),
                  (select t.title from public.offer_translations t where t.offer_id = o.id order by t.locale limit 1)),
         (select jsonb_object_agg(t.locale, jsonb_build_object('title', t.title, 'details', t.details, 'terms', t.terms))
            from public.offer_translations t where t.offer_id = o.id),
         o.price, o.original_price, o.starts_at, o.ends_at, o.stock, o.fulfilment, o.sponsored,
         o.max_claims, o.claim_days,
         (select count(*)::int from public.offer_claims c where c.offer_id = o.id),
         (select count(*)::int from public.offer_claims c where c.offer_id = o.id and c.state = 'redeemed')
    from public.offers o
   where o.shop_id = p_shop
   order by case o.state when 'published' then 1 when 'draft' then 2 else 3 end, o.ends_at desc
   limit 200;
end;
$$;

-- Public offers (anyone, flag on): live offers of verified shops.
create or replace function public.list_offers(
  p_locale text default 'ml', p_region_code text default null, p_shop_slug text default null,
  p_offer_id uuid default null)
returns table (id uuid, shop_slug text, shop_name text, district_code text, district_name text,
               title text, details text, terms text, text_locale text, price numeric, original_price numeric,
               starts_at timestamptz, ends_at timestamptz, stock text, fulfilment text, sponsored boolean,
               sold_out boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select o.id, s.slug, s.name, r.code, coalesce(rt.name, ren.name),
         tx.title, tx.details, tx.terms, tx.locale, o.price, o.original_price, o.starts_at, o.ends_at,
         o.stock, o.fulfilment, o.sponsored,
         o.stock = 'out_of_stock' or (o.max_claims is not null and
           (select count(*) from public.offer_claims c where c.offer_id = o.id and c.state <> 'cancelled') >= o.max_claims)
    from public.offers o
    join public.shops s on s.id = o.shop_id
    join public.regions r on r.id = s.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
    cross join lateral (
      select t.locale, t.title, t.details, t.terms from public.offer_translations t
       where t.offer_id = o.id
       order by (t.locale = p_locale) desc, (t.locale = 'en') desc, (t.locale = 'ml') desc
       limit 1) tx
   where private.shops_on() and s.state = 'verified' and o.state = 'published'
     and now() >= o.starts_at and now() < o.ends_at
     and (p_region_code is null or r.code = p_region_code)
     and (p_shop_slug is null or s.slug = p_shop_slug)
     and (p_offer_id is null or o.id = p_offer_id)
   order by o.sponsored desc, o.published_at desc
   limit 200;
$$;

-- Count a click (anyone). Never treated as a sale.
create or replace function public.record_offer_click(p_offer uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.offer_live(p_offer) then
    return;
  end if;
  insert into public.offer_clicks (offer_id, day, clicks) values (p_offer, current_date, 1)
  on conflict (offer_id, day) do update set clicks = public.offer_clicks.clicks + 1;
end;
$$;

-- Claim a live offer. Returns the code once. One open claim per member per
-- offer; the offer row is locked so max_claims is never exceeded.
create or replace function public.claim_offer(p_offer uuid)
returns table (claim_id uuid, code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_offer public.offers;
  v_code text := private.human_code(8);
  v_id uuid;
  v_exp timestamptz;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select * into v_offer from public.offers where id = p_offer for update;
  if v_offer.id is null or not private.offer_live(p_offer) then
    raise exception 'offer not available' using errcode = 'P0002';
  end if;
  if v_offer.stock = 'out_of_stock' then
    raise exception 'out of stock' using errcode = '54000';
  end if;
  if exists (select 1 from public.offer_claims c where c.offer_id = p_offer and c.user_id = v_uid and c.state <> 'cancelled') then
    raise exception 'already claimed' using errcode = '23505';
  end if;
  if v_offer.max_claims is not null and
     (select count(*) from public.offer_claims c where c.offer_id = p_offer and c.state <> 'cancelled') >= v_offer.max_claims then
    raise exception 'all claimed' using errcode = '54000';
  end if;
  v_exp := least(v_offer.ends_at, now() + make_interval(days => v_offer.claim_days));
  insert into public.offer_claims (offer_id, shop_id, user_id, code_hash, code_hint, expires_at)
  values (p_offer, v_offer.shop_id, v_uid, private.code_hash(v_code), right(v_code, 2), v_exp)
  returning id into v_id;
  return query select v_id, v_code, v_exp;
end;
$$;

-- A new code for one of my open claims (the old one stops working).
create or replace function public.reissue_claim_code(p_claim uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_code text := private.human_code(8);
begin
  update public.offer_claims
     set code_hash = private.code_hash(v_code), code_hint = right(v_code, 2)
   where id = p_claim and user_id = (select auth.uid()) and state = 'claimed' and expires_at > now();
  if not found then
    raise exception 'claim not found' using errcode = 'P0002';
  end if;
  return v_code;
end;
$$;

-- My claims: status only; codes are never stored in clear.
create or replace function public.my_claims(p_locale text default 'ml')
returns table (id uuid, offer_id uuid, shop_name text, shop_slug text, title text, state text,
               code_hint text, expires_at timestamptz, redeemed_at timestamptz, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select c.id, c.offer_id, s.name, s.slug,
         (select t.title from public.offer_translations t where t.offer_id = c.offer_id
           order by (t.locale = p_locale) desc, (t.locale = 'en') desc limit 1),
         case when c.state = 'claimed' and c.expires_at <= now() then 'expired' else c.state end,
         c.code_hint, c.expires_at, c.redeemed_at, c.created_at
    from public.offer_claims c
    join public.shops s on s.id = c.shop_id
   where c.user_id = (select auth.uid())
   order by c.created_at desc
   limit 100;
$$;

create or replace function public.cancel_claim(p_claim uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.offer_claims set state = 'cancelled'
   where id = p_claim and user_id = (select auth.uid()) and state = 'claimed';
  if not found then
    raise exception 'claim not found' using errcode = 'P0002';
  end if;
end;
$$;

-- Counter redemption for the caller's own shop. One conditional UPDATE:
-- concurrent attempts with the same code succeed exactly once. A wrong
-- code returns ok = false (not an error, so the failure is kept); after 20
-- failed codes in 10 minutes the shop's counter pauses.
create or replace function public.redeem_claim(p_shop uuid, p_code text, p_purchase_amount numeric default null)
returns table (ok boolean, claim_id uuid, title text, redeemed_at timestamptz, purchase_amount numeric)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_shop(p_shop, 'counter');
  v_claim public.offer_claims;
begin
  if (select s.state from public.shops s where s.id = p_shop) <> 'verified' or not private.shops_on() then
    raise exception 'shop is not active' using errcode = '42501';
  end if;
  if (select count(*) from private.redeem_failures f
       where f.shop_id = p_shop and f.at > now() - interval '10 minutes') >= 20 then
    raise exception 'too many wrong codes, wait a few minutes' using errcode = '54000';
  end if;
  update public.offer_claims c
     set state = 'redeemed', redeemed_at = now(), redeemed_by = v_uid, purchase_amount = p_purchase_amount
   where c.code_hash = private.code_hash(p_code) and c.shop_id = p_shop
     and c.state = 'claimed' and c.expires_at > now()
     and exists (select 1 from public.offers o where o.id = c.offer_id and o.state = 'published')
  returning * into v_claim;
  if v_claim.id is null then
    insert into private.redeem_failures (shop_id) values (p_shop);
    return query select false, null::uuid, null::text, null::timestamptz, null::numeric;
    return;
  end if;
  return query
  select true, v_claim.id,
         (select t.title from public.offer_translations t where t.offer_id = v_claim.offer_id
           order by (t.locale = 'en') desc limit 1),
         v_claim.redeemed_at, v_claim.purchase_amount;
end;
$$;

-- Funnel per offer for a date range: clicks, claims, redemptions and the
-- merchant-verified purchase total, each counted on its own.
create or replace function public.shop_dashboard(p_shop uuid, p_from date, p_to date)
returns table (offer_id uuid, title text, clicks integer, claims integer, redemptions integer,
               verified_purchases integer, purchase_total numeric)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'manager');
  return query
  select o.id,
         (select t.title from public.offer_translations t where t.offer_id = o.id order by (t.locale = 'en') desc limit 1),
         coalesce((select sum(k.clicks)::int from public.offer_clicks k
                    where k.offer_id = o.id and k.day between p_from and p_to), 0),
         (select count(*)::int from public.offer_claims c
           where c.offer_id = o.id and c.created_at::date between p_from and p_to),
         (select count(*)::int from public.offer_claims c
           where c.offer_id = o.id and c.state = 'redeemed' and c.redeemed_at::date between p_from and p_to),
         (select count(*)::int from public.offer_claims c
           where c.offer_id = o.id and c.state = 'redeemed' and c.purchase_amount is not null
             and c.redeemed_at::date between p_from and p_to),
         coalesce((select sum(c.purchase_amount) from public.offer_claims c
           where c.offer_id = o.id and c.state = 'redeemed' and c.redeemed_at::date between p_from and p_to), 0)
    from public.offers o
   where o.shop_id = p_shop
   order by o.created_at desc;
end;
$$;

-- Redemption rows for CSV export. No member identity.
create or replace function public.shop_redemptions(p_shop uuid, p_from date, p_to date)
returns table (redeemed_at timestamptz, offer_title text, code_hint text, purchase_amount numeric, staff_name text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_shop(p_shop, 'manager');
  return query
  select c.redeemed_at,
         (select t.title from public.offer_translations t where t.offer_id = c.offer_id order by (t.locale = 'en') desc limit 1),
         c.code_hint, c.purchase_amount, p.display_name
    from public.offer_claims c
    left join public.profiles p on p.id = c.redeemed_by
   where c.shop_id = p_shop and c.state = 'redeemed' and c.redeemed_at::date between p_from and p_to
   order by c.redeemed_at desc
   limit 5000;
end;
$$;

-- The directory now counts live offers.
create or replace function public.list_shops(p_locale text default 'ml', p_region_code text default null)
returns table (slug text, name text, about text, district_code text, district_name text,
               address text, hours text, pickup boolean, delivery boolean, live_offers integer)
language sql
stable
security definer
set search_path = ''
as $$
  select s.slug, s.name, s.about, r.code, coalesce(rt.name, ren.name), s.address, s.hours,
         s.pickup, s.delivery,
         (select count(*)::int from public.offers o
           where o.shop_id = s.id and o.state = 'published' and now() >= o.starts_at and now() < o.ends_at)
    from public.shops s
    join public.regions r on r.id = s.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where private.shops_on() and s.state = 'verified'
     and (p_region_code is null or r.code = p_region_code)
   order by s.name
   limit 200;
$$;

revoke all on function public.save_offer(uuid, uuid, jsonb, numeric, numeric, timestamptz, timestamptz, text, text, boolean, integer, integer) from public, anon;
revoke all on function public.set_offer_state(uuid, text) from public, anon;
revoke all on function public.shop_offers(uuid) from public, anon;
revoke all on function public.list_offers(text, text, text, uuid) from public;
revoke all on function public.record_offer_click(uuid) from public;
revoke all on function public.claim_offer(uuid) from public, anon;
revoke all on function public.reissue_claim_code(uuid) from public, anon;
revoke all on function public.my_claims(text) from public, anon;
revoke all on function public.cancel_claim(uuid) from public, anon;
revoke all on function public.redeem_claim(uuid, text, numeric) from public, anon;
revoke all on function public.shop_dashboard(uuid, date, date) from public, anon;
revoke all on function public.shop_redemptions(uuid, date, date) from public, anon;
grant execute on function public.save_offer(uuid, uuid, jsonb, numeric, numeric, timestamptz, timestamptz, text, text, boolean, integer, integer) to authenticated;
grant execute on function public.set_offer_state(uuid, text) to authenticated;
grant execute on function public.shop_offers(uuid) to authenticated;
grant execute on function public.list_offers(text, text, text, uuid) to anon, authenticated;
grant execute on function public.record_offer_click(uuid) to anon, authenticated;
grant execute on function public.claim_offer(uuid) to authenticated;
grant execute on function public.reissue_claim_code(uuid) to authenticated;
grant execute on function public.my_claims(text) to authenticated;
grant execute on function public.cancel_claim(uuid) to authenticated;
grant execute on function public.redeem_claim(uuid, text, numeric) to authenticated;
grant execute on function public.shop_dashboard(uuid, date, date) to authenticated;
grant execute on function public.shop_redemptions(uuid, date, date) to authenticated;
