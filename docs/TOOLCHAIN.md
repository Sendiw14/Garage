# Toolchain

Checked on 2026-12-09 on the build machine. Every line below is the result of a command, not an assumption.

## Machine

| Item | Result | Command |
| --- | --- | --- |
| macOS | 27.0.1 (26A434) | `sw_vers` |
| Hardware | Apple M4, arm64, 10 cores, 16 GB, 79 GiB free | `sysctl`, `df -h` |

## Apple tools

| Item | Result | Command |
| --- | --- | --- |
| Xcode | 27.0 (27A266a), `/Applications/Xcode.app` | `xcodebuild -version` |
| Swift | 6.4 (swiftlang-6.4.0.34.1, clang-2100.3.34.1) | `swift --version` |
| SDKs | iOS 27.0 and iOS Simulator 27.0 | `xcodebuild -showsdks` |
| Simulator runtimes | iOS 27.0 (24A434), watchOS 27.0 | `xcrun simctl list runtimes` |
| Simulator device types | include iPhone 11, SE (2nd and 3rd generation), 17, 18 Pro | `xcrun simctl list devicetypes` |
| XcodeGen | 2.46.0 | `xcodegen --version` |
| SwiftLint | 0.65.1 | `swiftlint version` |
| git | 2.54.0 | `git --version` |
| USD tools | `/usr/bin/usdchecker`, `usdcat`, `usdzip` | `which` |

## Blender

| Item | Result |
| --- | --- |
| Version | 5.2.3 LTS (hash e13b728c6880) |
| Headless run | `Blender --background --factory-startup --python <script>` runs and exits cleanly |
| USD export | `bpy.ops.wm.usd_export` writes both `.usdc` and `.usdz` |
| Validation | `usdchecker --arkit cube.usdz` prints `Success!`, exit code 0 |
| Export defaults | upAxis Z, metersPerUnit 1, defaultPrim `root`, object names are kept as prim names |

The export defaults are Z-up. The pipeline script must set the orientation for RealityKit (Y-up) explicitly.

## Signing and devices

| Item | Result | Command |
| --- | --- | --- |
| Code-signing identities | 0 valid identities | `security find-identity -v -p codesigning` |
| Physical iPhones | Two are paired (iPhone18,3 and iPhone15,4); both report `unavailable` | `xcrun devicectl list devices` |

## Gaps against the plan

| Gap | Effect |
| --- | --- |
| Xcode 27.0 is installed; the plan cites 27.1 | No iPhone Duo simulator, so that layout cannot be checked |
| No iOS 26 simulator runtime | The iOS 26 deployment floor compiles but is not run-tested |
| No signing identity and no connected device | No device build; nothing needing evidence class D can be verified |
| No second device and no iCloud entitlement | The two-device CKSyncEngine spike cannot run |
