# Local Supabase

Use the local stack for all schema work. The hosted project (`qkxclzxiudjbnkxcpkqx`) is shared dev/staging and is **not** touched from here: no `link`, `db push`, `db reset --linked` or remote migrations without the owner's explicit approval for that specific change.

## Prerequisites
- Docker Desktop (or another Docker engine) running
- Node 24 and `npm install` at the repo root (installs the pinned Supabase CLI)

## Daily use
```sh
npx supabase start          # local Postgres, Auth, Storage, Studio
npx supabase status         # local URL and publishable key
npx supabase db reset       # rebuild local DB from migrations + seed.sql
npx supabase stop
```
Studio: http://127.0.0.1:54323. Local email inbox (Inbucket): http://127.0.0.1:54324.

Put the local URL and publishable key from `status` into `apps/web/.env.local` and `apps/mobile/env.json` (the Android emulator reaches your computer at `10.0.2.2`; a real phone needs your computer's LAN IP).

## Migrations
| File | Adds |
|---|---|
| `…_foundation_base.sql` | `private` schema, PostGIS and pgcrypto, deny-by-default privileges, trigger helpers |
| `…_identity.sql` | profiles (created at sign-up), platform roles, role grants, consents |
| `…_regions.sql` | country > state > district regions with names in ml, en, hi, ar; India, Kerala and its 14 districts |
| `…_flags_config_audit.sql` | feature flags, typed app config, append-only audit log, admin functions for flags, config and roles |
| `…_auth_token_hook.sql` | active staff roles added to the sign-in token (`app_roles`) |
| `…_species.sql` | species catalogue (about 40 Kerala species, names in ml, en, hi, ar, aliases), search, curator functions with MFA and audit |
| `…_places.sql` | private spots (owner-only, offline-safe saves with versions, server-derived district), curated public places with names in four languages |
| `…_diary.sql` | trips, catches and catch photos (owner-only, offline-safe saves, server-derived district, diary stats), private photo bucket with per-owner folders |
| `…_ai_registry.sql` | fish ID provider registry, budgets, per-user quota, kill switch (`ai.fish_id`), identification runs (owner-only results), admin provider switch and usage |
| `…_conditions.sql` | flags `map.osm_tiles` and `conditions.open_meteo` (off by default), forecast cache per 0.1° grid cell (no client access), service-role begin/store functions |
| `…_admin_reads.sql` | admin app reads (flags, audit log, species review queue), each needing a staff role, MFA (aal2) and a reason |

Edge Functions live in `functions/`: `search-places` finds towns anywhere in the world for the home location (signed-in users, `places.search` flag). `identify-fish` runs the checks in the database, calls the chosen provider and stores candidates. `identify-gear` does the same for gear photos. The real providers (`anthropic-fish`, `anthropic-gear`) need the `ANTHROPIC_API_KEY` function secret, `enabled = true` and day and month budgets. The stand-ins (`mock`, `mock-gear`) return made-up results, so they are off; enable them on a local stack only. `get-conditions` rounds the position to a 0.1° cell, reuses a cached forecast or fetches Open-Meteo (free tier is non-commercial: paid plan or another provider before launch).

Sign-in email templates live in `templates/` and are referenced from `config.jsonc`.

## New migration
```sh
npx supabase migration new <short_name>
# edit supabase/migrations/<timestamp>_<short_name>.sql
npx supabase db reset       # local only
```
Each migration ships with tests in `supabase/tests`, including negative access tests, in the same PR.

## Tests
```sh
npm run db:reset            # rebuild local DB from migrations + seed
npm run db:lint             # plpgsql lint, fails on errors
npm run db:test             # pgTAP tests in supabase/tests
```
`supabase/tests/000_baseline_guards.test.sql` checks properties every migration must keep (row level security on every exposed table, invoker-rights views, pinned search_path on privileged functions, no anonymous write grants). Each new table adds its own access tests, including denial cases, in the same PR.

After changing a migration, run `npm run contracts:gen` to refresh `packages/contracts/src/database.types.ts` (CI checks it is current).

CI runs the same steps in `.github/workflows/db.yml` against a throwaway local stack whenever `supabase/` changes. It never connects to the hosted project.

## Local config choices (`config.jsonc`)
- `auto_expose_new_tables: false`: tables reach the API only through explicit grants.
- Only the `public` schema is exposed (GraphQL schema removed).
- Email confirmation on; password change needs a recent sign-in; passwords at least 10 characters with upper, lower and digits.
- TOTP MFA enabled locally so admin MFA flows can be built and tested.
- Auth redirects allowed only to `localhost:3000` and the mobile app's `com.aifexis.koooi://login-callback`.

These affect the local stack only. Matching hosted settings are a separate change that needs owner approval.

## Never
- Commit `.env` files, service-role keys, JWT secrets or real data.
- Run `supabase link` or `db push` against the hosted project without approval.
