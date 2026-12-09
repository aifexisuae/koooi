# Backup and restore runbook

Status: rehearsed automatically in CI on the local stack (`supabase/scripts/restore_rehearsal.sh`, testing strategy T18). Not yet rehearsed against a hosted project. Do that on the separate production project before the pilot, with the owner's approval.

## What is backed up
- **Database:** application data (`public`, `private`) and accounts (`auth`). The schema itself is rebuilt from `supabase/migrations`, so a backup holds data only.
- **Storage:** catch and post photos live in private buckets. They are not part of a database dump and need their own copy (see below).
- **Not backed up here:** Edge Function code and email templates (both in this repository), and secrets (kept in the Supabase and Vercel dashboards and in the owner's password manager, never in the repository).

## Taking a backup of a hosted project
Run this from the owner's machine with the database password entered at the prompt. Never paste it into chat or commit it.

```bash
npx supabase db dump --remote --data-only --use-copy -s public,private,auth \
  -x auth.schema_migrations -f backup-$(date +%Y%m%d).sql
```

Store the file encrypted and outside the repository. It contains personal data.

Hosted plans also take their own daily backups, and paid plans add point-in-time recovery. Check what the current plan includes before relying on it.

## Restoring
1. Agree with the owner on which project to restore into. Never restore over production without a written yes.
2. Create or reset the target project, then apply the migrations up to the version the backup was taken from (`supabase db push`).
3. Empty the tables that the migrations seed with reference data. The rehearsal script shows the exact statement.
4. Load the backup with triggers off:
   ```bash
   { echo "set session_replication_role = replica;"; cat backup.sql; } | psql "$TARGET_DB_URL" -v ON_ERROR_STOP=1
   ```
5. Check it: row counts per table against the source, `supabase test db --remote` on a throwaway copy, sign in with a test account, open the diary.
6. Copy storage buckets back if needed, then redeploy Edge Functions and set their secrets.

## Recovery targets for the pilot (proposed)
- Lose at most one day of data (RPO 24 h) until point-in-time recovery is in place.
- Back in service within one working day (RTO 1 day).
