# Tiered design plan

From plan 17.4. **Status: proposed, awaiting approval** by the project owner (an M01 exit condition).

| Tier | Screens | Design depth | When | Done in M01 |
| --- | --- | --- | --- | --- |
| A: signature | GA01, GA03, GA13, CA08, CA11, CA23, OB02, OB11, OB12, DR07, IN16, SH11 | Pixel-level comps, motion prototype, device test | M01, refined before each milestone | GA01, CA08, CA11 built natively; no separate comps; no device test |
| B: core | About 40 daily-use screens: forms, lists, details, charts, vault | Component-level spec from the design system, one reviewed comp per pattern | Before the milestone that builds them | none |
| C: pattern | Remaining launch screens | Built from patterns and the screen contract (14.1), reviewed in the build | During the milestone | none |

Every screen still meets the definition of done in plan 14.4.

## M01 design deviations to review

- The vehicle picker is a navigation bar button labeled "Vehicles"; the vehicle's name is the large title in the hero.
- Search is not shown until the search screen (SH01) exists, so there is no dead control.
- No tab bar until the second tab exists (M02).
- With no tasks the hero says so, without an "Add first task" button, until the task editor (CA05, M04) exists.
