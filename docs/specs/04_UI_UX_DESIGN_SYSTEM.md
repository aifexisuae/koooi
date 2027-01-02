# KOOOI | UI/UX design system

Version 0.2 draft (7 Dec 2026). Labels: [C] confirmed, [P] proposed, [A] awaiting approval.

## 1. Principles [C]
Original design, not a clone. Malayalam-first; four-language template (ml, en, hi, ar) with string parity (D-31). WCAG 2.2 AA target; 48 dp touch targets; keyboard navigation and visible focus on web; never colour alone for status; no text embedded in images. Final logo, colours and imagery need owner approval [A].

## 2. Design tokens [P]
- One token source (JSON) generating Flutter ThemeExtension and Tailwind theme variables: colour (vibrant palette with blue as the base, per owner feedback 7 Dec 2026: option B 'ocean blue + sunshine yellow' chosen by the owner: ocean blue primary #0057B8, teal secondary #007C7C, sunshine yellow accent #FFC233, aqua and leaf green highlights, cool slate neutrals; semantic success/warning/danger/info; all text pairs at least 4.5:1, checked in CI). Users can switch colour theme in Settings (owner, 7 Dec 2026): ocean (default), electric blue and coral, indigo and pink, navy and lime; each theme overrides only the blue, aqua and accent roles, is contrast-checked in CI, and is saved on the device (mobile) or in the browser (web), never on the server, type scale, spacing (4-pt grid), radius, elevation, motion.
- Fonts: Noto Sans Malayalam, Noto Sans Devanagari and Noto Sans Arabic with Noto Sans for Latin; verify shaping and line height; budget 30–50% string expansion for Malayalam.
- Outdoor use: high-contrast mode, large primary actions, one-handed Log Catch. Dark theme optional, not a pilot need.

## 3. Localization UX [C need, P design]
- First launch defaults to Malayalam with a visible language switch; choice persists on device and in profile.
- Web URLs /ml/..., /en/..., /hi/..., /ar/... with hreflang; private pages noindex.
- Arabic is right-to-left: layouts mirror, use logical start/end spacing (never left/right), keep numbers, maps and media unmirrored; directional icons flip.
- Numbers, dates and units formatted per locale; species shown with Malayalam, English and scientific names.
- Native-speaker review and glossary sign-off each phase.

## 4. Customer screens (mobile)
The customer website is closed (owner, 2 Jan 2027).

| Screen | Content and interaction | States |
|---|---|---|
| Onboarding | language, region/locality, optional location permission, sign-in or guest, age attestation [P], consents | denied permission, offline, invalid input |
| Plan (Fishing Planner; was Today, owner 16 Dec 2026) | tide scene that scrolls sideways through at least a week of tides, with a sky that follows the hour (owner, 26 Dec 2026), a boat marking the hour, the hour's readings on the first card (waves in feet, then metres), hourly timeline on the same clock, 7-day date strip with calendar and a bar for each day's highest waves in feet (wind inland; "Living water", owner 31 Dec 2026), selected-day outlook (weather, wind, waves, rain, tides, dated lunar windows), compare days, day details, place switcher (GPS, own spots, public places), advisory banner and official warnings link for the place shown (INCOIS, NCM or WMO), checklist and trip shortcuts; each person can hide and reorder the cards, saved on the phone, except the tide scene, safety notices, warnings link and fishing rules (owner, 26 Dec 2026); no day score | stale, unavailable day, missing tides, offline, loading, empty |
| Map | full-screen map with floating search and a pull-up sheet: Fishing, Boating and Weather presets set the layers, and record, mark and SOS stay in reach when the sheet is down (owner, 31 Dec 2026); search (Malayalam and transliterated), water/district/access filters, shop/event layers, pin details, save private, submit correction | denied GPS, tile error, no results |
| Log Catch | camera/gallery/manual, editable time/location, AI suggestions, weight/length, bait, gear tags, story, privacy | draft, queued, uploading, failed, confirmed |
| Diary | underwater header with totals, and a tide picture on catches logged with a tide (owner, 31 Dec 2026); private timeline, trips incl. zero-catch, filters, edit/delete, analytics tab (FR-17) | offline, empty, conflict |
| Share preview | sanitized card, "what becomes public" preview with map blur, attribution, explicit publish | private default, link revoked |
| Community | sea header (owner, 31 Dec 2026); feeds, catch and story posts, comments, reactions, report/block, Clubs & events entry point | moderation, blocked, deleted |
| Clubs/events | event rules, entry submission, results | closed, pending, rejected |
| Shops | verified profile, offers, claim code (QR), validity, terms | expired, redeemed, unavailable |
| Notifications | inbox, category settings | empty, opted out |
| Help & support | help articles, contact form, WhatsApp link, ticket status, grievance contact, appeals | submitted, resolved |
| Account | profile, privacy, consents, export, delete (re-auth) | pending deletion |
| Checkout (later) | one shop, stock, delivery/pickup, totals, payment and status | expired, pending, failed, refunded |

Mobile tabs: Plan (route /today), Map, Log Catch, Community, Shops; profile holds diary, trips, analytics, settings.

## 5. Merchant portal (web version closed, owner, 2 Jan 2027) [C need, P screens]
Apply & verification status; shop profile (location, hours); staff invite/revoke; offer builder with bilingual preview, sponsored toggle; redemption console (scan QR / type code, confirm once, purchase amount); dashboard (views, clicks, claims, redemptions, verified purchases) with CSV export; notifications. Later: catalogue and bulk CSV, inventory, order queue, returns, settlements.

## 6. Organiser portal (web version closed, owner, 2 Jan 2027) [C need, P screens]
Apply & verification; club profile; event builder (rules, dates, species, waters, scoring, sponsors); entry review (photo zoom, capture time, duplicate/outside-window flags, accept/reject with reason); results publish and share card; appeals.

## 7. Admin app (separate) [C in principle, P screens]
MFA sign-in; dashboard; users (search, suspend, restore, role grants with reason); verification queues (shops, organisers, place submissions); moderation queue with timers and appeals; curation (species with photos and aliases, places on map, advisories, blog CMS); configuration (feature flags, app config, AI providers, budgets); cost dashboard; support tickets and data requests; audit log viewer; later finance and reconciliation. Destructive actions need reason and confirmation; step-up auth for role grants and refunds.

## 8. Interaction rules [C]
Skeletons sparingly; clear retry; non-blocking progress; visible offline status; no optimistic success for payment or redemption; separate save from publish; confirm destructive actions with undo where safe.

## 9. Testing
Malayalam text expansion, Arabic RTL mirroring, Hindi and Arabic shaping, 200% text scale, screen readers (TalkBack, VoiceOver later, NVDA/VoiceOver on web), keyboard-only, low bandwidth, sunlight contrast. Wireframes for all five surfaces approved before Phase 2 build of each.
