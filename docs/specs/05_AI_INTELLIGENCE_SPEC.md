# KOOOI | AI intelligence specification

Version 0.2 draft (7 Dec 2026). FR-04, FR-06, FR-21. Labels: [C] confirmed, [P] proposed, [A] awaiting approval.

## 1. Principles [C]
AI proposes candidate species only; never definitive species, edibility, legality or safety. Deterministic astronomy is not an AI task. Manual logging always works without AI. No training on user photos without separate informed consent and provider review.

## 2. Fish identification
- User requests ID after capture/import. Server strips EXIF, re-encodes, resizes, validates MIME/size/dimensions; sends coarse region and water type only if permitted. Never private coordinates.
- Response contract (provider-independent): status identified_candidates | unidentified | error; up to three catalogue species IDs, rationale, optional model score (not calibrated probability). Unknown IDs and malformed output rejected. Never invent Malayalam names.
- Store provider key, model version, candidates, latency, cost, and user confirmation separately.
- Ambiguity → ask for another angle; allow manual entry and correction.
- Fallback [P]: unidentified catches can be offered to curators (and later community) for identification.

## 3. Configurable providers [C requirement, P design]
- `ai_providers` registry: key, capability (vision_id; later text), model, enabled, priority (fallback order), region scope, cost rates, timeout.
- One Edge Function per capability with provider modules behind a common interface; provider secrets in Supabase function secrets only.
- Admin switches provider/model/fallback order without redeploy; change audited.
- Shadow evaluation mode: run a second provider on a sample of curator-labelled photos; compare before switching.
- Provider terms must confirm no training on submitted images and acceptable data location [A].

## 4. Spend controls [C requirement, P defaults]
| Control | Default |
|---|---|
| Per-user quota | 10 IDs/day at pilot (configurable) [A D-25] |
| Global budgets | Daily and monthly per provider, set by owner [A] |
| Alerts | 50%, 80%, 100% to admins |
| At 100% | Calls stop; app shows manual-entry fallback |
| Kill switch | Feature flag `ai_id_enabled`, effective ≤1 min |
| Abuse | Rate limits per user/device/IP; image size caps |
Every call records ai_usage (user, feature, provider, units, estimated cost, outcome). Raw images and sensitive prompts not logged.

## 5. Species catalogue [C need, A owner]
Curated: scientific, English, Malayalam, local aliases, region scope, protected status, season notes, source, review status, reference photos with licence. Reference ICAR-CMFRI Kerala fish names (https://eprints.cmfri.org.in/3635/). Pilot target [P]: 40–60 common species in the pilot district, ≥20 verified photos each. Catalogue owner awaiting decision (D-27). Region-scoped so new states add species by data.

## 6. Fishing windows [C]
Sunrise/sunset, moonrise/moonset, upper/lower transits, phase via tested astronomy library using date, coordinates and the region's time zone (Asia/Kolkata for Kerala). Transit windows 2 h centred; rise/set 1 h centred. Handle midnight crossings and missing events. Cache by grid/date/time zone/algorithm version. Tide and weather separate with source/station/time/freshness. No numeric catch probability; advisories override promotion; never imply safe passage. Personalized suggestions later, opt-in, coarse location, explainable, only after validation.

## 7. Evaluation [C, P targets]
Curator-labelled set split by specimen/source. Measure top-1/top-3, abstention, wrong confident answers, latency, cost per call, by species and language. Release gate set after baseline [A]. Test malformed responses, outage, budget exhaustion, provider switch, deletion. Provider choice, budget, thresholds and retention awaiting approval (D-25).
