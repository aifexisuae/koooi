# KOOOI | Master product specification

Version 0.2 draft (7 Dec 2026) — for owner sign-off; not authorization to implement. Supersedes v0.1.

Labels used in all v0.2 documents: **[C]** Confirmed (source baseline or owner decision), **[P]** Proposed (recommendation, not yet approved), **[A]** Awaiting owner approval (see decision register D-xx in the Phase 0 Assessment).

## 1. Product scope
- [C] Recreational angling ecosystem, starting in Kerala, India. Malayalam-first. Language template covers Malayalam, English, Hindi and Arabic (D-31, owner, 7 Dec 2026): every user-facing string exists in all four, and Arabic renders right-to-left. The staff admin app is English-only (owner, 7 Dec 2026). [P] Malayalam and English are the pilot languages with native-speaker review each phase; Hindi and Arabic get native review before they are offered to users.
- [C] The mobile app (Android first, iOS later) is the only surface for users. No web access for anglers, shops or clubs (owner, 2 Jan 2027; replaces D-02 and D-03). The website keeps only the legal pages: privacy, terms, community rules and account deletion.
- [C] Separate admin app for the owner and staff (D-04).
- Shops and club organisers have no portal until phone versions are built: offers cannot be redeemed and club events cannot be run meanwhile. Wherever a later section says W, Mer or Org, read it as closed.
- [C] Founder-led delivery with Claude Code; avoid enterprise complexity and premature spend (D-08).
- [C] Pilot: one district selected by partner readiness, one club, two shops. Commercial fishing and charter booking out of initial scope.
- [C] Built for geographic expansion: no Kerala-specific logic hard-coded; regions are data (D-09).
- [C] Product name: Koooi (D-13). [C] Android application ID `com.aifexis.koooi` (owner, 9 Dec 2026); it cannot change after the first Play upload. Based on the owner's existing domain aifexis.com; a Koooi website domain is a separate, later decision.
- [P] Eligibility 18+ at pilot (D-24).
- References (Fishbrain, Fishing Points, Kayal Hook) are inspiration only; original design.

## 2. Actors and surfaces
| Actor | Surfaces | Status |
|---|---|---|
| Guest | Mobile | C |
| Angler | Mobile | C |
| Shop owner / manager / counter staff | None for now (web portal closed 2 Jan 2027; phone version not planned yet) | C (roles detail P) |
| Club organiser | None for now (web portal closed 2 Jan 2027; phone version not planned yet) | C |
| Moderator, curator, support, finance, admin | Admin app (separate Next.js app) | C need; role split P |

Surface codes used below: M mobile, W customer web (closed), Mer merchant (closed), Org organiser (closed), Adm admin.

## 3. Functional requirements
| ID | Requirement and business rule | Surfaces | Acceptance | Status |
|---|---|---|---|---|
| FR-01 | Guest browses public places, forecasts, posts, offers, blogs; account required to write, save privately or redeem. Profile: language, home location (any town in the world, suggested from GPS or searched, kept at town level; owner, 1 Jan 2027), units, privacy, notification preferences. Account deletion and data export in the app. | M, W | Guest cannot write; language persists; deletion and export work in the app; a public page explains deletion | C |
| FR-02 | Map with district, water type, public access filters; curated rivers, backwaters, coast; source and verification date; correction/pin submissions with moderation; optional shop and event layers. | M, W, Adm | Denied GPS supports manual locality; unapproved pins absent | C |
| FR-03 | Private saved spots and trip planning; exact coordinates owner-only; public catch defaults to district/waterbody derived server-side; separate explicit consent for exact public point. | M, W | No private coordinate retrievable via API, media, search, share, OG image or analytics | C |
| FR-04 | Today dashboard (mobile: Plan tab, any of the next forecast days; owner 16 Dec 2026): saved places, dated lunar windows, weather, tides, official advisories (admin-entered with source link and expiry). No catch probability or safety clearance. | M, W, Adm | Missing/stale feed labelled; station and timestamps visible | C (manual advisories P) |
| FR-05 | Trips with duration, conditions, zero catches. Catch diary: photo/manual entry, capture/upload/publication timestamps, species, size/weight, water type, bait/lure, gear tags (shop/product), story. Offline drafts. | M (offline), W | Offline draft survives restart; retries never duplicate | C |
| FR-06 | On-demand AI ID: up to three catalogue candidates or unidentified; Malayalam/English/scientific names; user confirms. Providers configurable by admin; per-user quota and global budget. | M, W, Adm | Ambiguity prompts another angle; manual logging works with AI off; caps enforced | C |
| FR-07 | Share card (photo, fish name, date, public locality, optional shop attribution); native share, copy caption. No public web link (owner, 2 Jan 2027). | M, W | Private/deleted link reveals nothing; no EXIF GPS | C |
| FR-08 | Community: district/water/species feeds; post types catch and story; comments, reactions, optional follows; report/block; moderation with appeals. | M, W, Adm | Block enforced server-side; history retained; unpublish revokes access | C |
| FR-09 | Clubs: organiser verification, event rules, dates, eligible species/waters, entries, review, results, sponsored labels; integrity checks (in-app capture window, duplicate-photo detection). | Org, M, W, Adm | One pilot event; verified results only; no private coordinates | C (integrity checks P) |
| FR-10 | Verified shop profile with location and hours; staff roles; offers with price, validity, stock indication, pickup/delivery, terms, sponsored label; gear tags link to products/shops. | Mer, M, W, Adm | Shop A cannot edit shop B; expired offers cannot redeem | C |
| FR-11 | Referral funnel: clicks, claims, redemptions and merchant-verified purchases stored separately; single-use hashed codes; QR redemption on phone browser; merchant enters purchase amount at redemption to verify a non-checkout purchase. | Mer, M, W | Concurrent redemption succeeds once; clicks never count as sales | C (verification rule P) |
| FR-12 | Later commerce: one shop per order, variants, reservation, server prices, checkout, pickup/delivery, acceptance, dispatch, refunds, support. | M, W, Mer, Adm | No oversell; expired reservation releases once | C, gated |
| FR-13 | Marketplace payments: provider settlement, commission ledger, settlements/payouts, GST/TCS lines, refunds; signed idempotent callbacks. | Mer, Adm | Duplicate callbacks one effect; late payment to reconciliation | C, gated (tax detail P) |
| FR-14 | Shop-managed delivery first, courier adapter later; PIN coverage, quote, tracking, exceptions. | M, W, Mer, Adm | Manual tracking fallback; failed delivery supported | C, gated |
| FR-15 | Admin: users, role grants, verification queues, moderation, species/place/advisory curation, reconciliation, audit, configuration. Privileged actions need role, MFA and recorded reason. | Adm | Every privileged action audited with actor and reason | C |
| FR-16 | Blogs/education: bilingual editorial workflow (draft, review, publish), public SEO pages. | W, M (read), Adm | Drafts hidden from guests; localized metadata | C |
| FR-17 | Diary analytics: personal stats (species counts, personal bests, conditions vs catches including zero-catch trips). Advanced analytics may become premium. | M, W | Stats computed from own data only | C need (brief); detail P |
| FR-18 | Notifications: push (FCM), in-app inbox, email for merchant/admin; categories (social, events, offers, orders, system); per-category opt-out; dedupe. | M, W, Mer, Org, Adm | Opt-out respected; no duplicates | P |
| FR-19 | Support: help pages, contact form creating tickets, WhatsApp click-to-chat, moderation appeals, grievance officer contact; response targets configurable. | M, W, Mer, Adm | Ticket lifecycle tracked; appeal reaches different reviewer | P |
| FR-20 | Feature flags and admin configuration: flags by role, region, app version, percentage; typed config (quotas, budgets, min app version, banner, contacts); all changes audited. | Adm (all read) | Flag change effective within 1 minute; audit entry written | C |
| FR-21 | AI provider configuration and spend controls: provider registry, fallback order, per-user quotas, global budgets, alerts at 50/80/100%, kill switches. | Adm | Calls stop gracefully at 100% budget | C |
| FR-22 | Operational cost monitoring: usage of AI, SMS, maps, weather recorded; monthly cost dashboard including manual invoice entries; unit cost metrics. | Adm | Dashboard shows month-to-date cost per provider | C |
| FR-23 | Geographic expansion: region hierarchy (country, state, district) with time zone, locale and enabled flag; content, providers and flags region-scoped. | Adm, all | New region enabled by data and curation, no code change | C |

## 4. Portal workflows (summary; screens in doc 04)
- Merchant [C need, P detail]: apply → submit evidence → admin verification → add staff → create offer (bilingual, preview) → publish → redeem at counter (QR or code) → dashboard and CSV export. Later: catalogue, inventory, orders, settlements.
- Organiser [C need, P detail]: apply → verification → create event (rules, dates, species, scoring, sponsors) → review entries (zoom, capture time, duplicate flag) → accept/reject with reason → publish results.
- Admin [C need, P detail]: users and role grants; verification queues; moderation with timers and appeals; curation (species, places, advisories, blogs); configuration, flags, AI providers and budgets; cost dashboard; support tickets and data requests; audit viewer; later finance.

## 5. Journeys and channels
Angler: select locality → conditions → plan trip → capture/log → optionally identify → confirm → save privately → explicitly publish/share → discover tagged gear. Mobile tabs: Today, Map, Log Catch, Community (includes clubs/events), Shops; profile holds diary, trips, analytics, settings. Customer web: public discovery, SEO pages (places, species, blogs, public posts), account, diary, posts, offers, later checkout; camera/GPS/offline per browser support with manual fallbacks. No native merchant/admin app initially.

## 6. Pilot success and constraints
Measure post-event return rate, confirmed redemptions, verified merchant demand, upload reliability, order resolution effort, cost per active user. No paid commerce until legal entity, seller onboarding, tax, settlement and refund responsibilities are confirmed. No unverified access or marine-safety promises. No exact private coordinates in telemetry. Separate production database before real users [C].

## 7. Open decisions
Domain (D-13; Android ID decided: com.aifexis.koooi), sign-in methods (D-20), age policy (D-24), AI providers and budget (D-25), map/weather providers (D-26), catalogue owner (D-27), pilot partners (D-28), production setup (D-29), commerce legal (D-30), retention periods.
