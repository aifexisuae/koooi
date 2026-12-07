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

## New migration
```sh
npx supabase migration new <short_name>
# edit supabase/migrations/<timestamp>_<short_name>.sql
npx supabase db reset       # local only
```
Each migration ships with tests in `supabase/tests`, including negative access tests, in the same PR.

## Local config choices (`config.jsonc`)
- `auto_expose_new_tables: false`: tables reach the API only through explicit grants.
- Only the `public` schema is exposed (GraphQL schema removed).
- Email confirmation on; password change needs a recent sign-in; passwords at least 10 characters with upper, lower and digits.
- TOTP MFA enabled locally so admin MFA flows can be built and tested.
- Auth redirects allowed only to `localhost:3000`.

These affect the local stack only. Matching hosted settings are a separate change that needs owner approval.

## Never
- Commit `.env` files, service-role keys, JWT secrets or real data.
- Run `supabase link` or `db push` against the hosted project without approval.
