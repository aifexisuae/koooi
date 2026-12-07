# KOOOI | Development roadmap

Version 0.2 draft (7 Dec 2026). Labels: [C] confirmed, [P] proposed, [A] awaiting approval. Each phase needs evidence and owner approval to exit. Estimates are indicative.

## 1. Delivery model [C]
Founder-led with Claude Code (D-08). Claude Code writes code, migrations and tests in small PRs on feature branches; the founder reviews, tests on a real Android phone and merges; nothing reaches main without the founder (D-16). Vercel preview builds run for each PR on the existing project with dev data only (D-15). No new environments, plan upgrades or spend without approval (D-06).

Estimating assumption [A D-17]: founder ~20–25 hours/week. Halving that roughly doubles durations. External lead times run in parallel.

## 2. Phases
| Phase | Scope | Surfaces | Estimate | Spend needing approval | Exit gate |
|---|---|---|---|---|---|
| 0 | Assessment (done), decisions D-11–D-16 (done), spec v0.2 sign-off | — | 1 week | None | Owner signs off v0.2 |
| 1 | Sprint 1 scaffolding (approved, D-14), then clickable prototype: catch-photo-to-share with mock data, moon windows, offline draft, ml/en, portal wireframes | M, W; wireframes Mer/Org/Adm | 3–4 weeks | None | Demo on founder's phone and browser; no backend writes |
| 2 | Foundation: core schema (identity, roles, consents, regions, flags, config, audit, rate limits, AI registry/usage), RLS + negative tests, auth (Google + email OTP first), profiles, deletion/export, storage, offline sync, admin shell with MFA | M, W, Adm | 3–4 weeks | SMS provider only if phone OTP | RLS matrix in CI; migrations applied to hosted dev only with approval |
| 3 | Angler MVP: map/places, private spots, trips/diary, Today (astronomy, weather, tide, advisories), species catalogue + curation, AI ID with provider registry and caps, share cards, diary analytics, public SEO pages | M, W, Adm | 6–8 weeks | AI usage (capped), map/weather if beyond free tiers | No private-coordinate leakage; caps enforced; manual fallback |
| 4A | Community, moderation, appeals, blog CMS, notifications, support tickets | M, W, Adm | 3–4 weeks | Email provider if needed | Block/unpublish/audit tests pass |
| 4B | Shops, staff, offers, claims, QR redemption, merchant dashboard | Mer, M, W, Adm | 3 weeks | None | One success under 50 concurrent redemptions; tenant isolation |
| 4C | Clubs, organiser portal, entries, results, integrity checks | Org, M, W, Adm | 2 weeks | None | Rehearsal event end to end |
| 5 | Pilot hardening: separate production Supabase project, Vercel production config, restore rehearsal, security review, legal pages, Play closed testing, pilot onboarding; reconsider repository privacy | All | 3 weeks + 4–6 week pilot | Production DB plan, Vercel paid plan, Play fee, counsel, pen test (D-29) | Zero open high/critical; owner sign-off to invite real users |
| 6 | Commerce sandbox: catalogue, checkout, reservation, payment sandbox, ledger, settlements, manual delivery, finance console | M, W, Mer, Adm | 4–6 weeks | None in sandbox | Replay, stock race, refund, reconciliation tests; legal approvals (D-30) |
| 7 | Controlled live commerce, one shop, courier adapter | All | 2–3 weeks + 30-day run | Live payment/courier fees | 30 days, zero unreconciled payments |
| 8 | Expansion: regions, iOS, self-service, premium | All | Ongoing | Per decision | Pilot metrics reviewed |

Closed pilot starts ≈24–30 weeks after Sprint 1 begins.

## 3. Sprint 1 (approved, D-14)
S1-01 docs/ + root CLAUDE.md (excluding sensitive security detail while public) · S1-02 npm workspaces, @types/node 24, pinned CLI · S1-03 CI (web, Flutter, gitleaks, audit) · S1-04 PR template, CODEOWNERS, .gitattributes · S1-05 env templates · S1-06 Android: INTERNET permission, release signing from untracked key file, explicit SDK levels (application ID stays placeholder until D-13 ID decision) · S1-07 Flutter scaffold (Riverpod, go_router, drift, five-tab shell) · S1-08 Flutter localization template ml/en/hi/ar with Arabic RTL (D-31), Noto fonts · S1-09 web /[locale] routing, route groups, metadata, security headers · S1-10 apps/admin skeleton (not deployed) · S1-11 local Supabase docs and hardened local config (hosted untouched) · S1-12 design tokens v0. Done when merged by the founder, CI green, shell runs on phone and web in both languages, no hosted DB/billing/infra change.

## 4. Work package rules [C]
Each ticket links FR and SEC IDs, scope, affected files, migration impact, tests, rollback and evidence. Small PRs; feature flags for incomplete modules and commerce; mock providers until contracts approved. Database changes tested locally, SQL reviewed, explicit target, applied with approval. Deliver install instructions, synthetic data, test reports and pilot rehearsal. Play closed-testing rules to be verified at the time (https://support.google.com/googleplay/android-developer/answer/14151465). iOS deferred.
