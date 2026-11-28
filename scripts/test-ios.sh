#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
xcodegen generate
DEVICE_ID=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; data=json.load(sys.stdin); print(next(d["udid"] for runtime,devices in data["devices"].items() if "iOS" in runtime for d in devices if "iPhone" in d["name"]))')
mkdir -p build
printf '%s\n' "$DEVICE_ID" > build/simulator-id
# Boot explicitly and disable test-device cloning on hosted runners.
xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE_ID" -b
xcodebuild -project MamCal.xcodeproj -scheme MamCal -configuration Debug \
  -sdk iphonesimulator -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -parallel-testing-enabled NO -destination-timeout 120 \
  -derivedDataPath build/SimulatorData \
  -resultBundlePath build/TestResults.xcresult \
  CODE_SIGNING_ALLOWED=NO test
