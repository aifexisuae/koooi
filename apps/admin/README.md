# Koooi admin

Separate Next.js app for staff (doc 02, D-04). English only (owner decision, 7 Dec 2026). **Not deployed**: no Vercel project; creating one needs owner approval.

```sh
npm install          # repo root
npm run admin:dev    # http://localhost:3001
```

## Sign-in

Off unless `ADMIN_AUTH_ENABLED=true` and `NEXT_PUBLIC_SUPABASE_URL` / `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` are set (publishable key only; never a service key). Off, `/` shows the static wireframe.

On:
1. `/sign-in`: email one-time code. Accounts are never created here.
2. `/mfa`: authenticator app (TOTP). First visit sets it up with a QR code; later visits ask for a code. Every admin screen needs this second step (aal2, D-21).
3. `/`: needs a staff role (admin, moderator, curator, support, finance). Admins see flags (switch with a reason), AI provider usage and budgets, and the audit log. Curators and admins see species waiting for review (approve or retire with a reason).

The database checks role, aal2 and a reason again on every call and writes the audit log; the app adds no rules of its own. The first admin is granted by an owner SQL insert into `role_grants`.
