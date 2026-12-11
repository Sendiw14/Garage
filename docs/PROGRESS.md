# Progress

Last updated: 2026-12-09. Requirement status is in [TRACEABILITY](TRACEABILITY.md).

**Where we are: M01 is built and green in the simulator. Gate 1 has not passed. M02 has not started.**
A milestone starts only when the previous gate passes (plan 17), and Gate 1 needs a physical iPhone,
five owners and your approval.

## Done

- Toolchain verified ([TOOLCHAIN](TOOLCHAIN.md)).
- M00 spikes, as far as they can run without hardware or people ([SPIKES_M00](SPIKES_M00.md)):
  SwiftData ledger passed on 50,000 events; sync deferred, app is local-only; Blender to USDZ export
  validated; notification limit measured in the simulator; Live Activity and widget limits read from documentation.
- M01 Hero Slice: domain and data packages, design and motion tokens, GA01 with the Blueprint Line for
  hatchback and sedan, hero numeral and gauge, vehicle switch, Odometer Wheel (CA11), service stamp (CA08),
  haptics and sounds in code, Reduce Motion paths, light and dark.
- [Design system v1](DESIGN_SYSTEM.md), [tiered design plan](DESIGN_TIERS.md) (proposed),
  [device checklist](DEVICE_CHECKLIST.md).
- `Scripts/ci.sh` runs layering and manifest checks, package tests, strict lint, a Release build, unit and UI tests,
  and a string catalog check.
- String catalog with plural rules and translator comments, pseudolocalization runs, interruption tests, and
  golden images of every built screen state ([SCREEN_STATES](SCREEN_STATES.md)). The images found five defects,
  now fixed: a cancelled load shown as an error, unreadable dark-mode fields, a dead Retry button when a sheet
  could not read, an unpainted sheet background and a truncated task name.

## In progress

Nothing.

## Blocked: needs you

| What | Why it blocks | How to unblock |
| --- | --- | --- |
| Physical iPhone and signing | Haptics, frame pacing, launch, memory, motion freeze, USD render (Gate 1) | Choose an Apple team; run [DEVICE_CHECKLIST](DEVICE_CHECKLIST.md) |
| Five owners | Gate 1 exit | Recruit, test the slice, record findings |
| Tiered design plan approval | Gate 1 exit | Approve or change [DESIGN_TIERS](DESIGN_TIERS.md) |
| 8 to 12 interviews, six teardowns | M00 spike with no fallback | Run them (plan 2.6) |
| 40 owner photos | Studio-Lift pass condition | Provide photos you have rights to |
| Paid developer program, two devices | CloudKit sync spike | Optional; app ships local-only without it |

## Known gaps inside M00 and M01

These are not blocked by hardware. They are not done.

- Screen states that are only partly built (GA01 loading skeleton, empty-state action) or deferred (draft
  restoration, SH09): [SCREEN_STATES](SCREEN_STATES.md). Also not tested there: smallest text, Reduce Transparency.
- Effort figures not revised from throughput (P3, D-35). At 40 hours a week, at least 39 to 69 weeks of work are
  left: September 2027 to April 2028 at the earliest. Record weeks actually spent on M02 and revise then.
- Nothing has run on an iOS 26 runtime; only the iOS 27.0 simulator.
- The sound switch has no Settings screen until M09.

## Redesign branch (not yet compiled)

The branch `redesign/stage-1` holds a first stage of the full redesign the owner asked for: new look, Garage and
Care tabs, add and edit vehicle and task, task detail, service and odometer history. It was written without
Xcode and has not been built. See [REDESIGN](REDESIGN.md) for what changed and the Mac checks it needs.

`redesign/stage-2` builds on it with seven body types, the owner's cut-out photo and a 3D showroom (sedan model
only so far). Also not yet built; see the stage 2 part of [REDESIGN](REDESIGN.md).

## How to resume

1. Run `xcodegen generate`, then `Scripts/ci.sh`. It should print "CI passed".
2. Work through [DEVICE_CHECKLIST](DEVICE_CHECKLIST.md) sections 0 to 7 and run the five-owner test.
3. Give the findings and your approval of the tiered design plan to the next session.
4. Fix what the findings show, freeze motion timings, record measurements in `TRACEABILITY.md`.
5. Only then start M02 (plan 17.3): navigation shell, router, shared surfaces SH01 to SH05 and SH07 to SH10,
   privacy manifest, fixture catalog, and draft restoration.
