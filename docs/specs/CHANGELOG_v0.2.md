# KOOOI specs v0.2 — changelog (7 Dec 2026)

Draft for owner sign-off. Labels in every document: [C] confirmed, [P] proposed, [A] awaiting approval. SOURCE_BASELINE.md is unchanged and remains the reference for intent.

| Doc | Main changes from v0.1 |
|---|---|
| 01 Product | Owner decisions D-01–D-16 applied (name Koooi; ID/domain deferred). Surface mapping per FR. New FR-17 diary analytics, FR-18 notifications, FR-19 support/grievance, FR-20 flags/config, FR-21 AI providers and spend controls, FR-22 cost monitoring, FR-23 geographic expansion. Portal workflows. Post types; organiser integrity checks; manual advisories; 18+ proposed. |
| 02 Architecture | Verified repo versions. Target layout incl. apps/admin and packages/contracts. Rule placement (RPC vs Edge Functions vs Next). Flutter and web stacks. Offline sync design. Flags/config/provider registry/cost design. Environments within existing projects; production before real users. Sprint 1 repo fixes. |
| 03 Database | ~25 tables added (roles, consents, data requests, regions with geometry, advisories, gear tags, media variants, AI registry/usage, budgets, cost entries, flags, config, rate limits, articles, notifications, support, verification documents, claims, addresses, settlements/payouts/tax lines, service PINs). Private schema; MFA (AAL2) in policies; migration order updated. |
| 04 UI/UX | Design tokens, Malayalam fonts, localization UX, screens for notifications/help/account, merchant, organiser and admin screen inventories. |
| 05 AI | Provider registry and shadow evaluation; spend controls with defaults; catalogue targets and owner; region scoping. |
| 06 Integrations | Auth (Google, email OTP, SMS with DLT), push, email, analytics, crash reporting, WhatsApp, manual advisories; Indian map boundary criterion; usage/cost recording. |
| 07 Security | SEC-11–SEC-16 (abuse/rate limits, redemption codes, deep links, supply chain, pen test, public-repo hygiene); mandatory MFA; Indian legal flags for counsel. Kept out of the public repo. |
| 08 Monetization | Verified non-checkout purchase rule; settlements, payouts, fees, GST/TCS; merchant billing via web invoice; cost monitoring and unit metrics. |
| 09 Roadmap | Founder-led model and estimates; phases 0–8 with split 4A/4B/4C; approved Sprint 1; spend gates per phase. |
| 10 Testing | T19–T26 (MFA/roles, audit immutability, notifications, flags, cost, regions, abuse, support); pgTAP and Playwright; load, pen test and Malayalam QA before pilot. |
| CLAUDE.md | Owner decisions, public-repo rule, PR workflow, rule placement, organiser portal, i18n and flags in definition of done. |

**Post sign-off amendment (7 Dec 2026), D-31:** language template is Malayalam, English, Hindi and Arabic (Arabic RTL). Updated 01, 02, 03 (translation tables instead of paired ml/en columns, proposed), 04, 09 (S1-08), 10 (T16) and CLAUDE.md.

**Post sign-off amendment (7 Dec 2026), D-31 scope:** the admin app (apps/admin) is English-only; the four-language rule applies to user-facing mobile, customer web, merchant and organiser surfaces. Updated 01 and CLAUDE.md.

**Amendment (2 Jan 2027), no web access for users:** replaces D-02 and D-03. Anglers, shops and clubs use the phone app only; the website keeps the legal pages and the admin app stays separate. Public share links are gone; appeals and data download moved into the app. Updated 01, 02, 04, CLAUDE.md and the READMEs.

**Amendment (2 Jan 2027), private fishing groups (owner decisions):** groups, group trips and, later, shared expenses are in scope, after personal records. Stage 1 is groups and basic trips, behind the flag `groups.private` (off). Friends without an account can be added by name and take their place later with a personal code. Groups are in the phone app only: no customer web pages and no invite web links, people join with a code or its QR picture. Group names, people and trips are visible to the group's members only; a person is identified inside a group by a member id, never by their account. When an account is deleted its places in groups stay as "former member" without a name, so later shared expenses still add up.

**Amendment (2 Jan 2027), shared expenses in groups (owner decisions):** stage 2 adds expenses, balances and a suggestion of who pays whom, per trip and for the group's general costs, behind the flag `groups.expenses` (off). Amounts are whole minor units; the server alone works out shares and balances, and balances are never stored. The suggestion is the provably smallest number of payments up to 16 people and a valid, possibly longer, plan above that. Anyone an expense includes can challenge it, and every challenge must be settled before the expenses can be closed (stage 3). Only the person receiving a payment confirms it (stage 3). Koooi moves no money. A trip uses one currency. An expense added offline waits on the phone and is sent once.

**Amendment (2 Jan 2027), closing and settling shared expenses (owner decisions):** stage 3, behind the same flag `groups.expenses`. The organiser or an admin closes a trip's expenses once every challenge is settled and no payment waits for an answer; the plan is kept and expenses are locked. People pay each other outside Koooi and record it, in full or in parts. Only the receiver confirms, disputes or reverses; for a receiver without an account the organiser or an admin does, and the payer only when nobody else can. Reopening needs a reason and keeps confirmed payments. Members read the full history; people who left see only their own part and can still settle it.

**Amendment (2 Jan 2027), planning a group trip together:** stage 4, first part. A trip can have a meeting point written as text (no position is stored) and notes, each person answers whether they come (the organiser answers for friends without an account), and the group keeps a list of what to bring. Groups can save ways to share a cost. On the phone, expenses can be searched and exported as a spreadsheet. Somebody who is not coming is not preselected for new expenses.

Still awaiting owner decisions: D-13 Android ID/domain, D-17 weekly hours, D-18–D-30 (see Phase 0 Assessment).
