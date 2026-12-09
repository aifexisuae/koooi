#!/usr/bin/env bash
# S9-05 backup and restore rehearsal (testing strategy T18). LOCAL stack only.
#
# 1. Adds a little synthetic personal data, then records a row count and a
#    content checksum for every table in the public, private and auth schemas.
# 2. Takes a logical data backup with the Supabase CLI (the same command works
#    against a hosted project with --remote; see docs/runbooks/backup-restore.md).
# 3. Rebuilds the database from migrations, empties it, restores the backup.
# 4. Fails unless every table has the same row count and checksum as before,
#    and row level security is still on for every public table.
set -euo pipefail
DB="${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
case "$DB" in *127.0.0.1*|*localhost*) ;; *) echo "refusing non-local database" >&2; exit 2 ;; esac

work=$(mktemp -d)
q() { psql "$DB" -v ON_ERROR_STOP=1 -Atq "$@"; }

USER_ID=00000000-0000-4000-c500-00000000000a
q <<SQL
insert into auth.users (id, email, aud, role) values
  ('$USER_ID', 'restore-angler@example.test', 'authenticated', 'authenticated')
  on conflict (id) do nothing;
select set_config('request.jwt.claims', '{"sub":"$USER_ID","role":"authenticated"}', false);
set role authenticated;
insert into public.private_spots (client_uuid, label, water_type, point)
  values (gen_random_uuid(), 'Restore test jetty', 'backwater', 'SRID=4326;POINT(76.2673 9.9312)');
insert into public.catches (client_uuid, caught_at, weight_g, private_point)
  values (gen_random_uuid(), now() - interval '1 hour', 1200, 'SRID=4326;POINT(76.2673 9.9312)');
select public.record_consent('terms', '2026-12');
reset role;
SQL

# Count and checksum of every table we back up (ordered by the whole row).
snapshot() {
  q <<'SQL'
do $$
declare
  t record;
  n bigint;
  h text;
begin
  create temp table if not exists snap (tbl text primary key, n bigint, h text);
  truncate snap;
  for t in
    select c.oid::regclass::text as rel
    from pg_class c join pg_namespace s on s.oid = c.relnamespace
    where s.nspname in ('public', 'private', 'auth') and c.relkind in ('r', 'p')
      and c.oid::regclass::text not in ('auth.schema_migrations')
      and not c.relispartition
  loop
    execute format('select count(*), coalesce(md5(string_agg(x::text, ''|'' order by x::text)), '''') from %s x', t.rel)
      into n, h;
    insert into snap values (t.rel, n, h);
  end loop;
end $$;
select tbl || ' ' || n || ' ' || h from snap order by tbl;
SQL
}

snapshot > "$work/before.txt"
rows=$(awk '{s+=$2} END {print s}' "$work/before.txt")
echo "Snapshot: $(wc -l < "$work/before.txt") tables, $rows rows"

# Backup: data only, COPY format, the schemas that hold application and account data.
npx supabase db dump --data-only --use-copy -s public,private,auth \
  -x auth.schema_migrations -f "$work/backup.sql"
echo "Backup: $(wc -c < "$work/backup.sql") bytes"

# Disaster: rebuild from migrations (no seed), then empty every table so the
# restore is the only source of rows (migrations insert reference data).
# Triggers are off for this session only: the audit log refuses deletes.
npx supabase db reset --no-seed
q <<'SQL'
set session_replication_role = replica;
do $$
declare
  list text;
begin
  select string_agg(c.oid::regclass::text, ', ') into list
  from pg_class c join pg_namespace s on s.oid = c.relnamespace
  where s.nspname in ('public', 'private', 'auth') and c.relkind in ('r', 'p')
    and c.oid::regclass::text not in ('auth.schema_migrations')
    and not c.relispartition;
  execute 'truncate ' || list || ' cascade';
end $$;
SQL

# Restore with triggers off, as pg_dump intends for data-only loads.
{ echo "set session_replication_role = replica;"; cat "$work/backup.sql"; } | q >/dev/null

snapshot > "$work/after.txt"
if ! diff -u "$work/before.txt" "$work/after.txt"; then
  echo "Restore rehearsal FAILED: tables differ after restore" >&2
  exit 1
fi
echo "Restore rehearsal passed: $(wc -l < "$work/after.txt") tables, $rows rows identical"

# Restoring data must not change the security model: RLS stays on everywhere.
open=$(q -c "select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind in ('r', 'p') and not c.relrowsecurity")
if [ "$open" != "0" ]; then
  echo "Restore rehearsal FAILED: $open public tables without row level security" >&2
  exit 1
fi
rm -rf "$work"
