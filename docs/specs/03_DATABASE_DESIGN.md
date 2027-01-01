# KOOOI | Database design

Version 0.2 draft (7 Dec 2026) — logical schema, not an executable migration. Labels: [C] from v0.1/baseline, [P] added in v0.2.

## 1. Conventions
UUID primary keys; timestamptz UTC; created_at/updated_at; explicit FK deletion policy; INR minor units as integer plus currency column; PostGIS geography(Point,4326) for points and geometry for areas, GiST indexes; localized text via translation tables keyed by locale (ml, en, hi, ar), since paired per-language columns do not scale to four languages (D-31) [P]; `version` integer on client-synced rows [P]. Schemas: `public` (API-exposed, RLS), `private` (not exposed: outbox, rate limits, provider secrets references, internal jobs) [P]. Local config sets `auto_expose_new_tables=false` and removes graphql_public [P].

## 2. Tables
Access: O owner, P approved public projection, S server-only writes, R role-scoped, M membership-scoped.

| Area | Table | Key fields and constraints | Access | Status |
|---|---|---|---|---|
| Identity | profiles | id→auth.users, display_name, locale, region_id, units, visibility, birth_year_attested | O update; P safe projection | C (+fields P) |
| Identity | platform_roles, role_grants | role key; user_id, role, granted_by, reason, expires_at, revoked_at | R (admin) ; S | P |
| Identity | consents | user_id, consent_type (terms, privacy, exact_location, marketing, ai_training), version, granted_at, withdrawn_at | O read; S write | P |
| Identity | data_requests | user_id, type (export, delete), state, due_at, completed_at | O read; R support | P |
| Geography | regions | id, parent_id, level (country/state/district), names, geometry, time_zone, default_locale, enabled | P read; R curator | P (replaces districts) |
| Geography | waterbodies | region_id, names, type, geometry (line/polygon), source | P; R curator | C (+geometry P) |
| Places | private_spots | owner_id, point, label, notes, version | O | C |
| Places | public_places | waterbody_id, point, access_status, source, verified_at, moderation_state | P; R curator | C |
| Places | place_submissions | submitter_id, proposed_point, evidence, state | O; R moderator | C |
| Places | advisories | region_id, source_name, source_url, severity, text_ml/en, starts_at, expires_at | P; R curator | P |
| Diary | trips | owner_id, private_spot_id, start/end, conditions, zero_catch, client_uuid, version | O | C |
| Diary | catches | owner_id, trip_id, client_uuid unique per owner, capture_at, upload_at, species_id nullable, weight_g, length_mm, water_type, bait, story, private_point, public_locality_id (server-derived), version | O | C (+fields P) |
| Diary | catch_gear_tags | catch_id, shop_id, product_id, offer_id | O; aggregate to shop | P |
| Media | media | owner_id, catch_id, private_path, checksum, perceptual_hash, upload_state | O | C (+phash P) |
| Media | media_variants | media_id, kind (display, thumb, public), path, width, height | O / P when published | P |
| Species | species, species_aliases | scientific_name, common names per locale (translation table), region scope, protected_status, season_notes, source, review_state; alias, locale, region | P approved; R curator | C (+fields P) |
| Species | species_reference_photos | species_id, path, source, licence | R curator | P |
| AI | ai_providers | key, capability, model, enabled, priority, region_ids, cost_per_call_minor, timeout_ms | R admin; S | P |
| AI | identification_runs | owner_id, catch_id, provider_key, model_version, candidates, status, latency_ms, cost_minor | O read; S | C (+fields P) |
| AI/ops | ai_usage, provider_usage | user_id, feature, provider_key, units, est_cost_minor, outcome, occurred_at | S; R admin | P |
| Ops | budgets | provider_key or feature, period (day/month), limit_minor, alert_thresholds | R admin | P |
| Ops | cost_entries | provider, month, amount_minor, source (metered/manual invoice) | R admin/finance | P |
| Ops | feature_flags | key, enabled, rules (roles, regions, min_app_version, percentage), description | read via RPC; R admin | P |
| Ops | app_config | key, typed value, description | read via RPC; R admin | P |
| Ops | rate_limit_counters (private) | subject, bucket, window_start, count | S | P |
| Community | posts | author_id, post_type (catch, story), catch_id nullable, body, locale, public_locality_id, explicit_public_point nullable, sanitized_caption, published_at, state | P published; author via RPC | C (+fields P) |
| Community | public_media | post_id, variant_id, state | P authorized | C |
| Community | comments, reactions, follows, blocks | actor_id, target_id, state; unique actor/target | scoped; block enforced | C |
| Moderation | reports, moderation_actions, appeals | reporter_id, target, reason, state, due_at; actor_id, action, reason; appeal_of, reviewer_id, outcome | reporter limited; R moderator | C (+appeals, due_at P) |
| Content | articles, article_translations | author_id, state (draft/review/published), region_id; locale, title, body, slug, seo fields | P published; R curator | P |
| Notifications | device_tokens, notification_preferences, notifications | user_id, platform, token; category, channel, enabled; user_id, category, payload, read_at, dedupe_key unique | O; S | P |
| Support | support_tickets, ticket_messages | requester_id, category, state, priority, assigned_to; ticket_id, author_id, body | O; R support | P |
| Clubs | clubs, club_memberships | club_id, user_id, role, verification | P safe; M | C |
| Clubs | events, event_entries | club_id, region_id, point, rules, eligible species/waters, scoring, starts/ends, sponsored, state; catch_id, entrant_id, review_state, flags (duplicate, outside window), score | P published; M organiser | C (+fields P) |
| Shops | shops, shop_memberships | name, region_id, point, address, hours, verified_at, state; user_id, role (owner, manager, staff) | P verified; M | C (+fields P) |
| Shops | verification_documents | subject (shop/club), private_path, type, reviewed_by, state | M owner; R admin | P |
| Shops | products, variants | shop_id, sku unique per shop, names, price_minor, active | P active; M | C |
| Offers | offers | shop_id, product_id, validity, terms, price_minor, stock_indicator, fulfilment_modes, sponsored, state | P active; M | C (+fields P) |
| Offers | claims, redemptions | offer_id, user_id, code_hash unique, claimed_at, expires_at; claim_id, redeemed_by_staff, redeemed_at, purchase_amount_minor | O / M scoped | C (+claims P) |
| Offers | referral_events | offer_id, event_type (view, click, claim, redeem, purchase), attribution_id, occurred_at | S; aggregate M | C |
| Commerce | addresses | user_id, name, phone, line1/2, city, pin_code, region_id | O | P |
| Commerce | orders, order_items | buyer_id, shop_id, state, currency, totals, discount, shipping; variant_id, qty, price snapshot | buyer / M | C |
| Commerce | inventory, reservations | variant_id, on_hand, reserved; order_id, qty, expires_at, state | M read; S | C |
| Commerce | payments, provider_events | order_id, provider_id unique, amount, fee_minor, state; provider/event_id unique, digest | S; limited projection | C (+fee P) |
| Finance | commission_ledger, refunds | basis_minor, rate_bps, amount_minor, event_type, provider_ref; refund amount/state | append-only S; scoped views | C |
| Finance | settlements, payouts, tax_lines | shop_id, period, gross, commission, fees, tcs, net, state; provider_ref; order_item_id, tax_type, rate_bps, amount_minor | S; M own; R finance | P |
| Fulfilment | shipments, shop_service_pins | order_id, provider_ref, tracking, state; shop_id, pin_code | buyer/M; S | C (+pins P) |
| Forecast | forecast_cache | grid/locality, date, time_zone, algorithm_version, result, expires_at; unique composite | S; P safe | C |
| Audit | audit_log, outbox (private) | actor, action, entity, reason, request_id, aal; event_type, payload, state, attempts | R admin; S | C |

## 3. Policy and transaction rules
- RLS on every exposed table, default deny; explicit grants (no auto-expose); negative tests with every migration. Detailed policy design is kept outside this repository while it is public (D-11).
- Private storage paths prefixed by owner; random object names; public media only via publication; unpublish revokes and rotates paths.
- Public locality derived server-side from private_point via region/waterbody geometry; catch_id joins never expose private_point.
- Atomic stock reservation with conditional update; reserved ≤ on_hand; expiry worker releases once.
- Unique idempotency keys: uploads, redemptions, checkout, provider events, notifications (dedupe_key).
- Ledger append-only; refunds as reversing entries.
- Deletion workflow removes public content, media and private records; legally required financial records minimized/pseudonymized per approved retention.

## 4. Migration order
extensions/schemas/roles → identity, roles, consents → regions/geography → flags, config, audit, rate limits → diary and media → species and AI registry/usage → publication/community/moderation → content and notifications → support → clubs/events → shops/offers → commerce → finance → tests. Each migration reviewed; applied to hosted dev only with approval.

## 5. Implementation status (Sprint 2, local only)
Implemented as migrations in `supabase/migrations` with pgTAP tests, not yet applied to the hosted project: profiles, platform_roles, role_grants, consents, regions with region_translations, feature_flags, app_config, audit_log (in the `private` schema). Clients read flags, public config and localized regions through functions (`get_flags`, `get_config`, `list_regions`); admin changes go through audited functions. Region names use a translation table, as proposed for D-31.

Home location (owner, 1 Jan 2027): `profiles.home_name`, `home_country_code`, `home_lat`, `home_lng` (rounded to 0.1 degree) hold any town in the world and are written only through `set_home_place`, which also derives `region_id` when the town is in a known region. `region_id` is empty elsewhere; region-scoped content must handle that.
