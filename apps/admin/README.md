# Koooi admin (skeleton)

Separate Next.js app for staff (doc 02, D-04). Sprint 1 ships only a skeleton: no auth, no data, **not deployed** (no Vercel project; creating one needs owner approval).

```sh
npm install          # repo root
npm run admin:dev    # http://localhost:3001
```

Planned for Phase 2: Supabase sign-in with mandatory MFA (AAL2), role checks on the server, audit log, then the screens in doc 04 section 7. Staff UI is English-only for now; ask before adding languages here.
