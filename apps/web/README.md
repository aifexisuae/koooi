# Koooi web (Next.js 16)

Serves only the legal pages (owner, 2 Jan 2027: no web access for users). The customer site and the merchant and club organiser portals are still in the code, closed by `src/proxy.ts`; `src/lib/open-pages.ts` lists what is open, and `npm run check:closed -w web` checks it after a build. Read `AGENTS.md` first: Next 16 differs from older versions (for example `proxy.ts` replaces middleware).

## Run
```sh
npm install            # from the repo root
cp apps/web/.env.example apps/web/.env.local
npm run dev -w web
```

## Languages
- Every page lives under `/[locale]`: `ml` (default), `en`, `hi`, `ar`. Arabic renders right-to-left (`dir="rtl"`).
- `src/proxy.ts` redirects paths without a locale to the saved choice (cookie) or Malayalam.
- Strings live in `src/i18n/messages/<locale>.json`. `npm run lint` fails if the four files don't have the same keys. Use logical CSS (`ms-`, `me-`, `ps-`, `pe-`, `text-start`) rather than left/right so RTL works.

## Routes
| Path | Group | Indexed |
|---|---|---|
| `/[locale]` | `(public)` | not yet (pre-launch `robots.txt` disallows all) |
| `/[locale]/merchant` | `(portals)` | never |
| `/[locale]/organiser` | `(portals)` | never |
| `/[locale]/sign-in`, `/[locale]/account` | `(account)` | never |

## Sign-in
- Email code (and Google when the `auth.google_web` flag is on) at `/[locale]/sign-in`; profile setup and account at `/[locale]/account`; OAuth return at `/api/auth/callback`.
- Pages show "not available yet" unless `NEXT_PUBLIC_AUTH_ENABLED=true` and the Supabase URL and publishable key are set. Production does not set it.
- Server code reads the user with `getClaims()` (`src/lib/auth.ts`); the database enforces access. `src/proxy.ts` only refreshes the session cookie.
- Local walkthrough: [docs/local-sign-in.md](../../docs/local-sign-in.md).

## Security headers
Set in `next.config.ts`: CSP (no nonces yet, so pages stay static), HSTS, nosniff, frame denial, referrer and permissions policies. Vercel preview builds also allow the Vercel toolbar.
