# Koooi

AI-assisted recreational fishing app, starting in Kerala, India. Malayalam first, with English, Hindi and Arabic. Mobile (Flutter) and web (Next.js), backed by Supabase.

Early development: nothing here is production-ready.

## Layout
| Path | What |
|---|---|
| `apps/mobile` | Flutter app (Android first) |
| `apps/web` | Next.js website: legal pages only. Customer, merchant and organiser pages are closed (owner, 2 Jan 2027) |
| `apps/admin` | Admin app skeleton (not deployed) |
| `packages/contracts` | Database types generated from the migrations |
| `supabase` | Migrations, pgTAP tests and local Supabase config |
| `docs` | Specifications (v0.2) |

## Working on it
- Read [CLAUDE.md](CLAUDE.md) and [docs/](docs/README.md) first.
- Node version: see `.node-version`. Copy `apps/web/.env.example` to `apps/web/.env.local` and `apps/mobile/env.example.json` to `apps/mobile/env.json` and fill in dev values locally. Never commit them.
- Try sign-in locally: [docs/local-sign-in.md](docs/local-sign-in.md).
- Small PRs on feature branches; every PR is reviewed and merged by the owner.

## Security
This repository is public. Do not commit secrets, real user data or detailed security design. Report security problems privately to the owner, not in public issues.
