# Redesign, stage 1

Branch `redesign/stage-1`. Written on 2026-12-11 in a cloud session with no Xcode, so **nothing here has been
compiled, run or tested yet**. Treat every screen below as a draft until the Mac check at the end passes.

## What changed

- **Look.** A painted side-view car (`PosterCar`) on a soft plinth, eight paint colours, a large poster-style
  headline number (`PosterNumeral`) and small uppercase eyebrow labels. Maintenance markers sit on the car with a
  halo so they read on any paint.
- **Garage tab.** The poster, status chips, "After that" list of the next tasks, a facts card (odometer, last
  service, tasks tracked) and the logbook with "See all". The quick-add menu gains "Add task". The vehicle menu
  can add and edit vehicles.
- **Care tab.** All tasks grouped as needs attention, up to date, needs a starting point and paused. Task detail
  shows the schedule and past services, with record as done, edit, and stop or resume tracking. Add and edit task.
- **Add and edit vehicle.** Name, body, paint, unit, first odometer reading and starter tasks. Saving again after
  a failure adds nothing twice.
- **History.** Service history grouped by year with totals per currency, service detail with delete, and
  odometer history with the average distance per day once readings span a week.
- **Empty garage.** A fresh install shows the car and "Add your first vehicle" instead of needing sample data.

Not in this stage: fuel, expenses, drives, documents and widgets. They need new domain events first.

## What needs a Mac before this can be trusted

1. `xcodegen generate`, then build. Expect compile errors to fix; the code was written without a compiler.
2. Build once, then `python3 Scripts/sync_strings.py <derived data>` to add the new strings to
   `App/Localizable.xcstrings`, and write a translator comment for each new key. Remove keys that are now stale.
3. Re-record the golden screen images in `Tests/AppTests/ScreenStateSnapshots.swift`; the garage screen has
   changed on purpose.
4. Update the UI tests for the tab shell (the vehicle picker and quick-add identifiers are kept).
5. `Scripts/ci.sh` should print "CI passed". New tests: `RedesignTests` and `VehiclePaintTests`.
6. Look at every screen in light, dark, largest text and Reduce Motion, on a device if you can.

# Redesign, stage 2: real-looking cars

Branch `redesign/stage-2`, built on stage 1. Also written on 2026-12-11 without Xcode, so **nothing here has been
compiled, run or tested yet**.

## What changed

- **Seven body types.** SUV, wagon, coupe, pickup and van join sedan and hatchback, each with its own drawn side
  view. New cases go at the end of `BodyType`, so stored records decode as before. The body picker is now a list.
- **Your own photo (Studio-Lift).** Add or edit vehicle has a Photo section. The owner picks a photo, Vision cuts
  the car out of the background on the phone (`StudioLift`, off the main actor), and the cut-out replaces the
  drawing on the garage screen and in the sheet. Photos are PNG files in Application Support under
  `Garage/VehiclePhotos`, keyed by vehicle, with complete file protection. They are not in the ledger, so hashes
  are untouched. No photo-library permission string is needed, because `PhotosPicker` runs out of process.
- **3D showroom.** A "3D" button on the garage hero opens `CarShowroom`: a RealityKit view with orbit controls,
  the car repainted in the owner's paint with a clear-coat metallic finish, a key light and grounding shadows.
  It loads `<bodyType>.usdz` from `GarageFeatures/Resources/Cars`. Only `sedan.usdz` is there now (a copy of the
  original Blender block-out), so the button shows only for sedans; every other body type keeps the drawing.
  Parts whose name ends in `_Paint` take the paint.

## Shortlist of 3D models (nothing bought)

| Pack | Price | Body types | Detail | Licence | Fit |
| --- | --- | --- | --- | --- | --- |
| CGTrader, "Generic Passenger Car With Interior" (3d-disco) | $89 | all seven (van as minivan), plus compact and off-road | 7k to 12k polygons each, PBR 2K, interior | Royalty Free | Recommended |
| CGTrader, "Generic Passenger Car Lowpoly" pack | $69 | the same set | 4k to 7.5k polygons, no interior, opaque glass | Royalty Free | Cheaper, plainer |
| TurboSquid, "Generic Cars Collection" | $349 | no wagon, coupe or van | 100k to 555k polygons | Editorial only, shows a Toyota mark | Ruled out |

CGTrader's Royalty Free licence allows use inside an app only as an "Incorporated Product": the model must not be
extractable, and the buyer must take reasonable steps to stop users getting the file, such as encrypting it. So
before shipping bought models, store them encrypted in the bundle and decrypt them into memory or a temporary
file at load time. Neither pack offers USDZ; convert GLB or FBX with Reality Converter on a Mac, and rename the
body-paint parts to end in `_Paint`. Add each file to `Assets/manifest.json` with its licence.

## What needs a Mac for stage 2

1. Build. Likely spots: `VNGenerateForegroundInstanceMaskRequest` may warn as deprecated on the iOS 26 SDK (warnings
   fail the build; switch to `GenerateForegroundInstanceMaskRequest` if so), `PhysicallyBasedMaterial` clear-coat
   initialisers, `realityViewCameraControls(.orbit)` and `.buttonStyle(.glass)`.
2. Sync strings as in stage 1; the Photo section, 3D showroom and new body type names add keys.
3. Re-record golden images: `blueprint` now runs for seven body types.
4. On a device: pick a car photo, check the cut-out and that it survives relaunch; open the sedan in 3D and turn it.
5. New tests: `StageTwoTests`.
