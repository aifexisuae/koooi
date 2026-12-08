#!/usr/bin/env bash
# S7-04 exit gate (FR-11): 50 concurrent redemptions of one claim code must
# succeed exactly once. Runs against the LOCAL stack only (CI), with
# synthetic data that it removes afterwards.
set -euo pipefail
DB="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB" in *127.0.0.1*|*localhost*) ;; *) echo "refusing non-local database" >&2; exit 2 ;; esac

SHOP=00000000-0000-4000-b000-000000000001
OWNER=00000000-0000-4000-b000-0000000000a1
ANGLER=00000000-0000-4000-b000-0000000000a2
OFFER=00000000-0000-4000-b000-000000000002
CODE=RACE2345

psql "$DB" -v ON_ERROR_STOP=1 -q <<SQL
insert into auth.users (id, email, aud, role) values
  ('$OWNER', 'race-owner@example.test', 'authenticated', 'authenticated'),
  ('$ANGLER', 'race-angler@example.test', 'authenticated', 'authenticated');
insert into public.shops (id, slug, name, region_id, address, state)
  values ('$SHOP', 'race-shop', 'Race Shop', (select id from public.regions where code = 'IN-KL-EKM'), 'Test address 1', 'verified');
insert into public.shop_staff (shop_id, user_id, role) values ('$SHOP', '$OWNER', 'owner');
insert into public.offers (id, shop_id, state, starts_at, ends_at)
  values ('$OFFER', '$SHOP', 'published', now() - interval '1 hour', now() + interval '1 day');
insert into public.offer_translations (offer_id, locale, title) values ('$OFFER', 'en', 'Race offer');
insert into public.offer_claims (offer_id, shop_id, user_id, code_hash, code_hint, expires_at)
  values ('$OFFER', '$SHOP', '$ANGLER', private.code_hash('$CODE'), '45', now() + interval '1 day');
update public.feature_flags set enabled = true where key = 'shops.offers';
SQL

out=$(mktemp -d)
for i in $(seq 1 50); do
  psql "$DB" -Atq -c "begin; set local role authenticated;
    select set_config('request.jwt.claims', '{\"sub\":\"$OWNER\",\"role\":\"authenticated\",\"aal\":\"aal1\"}', true);
    select ok from public.redeem_claim('$SHOP', '$CODE', 100); commit;" >"$out/$i" 2>&1 &
done
wait

wins=$(cat "$out"/* | grep -cx 't' || true)
rows=$(psql "$DB" -Atq -c "select count(*) from public.offer_claims where shop_id = '$SHOP' and state = 'redeemed'")

psql "$DB" -q -c "update public.feature_flags set enabled = false where key = 'shops.offers';
  delete from public.shops where id = '$SHOP'; delete from auth.users where id in ('$OWNER', '$ANGLER');"

echo "successful redemptions: $wins of 50 attempts; redeemed rows: $rows"
if [ "$wins" != "1" ] || [ "$rows" != "1" ]; then
  echo "FAIL: expected exactly one success" >&2
  head -n 3 "$out"/* >&2
  exit 1
fi
echo "PASS"
