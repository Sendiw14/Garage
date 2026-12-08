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
- `Scripts/ci.sh` runs layering and manifest checks, package tests, lint, a Release build, and unit and UI tests.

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

- No string catalog, translator comments or pseudolocalization (D-31).
- No interruption tests at 25, 50 and 75 percent of the motion sequences (E2E27).
- Snapshot tests cover tokens only, not each screen state in plan 14.2.
- Effort estimate not re-baselined (P3).
- Lint passes with warnings, mostly line length.
- Nothing has run on an iOS 26 runtime; only the iOS 27.0 simulator.
- The sound switch has no Settings screen until M09.

## How to resume

1. Run `xcodegen generate`, then `Scripts/ci.sh`. It should print "CI passed".
2. Work through [DEVICE_CHECKLIST](DEVICE_CHECKLIST.md) sections 0 to 7 and run the five-owner test.
3. Give the findings and your approval of the tiered design plan to the next session.
4. Fix what the findings show, freeze motion timings, record measurements in `TRACEABILITY.md`.
5. Only then start M02 (plan 17.3): navigation shell, router, shared surfaces SH01 to SH05 and SH07 to SH10,
   privacy manifest, fixture catalog. Start with the string catalogs.
