# GARAGE

A native iPhone app for looking after your cars: odometer, maintenance due dates and service history,
kept on the device in an append-only, hash-chained ledger.

**Status: prototype.** M00 (spikes) is done and M01 (Hero Slice) is built and tested in the simulator.
Gate 1 has not passed: it needs a physical iPhone, five owners and device measurements.
The app is not ready for the App Store. See [PROGRESS](docs/PROGRESS.md).

## What the Hero Slice does

- Main garage screen with a line drawing of the car (hatchback or sedan), the next due item and recent records.
- Odometer entry with a digit wheel or typed number.
- Service entry that records completed tasks and moves their next due date.

There is no onboarding yet, so a Release build starts with an empty garage.
Debug builds seed two sample vehicles.

## Build and test

Needs Xcode with an iOS 26 or later simulator, [XcodeGen](https://github.com/yonaskolb/XcodeGen)
and [SwiftLint](https://github.com/realm/SwiftLint). The app has no third-party runtime dependencies.
Versions used are in [TOOLCHAIN](docs/TOOLCHAIN.md).

```bash
xcodegen generate
```

```bash
Scripts/ci.sh
```

`Scripts/ci.sh` takes a simulator name as its first argument; the default is "Garage iPhone 18 Pro".

## Layout

| Path | Contents |
| --- | --- |
| `App/` | App entry point, assets, Debug launch options |
| `Packages/GarageDomain` | Units, ledger, hash chain, maintenance engine. No UI imports |
| `Packages/GarageData` | SwiftData store |
| `Packages/GarageDesign` | Color, spacing and type tokens |
| `Packages/GarageMotion` | Motion tokens, haptics, sounds, Reduce Motion |
| `Packages/GarageGraphics` | Blueprint Line drawing and markers |
| `Packages/GarageFeatures` | Screens |
| `Tests/` | App unit tests and UI tests |
| `Assets/` | Asset sources and provenance manifest |
| `docs/` | [Plan](docs/MASTER_PLAN.md), [traceability](docs/TRACEABILITY.md), [decisions](docs/DECISIONS.md), [design system](docs/DESIGN_SYSTEM.md), [device checklist](docs/DEVICE_CHECKLIST.md) |
