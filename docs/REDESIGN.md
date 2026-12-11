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
