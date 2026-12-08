#!/bin/zsh
# Local continuous integration (plan 18.1). Usage: Scripts/ci.sh [simulator name]
set -euo pipefail
cd "$(dirname "$0")/.."
simulator="${1:-Garage iPhone 18 Pro}"

step() { print "\n== $1" }

step "Module layering: no upward imports"
python3 Scripts/check_imports.py

step "Asset manifest matches the repository"
python3 Scripts/check_manifest.py

step "Package tests on the Mac"
for package in GarageDomain GarageData GarageDesign GarageMotion; do
  (cd "Packages/$package" && swift test --quiet)
done

step "Lint"
swiftlint lint --quiet --strict

step "Release build (no debug fixtures)"
xcodegen generate >/dev/null
xcodebuild build -project Garage.xcodeproj -scheme Garage -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build/release -quiet

step "Unit and UI tests on $simulator"
rm -rf build/ci.xcresult
xcodebuild test -project Garage.xcodeproj -scheme Garage -destination "platform=iOS Simulator,name=$simulator" \
  -derivedDataPath build/dd -collect-test-diagnostics never -resultBundlePath build/ci.xcresult -quiet

step "String catalog is current and commented"
python3 Scripts/sync_strings.py build/dd --check

print "\nCI passed"
