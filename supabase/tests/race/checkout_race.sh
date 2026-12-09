#!/usr/bin/env bash
# S10-02 exit gate (FR-10, stock race): 50 buyers check out 1 unit each at
# once against 5 in stock. Exactly 5 checkouts must succeed and reserved
# must end at 5 (never above on_hand). Runs against the LOCAL stack only
# (CI), with synthetic data that it removes afterwards.
set -euo pipefail
DB="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB" in *127.0.0.1*|*localhost*) ;; *) echo "refusing non-local database" >&2; exit 2 ;; esac

SHOP=00000000-0000-4000-b100-000000000001
OWNER=00000000-0000-4000-b100-0000000000a1
PRODUCT=00000000-0000-4000-b100-000000000002
VARIANT=00000000-0000-4000-b100-000000000003

psql "$DB" -v ON_ERROR_STOP=1 -q <<SQL
insert into auth.users (id, email, aud, role) values ('$OWNER', 'race-owner@example.test', 'authenticated', 'authenticated');
insert into auth.users (id, email, aud, role)
  select ('00000000-0000-4000-b101-' || lpad(i::text, 12, '0'))::uuid, 'race-buyer-' || i || '@example.test',
         'authenticated', 'authenticated'
    from generate_series(1, 50) i;
insert into public.shops (id, slug, name, region_id, address, state)
  values ('$SHOP', 'race-checkout-shop', 'Race Shop', (select id from public.regions where code = 'IN-KL-EKM'), 'Test address 1', 'verified');
insert into public.shop_staff (shop_id, user_id, role) values ('$SHOP', '$OWNER', 'owner');
insert into public.products (id, shop_id, state) values ('$PRODUCT', '$SHOP', 'active');
insert into public.product_translations (product_id, locale, name) values ('$PRODUCT', 'en', 'Race lure');
insert into public.product_variants (id, product_id, label, price_minor) values ('$VARIANT', '$PRODUCT', 'One', 10000);
insert into public.inventory (variant_id, on_hand) values ('$VARIANT', 5);
update public.feature_flags set enabled = true where key in ('shops.offers', 'commerce.checkout');
SQL

out=$(mktemp -d)
for i in $(seq 1 50); do
  BUYER="00000000-0000-4000-b101-$(printf '%012d' "$i")"
  psql "$DB" -Atq -c "begin; set local role authenticated;
    select set_config('request.jwt.claims', '{\"sub\":\"$BUYER\",\"role\":\"authenticated\",\"aal\":\"aal1\"}', true);
    select 'won' from public.checkout('$SHOP', '[{\"variant_id\":\"$VARIANT\",\"qty\":1}]', gen_random_uuid()); commit;" >"$out/$i" 2>&1 &
done
wait

wins=$(cat "$out"/* | grep -cx 'won' || true)
reserved=$(psql "$DB" -Atq -c "select reserved from public.inventory where variant_id = '$VARIANT'")
orders=$(psql "$DB" -Atq -c "select count(*) from public.orders where shop_id = '$SHOP'")

# Order events and stock movements are append-only, so the cleanup skips
# triggers; foreign-key cascades are triggers too, so delete child rows first.
psql "$DB" -v ON_ERROR_STOP=1 -q <<SQL
set session_replication_role = replica;
update public.feature_flags set enabled = false where key in ('shops.offers', 'commerce.checkout');
delete from public.order_events where order_id in (select id from public.orders where shop_id = '$SHOP');
delete from public.reservations where order_id in (select id from public.orders where shop_id = '$SHOP');
delete from public.order_items where order_id in (select id from public.orders where shop_id = '$SHOP');
delete from public.orders where shop_id = '$SHOP';
delete from public.inventory_movements where variant_id = '$VARIANT';
delete from public.inventory where variant_id = '$VARIANT';
delete from public.product_variants where id = '$VARIANT';
delete from public.product_translations where product_id = '$PRODUCT';
delete from public.products where id = '$PRODUCT';
delete from public.shop_staff where shop_id = '$SHOP';
delete from public.shops where id = '$SHOP';
set session_replication_role = origin;
delete from auth.users where email like 'race-%@example.test';
SQL

echo "successful checkouts: $wins of 50 attempts; reserved: $reserved; orders: $orders"
if [ "$wins" != "5" ] || [ "$reserved" != "5" ] || [ "$orders" != "5" ]; then
  echo "FAIL: expected exactly five successes" >&2
  head -n 3 "$out"/* >&2
  exit 1
fi
echo "PASS"
