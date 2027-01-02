#!/usr/bin/env bash
# G2-01 exit gate (group expenses spec, acceptance test 2): six members each
# add five expenses at the same moment, sending every one twice. Exactly 30
# expenses must exist, nothing lost or doubled, and the balances must add up
# to zero. Then closing and paying at the same moment each happen once (G3-01). Runs against the LOCAL stack only (CI), with synthetic data that it
# removes afterwards by deleting the accounts, as a real deletion would.
set -euo pipefail
DB="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB" in *127.0.0.1*|*localhost*) ;; *) echo "refusing non-local database" >&2; exit 2 ;; esac

GROUP=00000000-0000-4000-b600-000000000001
user() { printf '00000000-0000-4000-b601-%012d' "$1"; }
member() { printf '00000000-0000-4000-b602-%012d' "$1"; }

psql "$DB" -v ON_ERROR_STOP=1 -q <<SQL
insert into auth.users (id, email, aud, role)
  select ('00000000-0000-4000-b601-' || lpad(i::text, 12, '0'))::uuid, 'race-angler-' || i || '@example.test',
         'authenticated', 'authenticated' from generate_series(1, 6) i;
insert into public.fishing_groups (id, name, currency, created_by, client_key)
  values ('$GROUP', 'Race crew', 'AED', '$(user 1)', gen_random_uuid());
insert into public.fishing_group_members (id, group_id, user_id, kind, name, role)
  select ('00000000-0000-4000-b602-' || lpad(i::text, 12, '0'))::uuid, '$GROUP',
         ('00000000-0000-4000-b601-' || lpad(i::text, 12, '0'))::uuid, 'account', 'Angler ' || i,
         case when i = 1 then 'admin' else 'member' end from generate_series(1, 6) i;
update public.feature_flags set enabled = true where key in ('groups.private', 'groups.expenses');
SQL

out=$(mktemp -d)
for i in $(seq 1 6); do
  for n in $(seq 1 5); do
    KEY=$(printf '00000000-0000-4000-b6%02d-%012d' "$((i + 10))" "$n")
    for try in 1 2; do
      psql "$DB" -Atq -c "begin; set local role authenticated;
        select set_config('request.jwt.claims', '{\"sub\":\"$(user "$i")\",\"role\":\"authenticated\",\"aal\":\"aal1\"}', true);
        select 'ok' from public.create_group_expense('$GROUP', null, '$KEY', jsonb_build_object(
          'kind', 'expense', 'description', 'Ice', 'category', 'ice', 'spent_on', '2027-01-09', 'amount', $((1000 + i * n)),
          'method', 'equal', 'payers', jsonb_build_array(jsonb_build_object('member', '$(member "$i")', 'amount', $((1000 + i * n)))),
          'splits', (select jsonb_agg(jsonb_build_object('member', '00000000-0000-4000-b602-' || lpad(s::text, 12, '0')))
                       from generate_series(1, 6) s))); commit;" >"$out/$i-$n-$try" 2>&1 &
    done
  done
done
wait

answered=$(cat "$out"/* | grep -cx 'ok' || true)
expenses=$(psql "$DB" -Atq -c "select count(*) from public.group_expenses where group_id = '$GROUP'")
ledgers=$(psql "$DB" -Atq -c "select count(*) from public.group_ledgers where group_id = '$GROUP'")
# Everybody closes at once, looking at the same version: one wins. Then the
# same debt is paid ten times over with different keys: it counts once.
as_user() { psql "$DB" -Atq -c "begin; set local role authenticated;
  select set_config('request.jwt.claims', '{\"sub\":\"$1\",\"role\":\"authenticated\",\"aal\":\"aal1\"}', true);
  $2 commit;"; }
VERSION=$(psql "$DB" -Atq -c "select version from public.group_ledgers where group_id = '$GROUP'")
for i in $(seq 1 8); do
  as_user "$(user 1)" "select 'closed' from public.close_group_ledger('$GROUP', null, $VERSION);" >"$out/close-$i" 2>&1 &
done
wait
closed=$(cat "$out"/close-* | grep -cx 'closed' || true)
read -r ITEM PAYER AMOUNT < <(psql "$DB" -AtqF ' ' -c "select i.id, m.user_id, i.amount_minor from public.group_settlement_items i
  join public.fishing_group_members m on m.id = i.from_member where i.group_id = '$GROUP' order by i.id limit 1")
for i in $(seq 1 10); do
  as_user "$PAYER" "select 'paid' from public.record_group_payment('$ITEM', gen_random_uuid(), $AMOUNT, current_date, 'cash');" >"$out/pay-$i" 2>&1 &
done
wait
paid=$(cat "$out"/pay-* | grep -cx 'paid' || true)
balance=$(psql "$DB" -Atq -c "select sum(b.net) from public.group_ledgers l, private.ledger_balances(l.id) b where l.group_id = '$GROUP'")

psql "$DB" -v ON_ERROR_STOP=1 -q <<SQL
update public.feature_flags set enabled = false where key in ('groups.private', 'groups.expenses');
delete from auth.users where email like 'race-angler-%@example.test';
SQL
left=$(psql "$DB" -Atq -c "select count(*) from public.fishing_groups where id = '$GROUP'")

echo "answers: $answered of 60; expenses: $expenses; ledgers: $ledgers; balances add up to: $balance; groups left: $left; closed: $closed; paid: $paid"
if [ "$answered" != "60" ] || [ "$expenses" != "30" ] || [ "$ledgers" != "1" ] || [ "$balance" != "0" ] || [ "$left" != "0" ] \
   || [ "$closed" != "1" ] || [ "$paid" != "1" ]; then
  echo "FAIL: expected 60 answers, 30 expenses, 1 ledger, 0 and 0, closed once, paid once" >&2
  grep -hv '^ok$' "$out"/* | sort | uniq -c | head -n 5 >&2
  exit 1
fi
echo "PASS"
