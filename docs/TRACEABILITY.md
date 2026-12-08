# Requirements traceability

Source: plan section 19. Status is one of:

- **implemented-and-verified**: built, and the verification named in the plan row was run.
- **partially verified**: built or partly built; only some of the named verification was run.
- **unverified**: not built yet, or built with no verification run.
- **blocked**: cannot proceed here; the reason is stated.

Commands behind the evidence: `Scripts/ci.sh` (package tests on the Mac, lint, Release build, unit and UI tests on an iPhone 18 Pro simulator with iOS 27.0). Screenshots: `docs/evidence/`.

Evidence classes (plan 16.1): F fixture, S simulator, D device, R review, B beta. Motion, haptics and performance are never verified from F or S alone.

## Review recommendations (plan 19.1)

| ID | Requirement | Milestone | Files | Tests | Status | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | Blueprint Line vehicle system | M01, M03 | `BlueprintHero.swift`, `VehicleProfile.swift` | `ScreenshotTests`, `ScreenStateSnapshots.blueprint` | partially verified | S: hatchback and sedan drawn with component markers; golden images per body type in light, dark and increased contrast, reviewed by the implementer. Device and body-type recognition panel not run |
| C2 | Studio-Lift for owner photos | M00 spike, M03 | `Scripts/spike_studio_lift.swift` | Script run on 2 images | unverified | 40-photo set missing; pipeline smoke run only (SPIKES_M00) |
| C3 | Odometer Wheel with accessible equivalent | M01 | `OdometerWheel.swift`, `OdometerWheelModel.swift`, `OdometerForm.swift`, `OdometerSheet.swift` | `wheelCarriesToTheNextWheel`, `wheelStaysInRangeAndShortensMomentum`, `testWheelTurnsWithADrag`, `testTypedOdometerReadingUpdatesTheNumeral`, `testLowerReadingNeedsAChoiceAndAReason`, `testCancellingAChangedReadingAsksFirst`, `ScreenStateSnapshots` | partially verified | F + S pass; states imaged (SCREEN_STATES). Device feel and E2E22 (VoiceOver on device) not run; D-27 |
| C4 | Motion language with haptic and sound motifs | M01 | `Packages/GarageMotion` | `Motion` suite (7), `InterruptionTests` (3) | partially verified | F: tokens, timelines, haptic rate limit. S: E2E27 for the built sequences (first draw, vehicle switch, service stamp) interrupted at 25, 50 and 75 percent with stretched durations (D-32). Wheel momentum is not covered; Studio-Lift and recap are not built. No device, no 60 fps review |
| C5 | Hero numeral in an expanded system width | M01 | `HeroNumeral.swift`, `Typography.swift` | `sampleGarageShowsItsHeroItems`, `testHeroShowsTheEarliestDueItem` | partially verified | F + S: value matches the earliest-due rule; expanded width compiles against the iOS 26 floor. Device not run |
| C6 | Liquid Glass stance | M01 | `GarageScreen.swift` | `testAccessibilityAudit` | partially verified | S: system glass bars and one glass-prominent button; D-29. Device and design review not run |
| C7 | Corrected color tokens, full dark set | M01 | `Color+Tokens.swift` | `Tokens` suite (5) | partially verified | F in CI: every value snapshotted, contrast pairs pass (D-20). Human design review (R) not done |
| C8 | Friction reducers | M03 to M05, M09 | | | unverified | Not started |
| C9 | Labeled demo garage | M03 | | | unverified | Not started |
| C10 | Service Passport, tamper-evident history | M09 | | | unverified | Not started |
| C11 | Optional on-device intelligence | M09 | | | unverified | Not started |
| T1 | Immutable events with derived state | M02 | `GarageDomain`, `GarageData` | Domain 35, Data 8 | partially verified | F: ledger, supersede, tombstone, rebuild = incremental, tamper tests pass; UI use is M02 |
| T2 | Persistence and sync spike on the conflict question | M00, M10 | `GarageData` | `PersistenceSpike` | partially verified | Store half passed (F, S); two-device sync half blocked, local-only fallback (D-02) |
| T3 | Routes as chunked files with a database index | M00 check, M07 |  |  | unverified | Design adopted; check is M07 |
| T4 | Notification window and Live Activity limits | M04, M07 | `ReminderPlanner.swift` | `Reminders` suite, `NotificationLimitSpike` | partially verified | F + S: 64 kept, most recently added; Live Activity limits from documentation; scheduling UI is M04 |
| T5 | Vault recovery key, key excluded from sync | M00 decision, M06 |  |  | unverified | Design from plan 10.6 adopted; implementation M06 |
| P1 | Hero Slice before broad design | M01 | `App/`, `Packages/GarageFeatures` | `GarageUITests` | partially verified | S: GA01, CA08 and CA11 built and driven by UI tests. Physical device and five owners (D, B) not done: Gate 1 open |
| P2 | Tiered design plan | M01 | `docs/DESIGN_TIERS.md` |  | unverified | Proposed; waiting for your approval (R) |
| P3 | Re-baseline the estimate after the slice | End of M01 | `docs/DECISIONS.md` |  | partially verified | Calendar re-computed at 40 hours a week (D-35). Effort not revised: no measured throughput |
| P4 | Known and unknown table instead of self-scores | Final audit | | | unverified | Not started |
| P5 | Competitor teardown; portfolio assets | M00, M11 |  |  | blocked | Interviews and teardowns need people and app accounts |

## Baseline and cross-cutting requirements (plan 19.2)

| ID | Requirement | Milestone | Files | Tests | Status | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Every launch workflow works offline with no account | M02 onward | | | unverified | Not started |
| R02 | Unknown is distinct from measured and from zero | M02, M04 | `HeroReadout.swift`, `Odometer.swift` | `withoutTasksTheHeroShowsTheOdometerAndWithoutThatItIsUnknown`, `estimateIsSeparateFromReadings` | partially verified | F for domain and GA01 readout; CA and IN screens are M04, M05 |
| R03 | No fabricated health, diagnostics, fitment, delivery or availability | All | `Packages/GarageFeatures` |  | partially verified | M01 screens show only recorded or calculated values; no human audit (R) yet |
| R04 | Maintenance engine and earliest-due selection | M04 | `Maintenance.swift` | `Maintenance` suite | partially verified | F: fixture table, whole-day due date, deferral, completion baseline pass. Care screens are M04 |
| R05 | Odometer integrity with corrections and replacement segments | M04 | `Odometer.swift`, `OdometerForm.swift` | `Odometer` suite, `odometerFormBlocksALowerReadingUntilExplained` | partially verified | F + S: lower reading blocked, correction and replacement. CA10 and CA23 are M04 |
| R06 | Decimal money, per-currency totals, stated formulas | M05 | | | unverified | Not started |
| R07 | Document vault with unlock, recovery and honest limits | M06 | | | unverified | Not started |
| R08 | Drive recording with visible state, privacy and gaps | M07 | | | unverified | Not started |
| R09 | 3D only on supported assets with honest fallback | M08 | | | unverified | Not started |
| R10 | Subscription entitlement; history kept after downgrade | M09 | | | unverified | Not started |
| R11 | Free, complete export and safe import | M02, M10 | | | unverified | Not started |
| R12 | Accessibility parity | All | `Packages/GarageFeatures` | `testAccessibilityAudit`, `testLargestTextKeepsTheDrawingAndTheName`, `ScreenshotTests`, `ScreenStateSnapshots` | partially verified | S: audit of GA01, CA11, CA08 passes with the three exemptions in D-30; every built state imaged in light, dark, increased contrast and large text; gaps listed in SCREEN_STATES. VoiceOver, Switch Control, Voice Control on device not run |
| R13 | Performance budgets met on physical devices | All |  | `PersistenceSpike` | blocked | Needs a physical device and a Release build; see `DEVICE_CHECKLIST.md` section 4. Host and simulator store timings in `SPIKES_M00.md` do not count |
| R14 | Security and privacy controls | All; M10 gate | | | unverified | Not started |
| R15 | Optional iCloud sync with honest status | M10 | | | unverified | Not started |
| R16 | Widgets, Live Activities, App Intents | M09 | | | unverified | Not started |
| R17 | Extended modules only through their gates | M12 | | | unverified | Deferred by the plan |
| R18 | Reduce Motion, haptics and sound parity | M01 onward | `ReduceMotion.swift`, `Feedback.swift` | `testReduceMotionPathCompletesTheSameFlow`, `Motion` suite | partially verified | S: Reduce Motion flow completes; state images rendered with Reduce Motion. Haptic and sound parity (D) not run; no Settings switch until M09 |
| R19 | Localization readiness | M02 onward | `App/Localizable.xcstrings`, `Scripts/sync_strings.py`, `Format.swift` | `typedNumbersFollowTheLocale`, `dayCountsArePluralised`, `spokenDistancesAgreeWithTheNumber`, `PseudoLocaleTests` (2), `Scripts/ci.sh` catalog check | partially verified | F + S: one catalog with a translator comment on every string, plural rules, doubled-string and right-to-left runs (D-31). Only English exists; no translation review. Navigation titles truncate with doubled strings |
| R20 | Share outputs redacted by default and verified | M08, M09 | | | unverified | Not started |
| R21 | Honest labeling of generic assets and samples | M01, M03 | `GarageScreen.swift`, `DebugLaunch.swift` | `testHeroShowsTheEarliestDueItem` | partially verified | S: "Sample data" chip and "Body type" label shown. Human review not done |
| R22 | Brand and identity consistent | M01 onward | `Packages/GarageDesign`, `App/Assets.xcassets`, `docs/DESIGN_SYSTEM.md` | `Tokens` suite | partially verified | Tokens in code, app icon candidate. Human review not done |
| R23 | Release gates with evidence pack | M11 | | | unverified | Not started |
| R24 | Provenance and licensing for every asset | Assets track | `Assets/manifest.json`, `Scripts/check_manifest.py` | `Scripts/ci.sh` | partially verified | Manifest check passes for 15 assets; owner approval of each asset pending |
