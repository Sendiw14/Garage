# Design system, version 1

Published with M01 (plan 17.2). The code is the source of truth; this page explains it. **Not frozen:** motion timings and haptic patterns have not been felt or measured on a device.

## Where tokens live

| Layer | Package | File |
| --- | --- | --- |
| Color, spacing, radius, touch, type, card, status chip | `GarageDesign` | `Color+Tokens.swift`, `Layout.swift`, `Typography.swift` |
| Motion tokens, timelines, haptics, sound, Reduce Motion | `GarageMotion` | `MotionToken.swift`, `Choreography.swift`, `Feedback.swift`, `ReduceMotion.swift` |

Snapshot tests record every value (`TokenTests.colorSnapshot`, `MotionTests.tokenSnapshot`), so a change must be deliberate.

## Color

Views use semantic colors only. Each has light, dark, light high-contrast and dark high-contrast values.

| Semantic | Light | Dark | Light HC | Dark HC |
| --- | --- | --- | --- | --- |
| background | F7F7F3 | 191C20 | F7F7F3 | 191C20 |
| surface | FFFFFF | 23272C | FFFFFF | 23272C |
| ink | 121416 | F2F3F1 | 121416 | FFFFFF |
| inkSecondary | 6B7075 | 9AA1A8 | 515458 | ACB2B8 |
| line | 777D83 | 777D83 | 505458 | AEB2B5 |
| accentFill | F45124 | F45124 | F45124 | F9997E |
| onAccent | 121416 | 121416 | 121416 | 121416 |
| accentText | C8421D | F4592E | 973216 | F9997E |
| statusSuccess | 197C55 | 469C7A | 136042 | 73C0A2 |
| statusWarning | A36210 | C67D22 | 7A490C | E3A559 |
| statusCritical | BD3039 | D27177 | 9D282F | E1A1A5 |

Tested: every text color at 4.5 to 1 or more (7 to 1 in increased contrast) on both background and surface; lines at 3 to 1; the label on the accent fill at 4.5. Dark accent and status values differ from plan 4.2 (decision D-20).

Not tested: text over glass or photography (plan 4.5). M01 has no text over photography; the only glass is the quick-add button.

## Type

| Role | Style |
| --- | --- |
| Hero numeral | System, 76 pt scaled with Dynamic Type, semibold, expanded width, monospaced digits (`heroNumeralStyle`) |
| Vehicle name | Large title, expanded, semibold |
| Readouts | Body, medium, monospaced digits (`readoutStyle`) |
| Everything else | System text styles |

The width API `Font.width(.expanded)` is confirmed against the iOS 27 SDK; it was not run on iOS 26 (no runtime installed).

## Layout

Spacing 4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Screen inset 20. Radius 10, 18, 28. Touch target 44. Content surfaces are flat; glass appears only on the floating quick-add control through the system glass button style.

## Components built

| Component | Where | Notes |
| --- | --- | --- |
| Status chip | `GarageDesign` | Label, icon and color together |
| Card | `GarageDesign` | Flat surface with hairline |
| Blueprint Line hero | `GarageGraphics` | Sedan and hatchback; markers differ in shape as well as color |
| Hero numeral and gauge | `GarageFeatures` | Arc, or a bar at accessibility sizes |
| Odometer Wheel | `GarageFeatures` | Seven wheels, orange tenths window |
| Stamp mark | `GarageFeatures` | Date and odometer; shown only for stored records |
| Record row | `GarageFeatures` | Service records |

## Motion

Tokens and timelines are exactly those of plan 6.2 and 6.5. Gesture commit: 30 percent of travel or 600 pt/s. Reduce Motion turns every token into the 150 ms fade, removes the draw-on and slide, and shortens wheel momentum.

## Brand and icon

Two original candidates are in `Assets/icons/`, drawn by `Scripts/make_icons.swift`: garage-door slats under a roof line (used for now) and a G monogram with the orange period. **Open:** the optical test at every size and appearance, the layered icon in Apple's icon tooling, and the name and trademark check.

## Voice

Precise, concise, calm. No diagnosis, no health score, no claim that a reminder was delivered.
