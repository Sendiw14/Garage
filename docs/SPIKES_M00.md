# M00 spike report

Date: 2026-12-09. Pass conditions and fallbacks are from plan 17.2. "Host" means `swift test` on the Mac (Apple M4); "Simulator" means iOS 27.0 on an iPhone 18 Pro simulator. Neither is a physical device, so no timing here is class D evidence.

## Summary

| Spike | Result | Decision |
| --- | --- | --- |
| Store choice | **Passed** (host and simulator) | Keep SwiftData (D-01) |
| CKSyncEngine two-device sync | **Blocked**, not run | Fallback: ship local-only; sync becomes extended (D-02) |
| Blender to USDZ round trip | **Partly passed**: export and validation pass; no device render | Keep the Blender USD path; device render is on the device checklist |
| Vision subject lifting | **Not decided**: pipeline runs; the 40 owner photos do not exist | Blueprint Line stays the hero; Studio-Lift stays gated |
| Notification limits | **Passed** with one design change | Keep the budget of 40; add farthest-due first |
| Live Activity and widget limits | **Checked in documentation** only | Design within 8 hours and 4 KB; verify on device in M09 |
| On-device model availability | **Probed on the Mac only** | Probe on target iPhones before M09; manual entry never depends on it |
| Owner interviews and competitor teardown | **Blocked**, not done | Required by the plan with no fallback; needs the owner of this project |

## Store choice

`swift test` in `Packages/GarageData` (`PersistenceSpike`), and the same tests through `xcodebuild test` on the simulator.

| Measure (5 vehicles, 10,000 events each) | Budget (plan 15.3) | Host | Simulator |
| --- | --- | --- | --- |
| Derived read, p95 of 100 | under 50 ms | 0.8 ms | 7.9 ms |
| Rebuild of one vehicle, worst of 5 | under 5 s | 245 ms | 785 ms |
| Append with 10,000 events present, median of 20 | none set | 24 ms | 55 ms |
| Chain verification of one vehicle | none set | 218 ms | 390 ms |

- The first version took 90 ms per append on the host. Sorting by UUID strings caused it; comparing identifiers directly fixed it.
- Migration: a store written with schema V1 opened with a V2 test schema (one new optional column) and the hash chain still verified.
- Extension access: a second container opened with `allowsSave: false` read committed snapshots and could not write. **Partial evidence**: a real extension is a separate process in an App Group, which needs signing.

## CKSyncEngine two-device sync

Not run. It needs two physical devices, a signed build and the iCloud entitlement. There are no signing identities on this Mac. No sync code exists. Events are immutable and carry a device identifier, so the data model does not block adding sync later; D-16 must be resolved first.

## Blender to USDZ

Commands:

```
Blender --background --factory-startup --python-exit-code 1 --python Scripts/blender_archetype.py -- Assets/models
Blender --background --factory-startup --python-exit-code 1 --python Scripts/validate_usd.py -- Assets/models/sedan_blockout.usdz
usdchecker --arkit Assets/models/sedan_blockout.usdz
```

| Check | Budget (plan 7.5, iPhone 11 class) | Result |
| --- | --- | --- |
| Triangles | 40,000 | 3,328 |
| Material slots | 4 | 4 |
| Textures | 1,024 px | none |
| USDZ size | 6 MB | 151 KB |
| Named parts | `Body_Paint`, `Glass`, `Wheel_*`, `Trim` | present |
| Orientation and units | Y-up, metres | Y, 1.0 |
| `usdchecker --arkit` | pass | `Success!` |

Not done: opening in Reality Composer Pro, and the render on an iPhone 11 class device. The model is a blockout for pipeline proof, not a launch asset; the silhouette review against the Blueprint Line is still open.

## Vision subject lifting

`Scripts/spike_studio_lift.swift <photos> <output>` ran on two images on the Mac: the Blender render lifted as one subject (308 ms), and a crop of empty floor returned "no subject". This shows the pipeline and the clean failure path work. It says **nothing** about the 30-of-40 pass condition.

To finish: put 40 owner photos in a folder outside the repository, run the script, and count the acceptable cut-outs.

## Notification limits

`Tests/AppTests/NotificationLimitSpike.swift` on the simulator, with provisional authorization, adding 100 requests.

| Order of adding | Kept | Which |
| --- | --- | --- |
| Soonest fire date first | 64 | the last 64 added |
| Soonest fire date last | 64 | the last 64 added |

The system keeps the **most recently added** 64 and drops older ones silently, whatever their fire date. `ReminderPlanner.reconcile` therefore returns additions farthest-due first, and the budget of 40 leaves 24 slots of headroom. The first run on a newly created simulator failed with "Source is not authorized"; it passed on the next run. Verify the figure on a device before M04 ships.

## Live Activity and widget limits

See the table in `DECISIONS.md`. Eight active hours is shorter than the 12-hour recording prompt in plan 10.7, so the Live Activity can end before a recording does; M07 must handle that.

## On-device model

`SystemLanguageModel.default.availability` printed `available` on the Mac. This is not evidence for any iPhone.

## Owner interviews and competitor teardown

Not done: 8 to 12 interviews and six teardowns (plan 2.6). They need people and app accounts. The plan allows no fallback, so this is an open item that blocks calling M00 fully complete.

## Other M00 items

- **Accounts and approvals:** Apple Developer Program membership and signing are needed before any device evidence (see `DEVICE_CHECKLIST.md`).
- **Vault recovery key design (T5):** the design in plan 10.6 is adopted unchanged; implementation and review are M06.
- **Route files (T3):** the chunked-file design in 10.7 is adopted; the check is in M07.

## M00 gate

The exit evidence in plan 17.3 is "Spike report, decisions recorded". Both exist. Three spikes are open or blocked as listed above, each with its pre-decided fallback except the interviews. M01 starts on that basis; the open items are carried to Gate 1, which cannot pass until they are closed.
