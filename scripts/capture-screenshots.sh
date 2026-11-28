#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE_ID=$(xcrun simctl list devices booted -j | python3 -c 'import json,sys; data=json.load(sys.stdin); print(next(d["udid"] for runtime,devices in data["devices"].items() if "iOS" in runtime for d in devices if "iPhone" in d["name"]))')
APP="build/SimulatorData/Build/Products/Debug-iphonesimulator/MamCal.app"
mkdir -p build/screenshots
xcrun simctl install "$DEVICE_ID" "$APP"
xcrun simctl status_bar "$DEVICE_ID" override --time '9:41' --batteryState charged --batteryLevel 100
for MODE in light dark; do
  xcrun simctl ui "$DEVICE_ID" appearance "$MODE"
  xcrun simctl launch --terminate-running-process "$DEVICE_ID" app.mamcal.personal --screenshots
  sleep 3
  xcrun simctl io "$DEVICE_ID" screenshot "build/screenshots/MamCal-$MODE.png"
done
