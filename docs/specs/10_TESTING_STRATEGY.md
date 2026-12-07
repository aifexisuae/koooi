# KOOOI | Testing strategy

Version 0.2 draft (7 Dec 2026). Labels: [C] confirmed, [P] proposed. Synthetic fixtures only; no production credentials. Never claim tests passed without execution.

## 1. Test layers
Unit (domain rules), SQL/pgTAP (RLS, RPC, constraints) against local Supabase [P], integration against hosted dev only with approval, provider contract tests with fixtures, Flutter widget/integration tests, web E2E (Playwright) [P], accessibility, manual real-device rehearsal.

## 2. Scenarios
| Test ID | Scenario | Expected result | Status |
|---|---|---|---|
| T01 FR-01 | guest write, invalid session, deletion, export | denied; expiry handled; deletion propagates; export complete | C |
| T02 FR-02/03 SEC-02 | GPS denied; private pin queried by other user, via search, OG image, analytics | manual locality; no private point anywhere | C |
| T03 FR-04 | lunar event across midnight, no rise/set, missing tide, expired advisory | correct date/window; unavailable labelled; banner hidden | C |
| T04 FR-05 | old gallery photo, offline draft, restart, retry, two-device edit | capture time editable; draft restored; one catch; conflict notice | C |
| T05 FR-06/21 | similar species, malformed AI, outage, quota hit, budget 100%, provider switch | candidates or abstain; manual path; calls stop at cap; switch without redeploy | C |
| T06 FR-07 | EXIF GPS, private/deleted share link | stripped; no leakage | C |
| T07 FR-08 | block/report, abuse, unpublish, appeal | server-side enforcement; audit; revoked; appeal to other reviewer | C |
| T08 FR-09 | late/ineligible/duplicate-photo entry; organiser review; organiser of club A on club B | rejected/flagged; verified results only; denied | C (+P) |
| T09 FR-10/11 | cross-shop write, expired offer, 50 concurrent redemptions, code brute force | denied; rejected; one success; lockout | C (+P) |
| T10 FR-12 | two buyers last item, expired reservation | no oversell; released once | C |
| T11 FR-13 | invalid signature, duplicate/out-of-order callback, late payment | rejected; one effect; reconciliation | C |
| T12 FR-13 | partial refund, commission and TCS reversal | ledger balances with provider | C (+TCS P) |
| T13 FR-14 | courier timeout, failed delivery, manual tracking | support path; no false delivered | C |
| T14 FR-15/16 | non-admin moderation, draft blog access | denied; audited; hidden | C |
| T15 SEC-01/04 | full RLS matrix, storage URL guessing, secret scan | no unauthorized access or exposed credentials | C |
| T16 | ml/en/hi/ar string parity, Arabic RTL mirroring, 200% text, keyboard, screen readers | no clipping; labels and focus correct | C |
| T17 | weak network, pagination, large image, retry | bounded bandwidth; no duplicates; clear errors | C |
| T18 | backup restore, migration rollback rehearsal | documented recovery | C |
| T19 SEC-03 | admin route without MFA; role grant; expired grant | denied without AAL2; grant audited; expired grant ineffective | P |
| T20 FR-15 | attempt to update/delete audit or ledger rows | rejected | P |
| T21 FR-18 | notification opt-out, duplicate event | not sent; single delivery | P |
| T22 FR-20 | flag toggle by role/region/version; non-admin change | effective ≤1 min; denied | P |
| T23 FR-22 | usage recorded per provider; budget alert thresholds | dashboard totals match; alerts fire at 50/80/100% | P |
| T24 FR-23 | enable a second test region with synthetic data | works without code change | P |
| T25 SEC-11 | OTP flood, posting flood | captcha/limits trigger | P |
| T26 FR-19 | ticket lifecycle, grievance contact visible | tracked; reachable | P |

## 3. Execution and gates
- On every PR [C]: lint, typecheck, unit/widget tests, web build, secret scan, dependency audit; migration + RLS tests when SQL changes [P]; E2E for changed paths.
- Before pilot: full RLS matrix (anon, two anglers, two shops, organiser, moderator, admin); real Android camera/gallery/GPS; responsive browsers; low bandwidth; deletion and restore rehearsal; load test of feed/map/forecast at pilot scale [P]; independent security review [P]; native-speaker Malayalam QA [P].
- Before commerce: provider sandbox, concurrency, replay, refund, reconciliation.
- Gate: zero unresolved critical/high security defects, critical journeys pass, known issues documented, owner sign-off.
- Record commit, environment, fixture version, expected/actual, evidence, severity.
