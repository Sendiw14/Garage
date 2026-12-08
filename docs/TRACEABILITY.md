# Requirements traceability

Source: plan section 19. Status is one of:

- **implemented-and-verified**: built, and the verification named in the plan row was run.
- **partially verified**: built or partly built; only some of the named verification was run.
- **unverified**: not built yet, or built with no verification run.
- **blocked**: cannot proceed here; the reason is stated.

Evidence classes (plan 16.1): F fixture, S simulator, D device, R review, B beta. Motion, haptics and performance are never verified from F or S alone.

## Review recommendations (plan 19.1)

| ID | Requirement | Milestone | Files | Tests | Status | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | Blueprint Line vehicle system | M01, M03 | | | unverified | Not started |
| C2 | Studio-Lift for owner photos | M00 spike, M03 | `Scripts/spike_studio_lift.swift` | Script run on 2 images | unverified | 40-photo set missing; pipeline smoke run only (SPIKES_M00) |
| C3 | Odometer Wheel with accessible equivalent | M01 | | | unverified | Not started |
| C4 | Motion language with haptic and sound motifs | M01 | | | unverified | Not started |
| C5 | Hero numeral in an expanded system width | M01 | | | unverified | Not started |
| C6 | Liquid Glass stance | M01 | | | unverified | Not started |
| C7 | Corrected color tokens, full dark set | M01 | | | unverified | Not started |
| C8 | Friction reducers | M03 to M05, M09 | | | unverified | Not started |
| C9 | Labeled demo garage | M03 | | | unverified | Not started |
| C10 | Service Passport, tamper-evident history | M09 | | | unverified | Not started |
| C11 | Optional on-device intelligence | M09 | | | unverified | Not started |
| T1 | Immutable events with derived state | M02 | `GarageDomain`, `GarageData` | Domain 35, Data 8 | partially verified | F: ledger, supersede, tombstone, rebuild = incremental, tamper tests pass; UI use is M02 |
| T2 | Persistence and sync spike on the conflict question | M00, M10 | `GarageData` | `PersistenceSpike` | partially verified | Store half passed (F, S); two-device sync half blocked, local-only fallback (D-02) |
| T3 | Routes as chunked files with a database index | M00 check, M07 |  |  | unverified | Design adopted; check is M07 |
| T4 | Notification window and Live Activity limits | M04, M07 | `ReminderPlanner.swift` | `Reminders` suite, `NotificationLimitSpike` | partially verified | F + S: 64 kept, most recently added; Live Activity limits from documentation; scheduling UI is M04 |
| T5 | Vault recovery key, key excluded from sync | M00 decision, M06 |  |  | unverified | Design from plan 10.6 adopted; implementation M06 |
| P1 | Hero Slice before broad design | M01 | | | unverified | Not started |
| P2 | Tiered design plan | M01 | | | unverified | Not started |
| P3 | Re-baseline the estimate after the slice | End of M01 | | | unverified | Not started |
| P4 | Known and unknown table instead of self-scores | Final audit | | | unverified | Not started |
| P5 | Competitor teardown; portfolio assets | M00, M11 |  |  | blocked | Interviews and teardowns need people and app accounts |

## Baseline and cross-cutting requirements (plan 19.2)

| ID | Requirement | Milestone | Files | Tests | Status | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Every launch workflow works offline with no account | M02 onward | | | unverified | Not started |
| R02 | Unknown is distinct from measured and from zero | M02, M04 | | | unverified | Not started |
| R03 | No fabricated health, diagnostics, fitment, delivery or availability | All | | | unverified | Not started |
| R04 | Maintenance engine and earliest-due selection | M04 | | | unverified | Not started |
| R05 | Odometer integrity with corrections and replacement segments | M04 | | | unverified | Not started |
| R06 | Decimal money, per-currency totals, stated formulas | M05 | | | unverified | Not started |
| R07 | Document vault with unlock, recovery and honest limits | M06 | | | unverified | Not started |
| R08 | Drive recording with visible state, privacy and gaps | M07 | | | unverified | Not started |
| R09 | 3D only on supported assets with honest fallback | M08 | | | unverified | Not started |
| R10 | Subscription entitlement; history kept after downgrade | M09 | | | unverified | Not started |
| R11 | Free, complete export and safe import | M02, M10 | | | unverified | Not started |
| R12 | Accessibility parity | All | | | unverified | Not started |
| R13 | Performance budgets met on physical devices | All | | | unverified | Not started |
| R14 | Security and privacy controls | All; M10 gate | | | unverified | Not started |
| R15 | Optional iCloud sync with honest status | M10 | | | unverified | Not started |
| R16 | Widgets, Live Activities, App Intents | M09 | | | unverified | Not started |
| R17 | Extended modules only through their gates | M12 | | | unverified | Deferred by the plan |
| R18 | Reduce Motion, haptics and sound parity | M01 onward | | | unverified | Not started |
| R19 | Localization readiness | M02 onward | | | unverified | Not started |
| R20 | Share outputs redacted by default and verified | M08, M09 | | | unverified | Not started |
| R21 | Honest labeling of generic assets and samples | M01, M03 | | | unverified | Not started |
| R22 | Brand and identity consistent | M01 onward | | | unverified | Not started |
| R23 | Release gates with evidence pack | M11 | | | unverified | Not started |
| R24 | Provenance and licensing for every asset | Assets track | `Assets/manifest.json` |  | partially verified | Manifest covers the model and sounds; CI check added with `Scripts/ci.sh` |
