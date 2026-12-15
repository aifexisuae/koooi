# Try sign-in locally

Everything here runs against the local Supabase stack on your computer with synthetic accounts. It never touches the hosted project.

## 1. Start the local stack
```sh
npm install
npm run db:start      # first run downloads Docker images
npm run db:reset      # applies supabase/migrations and seed.sql
npx supabase status   # shows the local API URL and publishable key
```
Sign-in emails go to the local inbox at http://127.0.0.1:54324 (nothing is really sent). Each email holds a 6-digit code in the language chosen at sign-up.

## 2. Web
Create `apps/web/.env.local` (git-ignored):
```
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=<publishable key from supabase status>
NEXT_PUBLIC_SITE_URL=http://localhost:3000
NEXT_PUBLIC_AUTH_ENABLED=true
```
Then `npm run web:dev`, open http://localhost:3000/ml/account, enter any address such as `me@example.test`, and type the code from the local inbox.

## 3. Mobile
Create `apps/mobile/env.json` (git-ignored) from `env.example.json` with the same publishable key. Use `http://10.0.2.2:54321` on the Android emulator, or `http://<your computer's LAN IP>:54321` on a phone on the same Wi-Fi. Then:
```sh
cd apps/mobile
flutter run --dart-define-from-file=env.json
```
Tap the account icon, sign in with a code, and set up the profile.

## 4. Staff roles (local only)
Roles are granted through the database, never from the apps. To make your local account the first admin, run this in Studio (http://127.0.0.1:54323, SQL editor) with your own local email:
```sql
insert into public.role_grants (user_id, role, reason)
select id, 'admin', 'local first admin' from auth.users where email = 'me@example.test';
```
Sign out and in again to see `app_roles` in the token. Changing flags, config or roles also needs a multi-factor session; the admin app that provides it comes in a later sprint.

## What is not set up yet
- The hosted dev project has none of these migrations, templates or auth settings. Each of those is a separate owner approval.
- Google sign-in needs a Google OAuth client (separate approval). Until then the `auth.google_web` and `auth.google_mobile` flags stay off. See [Google sign-in setup](google-sign-in.md).
