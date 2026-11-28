#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
xcodegen generate
DEVICE_ID=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; data=json.load(sys.stdin); print(next(d["udid"] for runtime,devices in data["devices"].items() if "iOS" in runtime for d in devices if "iPhone" in d["name"]))')
mkdir -p build
printf '%s\n' "$DEVICE_ID" > build/simulator-id
xcodebuild -project MamCal.xcodeproj -scheme MamCal -configuration Debug \
  -sdk iphonesimulator -destination "platform=iOS Simulator,id=$DEVICE_ID" \
  -derivedDataPath build/SimulatorData \
  -resultBundlePath build/TestResults.xcresult \
  CODE_SIGNING_ALLOWED=NO test
