# KOOOI | Monetization specification

Version 0.2 draft (7 Dec 2026). Labels: [C] confirmed, [P] proposed, [A] awaiting approval. No approved pricing.

## 1. Principles [C]
Pilot: free angler access, measured referrals and merchant offers. Later: premium digital features, labelled sponsorship, physical-goods commission. Never paywall official advisories, privacy controls or account deletion. Merchant GMV is not platform revenue. No live money handling until legal and provider gates pass.

## 2. Revenue streams
| Stream | Mechanism | Gate | Status |
|---|---|---|---|
| Merchant offers | Free pilot; later listing/subscription or verified referral fee; billed by web invoice, not app stores | Merchant willingness, attribution accuracy | C (billing route P) |
| Sponsored placement | Labelled offer/event placement; no disguised ranking | Disclosure, moderation | C |
| Premium angler | Advanced analytics (FR-17), forecast convenience, higher AI allowance; via Play Billing where required | Retention, cost, store review | C (scope P) |
| Marketplace | Configurable commission on eligible merchandise | Legal entity, seller onboarding, settlement, refunds, GST (D-30) | C gated |

## 3. Attribution funnel [C, verification P]
Views, clicks, claims, redemptions and merchant-verified purchases stored separately. Unique hashed code, validity, shop scope, single-use transaction, fraud review. Non-checkout purchase verified when shop staff enter the purchase amount at redemption (optional receipt photo) [P]. Merchants see aggregates only, no angler personal data.

## 4. Ledger [C, extensions P]
Integer minor units and basis points; rate and basis snapshotted at purchase; rounding per item, reconciled to order total. Commission basis excludes shipping by default [P]; discounts and tax treatment by agreement [A]. Example: ₹1,000 eligible merchandise × 5% = ₹50 before refunds. Partial refunds reverse proportional commission per agreement and provider transfer-reversal rules. Track separately: gross merchandise, discounts, shipping, tax lines (GST, TCS) [P], provider fees [P], platform commission, seller settlement, payouts [P], refunds, reconciliation differences. Never mark payout complete without provider confirmation.

## 5. Unit economics and cost controls [C requirement]
- Record usage and estimated cost per provider (AI, SMS, maps, weather) and monthly invoices (Supabase, Vercel) in cost tables; admin cost dashboard (FR-22).
- Unit metrics: cost per monthly active user, per catch logged, per AI ID, per redemption.
- Contribution = net platform revenue − variable costs.
- Budgets, quotas and alert thresholds per provider; kill switches for paid features (doc 05, doc 02).
- No spend, plan upgrade or new environment without owner approval (D-06).

## 6. Open decisions [A]
Pricing, commission rate, refund policy, advertising consent, tax treatment, premium scope, merchant fee model.
