# Koooi web (Next.js 16)

Customer site plus the merchant and club organiser portals, as route groups in one app. Read `AGENTS.md` first: Next 16 differs from older versions (for example `proxy.ts` replaces middleware).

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

## Security headers
Set in `next.config.ts`: CSP (no nonces yet, so pages stay static), HSTS, nosniff, frame denial, referrer and permissions policies. Vercel preview builds also allow the Vercel toolbar.
