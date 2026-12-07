# KOOOI | External integration specification

Version 0.2 draft (7 Dec 2026). Provider-neutral contracts. Labels: [C] confirmed, [P] proposed, [A] awaiting approval. No vendor account, purchase or spend without owner approval (D-06).

## 1. Common adapter rules [C]
Timeouts, bounded retry with jitter, correlation ID, rate limits, provenance, redacted logs. Each adapter writes provider_usage (units, estimated cost) [P] and respects budgets and kill-switch flags [C]. Secrets only in Supabase function secrets or Vercel server env. Mock adapters until each integration is approved.

## 2. Adapters
| Adapter | Input/output | Failure behaviour | Phase | Status |
|---|---|---|---|---|
| Maps | viewport, filters → licensed tiles/places, attribution | manual locality, cached permitted data; no scraping | 3 | C; provider A (D-26), must render India per official boundary rules |
| Astronomy | date, coordinates, time zone → events/windows/version | unavailable on invalid input; deterministic tests | 1 | C (library, no provider) |
| Weather | locality/time → wind, rain, marine fields, observed/forecast time, source | stale label or unavailable; official link | 3 | C; provider A (D-26) |
| Tides | station/locality/date → highs/lows, coverage, source | no invented tide; link official source; likely "link only" at pilot | 3 | C |
| Advisories | admin-entered text, source URL, severity, expiry (INCOIS, IMD) | banner hidden on expiry | 3 | P (manual until approved feed) |
| Vision AI | sanitized photo, coarse context → structured candidates | manual logging; quota/timeout message; fallback provider | 3 | C (registry per doc 05) |
| Auth: Google | OAuth → Supabase session | email fallback | 2 | P (D-20) |
| Auth: email OTP | email → OTP | resend limits | 2 | P (D-20) |
| Auth: SMS OTP | phone → OTP via DLT-registered Indian provider | captcha, per-number/IP limits, SMS budget | 2+ | A (D-20; spend) |
| Push | event → FCM to device tokens | in-app inbox remains; bounded retry; dedupe | 4A | P (free) |
| Email | transactional (merchant/admin, receipts) | retry; bounce handling | 4A | P (provider and cost A) |
| Analytics | privacy-safe events, no coordinates | drop on failure | 2 | P (free tier) |
| Crash reporting | Sentry with PII/location scrubbing | — | 2 | P (free tier) |
| Social sharing | sanitized image/caption/public URL → OS/browser share | copy caption/link | 1 | C |
| WhatsApp | user-initiated click-to-chat links | plain phone link | 4B | C (baseline); Business API later P |
| Payments (later) | order snapshot → checkout session; signed event → normalized status | pending/reconcile; never trust browser success | 6 | C gated; Razorpay Route candidate |
| Courier (later) | PIN/parcel → quote; accepted order → shipment; tracking events | manual tracking and support | 7 | C gated; Shiprocket candidate |

References: INCOIS https://incois.gov.in/site/SAMUDRA/index.html · Android sharing https://developer.android.com/develop/ui/compose/sharing/send · Instagram Stories (later) https://developers.facebook.com/documentation/instagram-platform/sharing-to-stories · Razorpay Route https://razorpay.com/route/ · Shiprocket https://apidocs.shiprocket.in/

## 3. Selection criteria
Maps: India coverage and boundary compliance, pricing/free tier, attribution, privacy, caching/offline rights. Weather: marine fields for Kerala coast, licence, cost. AI: accuracy on curated set, no training on inputs, latency, cost per call, data location. SMS: DLT support, Indian delivery rates, cost per OTP. All provider SLAs, quotas and licences verified before selection.

## 4. Webhook contract [C]
Verify signature against raw body before processing; reject invalid; unique provider/event ID; persist normalized event and digest; transaction applies a legal state transition once; acknowledge durable receipt; async retry and reconciliation. No raw card data. Courier gets fulfilment data only. Separate sandbox and live credentials; documented owner and rotation. Contract tests: timeout, duplicate, out-of-order, partial refund, schema change.
