# KOOOI | Technical architecture

Version 0.2 draft (7 Dec 2026). Labels: [C] confirmed, [P] proposed, [A] awaiting approval.

## 1. Stack and repository
- [C] Flutter/Dart mobile, Next.js/TypeScript/Tailwind web, Supabase (Postgres, Auth, Storage, Edge Functions), Vercel, GitHub (D-01).
- [C] Repository aifexisuae/koooi, local ~/Development/koooi. Repository is public for now (D-11): never commit secrets, real data or detailed security design.
- [C] Supabase project koooi, ref qkxclzxiudjbnkxcpkqx, Mumbai; Vercel project koooi, root apps/web. Both retained (D-06).
- Verified in repo at commit 92575b4: Next.js 16.5.0, React 19.3.1, Tailwind 4.3.3, supabase-js 2.120.0, @supabase/ssr 0.12.7; Flutter ≥3.47 / Dart ^3.14.2, supabase_flutter 2.18.3, material_ui 1.1.x; AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0, Java 17; Supabase CLI ^3.5.0; Node 24.23.0; Postgres 17 (local config).

## 2. Target layout [P except where marked]
```
apps/mobile          Flutter app (Android first)                       [C]
apps/web             Next.js: legal pages only; other pages closed     [C]
apps/admin           Next.js admin app, separate Vercel project later  [C in principle]
packages/contracts   generated DB types, shared JSON fixtures
supabase/migrations  SQL migrations                                    [C]
supabase/functions   Edge Functions (Deno)
supabase/tests       pgTAP / SQL tests incl. RLS matrix
docs/                approved specs (excluding sensitive security detail while repo is public)
```
Monorepo uses npm workspaces with root scripts (lint, typecheck, test, build). [P]

## 3. Business-rule placement [C principle, P mechanism]
- Authoritative rules live in the backend only (D-05). Clients never compute prices, eligibility, redemption validity or publication rights.
- Postgres functions called via RPC (security definer, fixed search_path, minimal grants) for transactional rules: publish catch, redeem code, reserve stock, ledger entries, role grants, flag reads.
- Edge Functions for external calls and async work: AI vision adapters, webhooks, notifications, image re-encode/EXIF strip, provider adapters.
- Next.js server code only for rendering, session handling and calling RPC/Edge Functions; no duplicated rules.
- Background jobs: pg_cron + outbox/queue tables + idempotent Edge Function workers; no separate queue service.

## 4. Clients
- Flutter [P]: Riverpod (state), go_router (routing, deep links), drift (local SQLite, offline queue), freezed/json_serializable DTOs, gen-l10n (ARB ml/en/hi/ar; Arabic RTL, D-31), feature-first folders: auth, profile, places, planner, diary, species, community, clubs, shops, commerce, settings.
- Web [P] (closed to users except the legal pages, in src/proxy.ts; owner, 2 Jan 2027): App Router with /[locale] (ml, en, hi, ar; `dir=rtl` for ar, D-31); route groups (public), (account), merchant, organiser; @supabase/ssr server and browser clients; i18n via next-intl or equivalent; CSP and security headers; noindex on private routes.
- Admin [C in principle]: separate Next.js app, own subdomain, mandatory MFA, stricter CSP, no public pages. Minimal shell in Phase 2.
- Next.js 16 conventions differ from older versions; follow bundled docs (apps/web/AGENTS.md).

## 5. Data flows
- Public browsing: client → anon/user-scoped API → approved public projections only.
- Catch: local UUID draft → private upload → metadata validation → optional AI → user confirmation → transactional publication RPC → server re-encodes public variant (EXIF stripped) → public locality derived server-side from private point. Retries reuse operation ID.
- Offline sync [P]: drift op queue keyed by client UUID; server upsert on (owner_id, client_uuid); row version column; last-writer-wins for diary fields with conflict notice.
- Forecast: locality/grid → deterministic astronomy → cache; weather/tide adapters separate; provenance, freshness and algorithm version returned.
- AI: Edge Function reads provider registry → calls provider with sanitized image + coarse context → validates against catalogue → writes identification_runs and ai_usage → enforces quota/budget before the call.
- Commerce (gated): checkout RPC reserves stock and snapshots prices → provider session → verified webhook → state transition → ledger and fulfilment; external calls outside DB transactions; outbox handles partial failure.

## 6. Configuration, flags, providers, cost [C requirements, P design]
- feature_flags and app_config tables; cached read RPC; changes audited; admin UI.
- Provider registry for AI (and later maps, weather, SMS): enabled, priority, region, model, cost rates, timeout; secrets only in Supabase function secrets.
- Spend controls: per-user quotas, global daily/monthly budgets per provider, alerts 50/80/100%, kill switch flags.
- Cost monitoring: usage tables written by adapters; monthly dashboard with manual invoice entries (Supabase, Vercel).
- Regions: country → state → district hierarchy with geometry, time zone, locale; region-scoped catalogue, providers, flags.

## 7. Environments [C constraints, P plan]
| Environment | Where | Status |
|---|---|---|
| Local dev | Supabase CLI on founder's Mac (Docker), synthetic seed | P |
| Shared dev/staging | Existing hosted project + Vercel previews | C retain; previews awaiting D-15 |
| Production | New Supabase project + Vercel production config before first real user | C requirement; setup and plan awaiting D-29 |
- No new environments, plan upgrades or spend without approval (D-06). Synthetic data only until production exists.
- Migrations tested locally; applied to hosted dev only with per-migration approval (D-23); never `db reset` or `db push` without approval.
- Env variables: web `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`; Flutter via `--dart-define-from-file` (untracked); `.env.example` files with placeholders only; service credentials server-side only. Vercel Hobby is non-commercial; paid plan before business use (D-29).

## 8. Reliability and observability
- Proposed pilot SLOs: p95 public API < 1 s excluding providers; crash-free sessions ≥ 99%.
- Cursor pagination (max_rows ≤ 200), thumbnails, spatial indexes, bounded retries with jitter, provider timeouts/circuit breakers.
- Sentry (free tier) for web and mobile with PII/location scrubbing [P]; Supabase logs; structured logs with request ID, no raw location or secrets.
- Backup/restore rehearsal and incident runbook before pilot.
- CI on every PR: web lint/typecheck/build, Flutter analyze/test, secret scan, dependency audit, migration + RLS tests. No deploy from unreviewed code.

## 9. Known repository fixes (Sprint 1)
INTERNET permission missing from main Android manifest; release signed with debug key; placeholder application ID; @types/node ^20 vs Node 24; CLI caret range; local Supabase defaults to harden; template branding; no i18n; no CI.
