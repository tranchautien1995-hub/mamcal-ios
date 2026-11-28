#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE_ID=$(cat build/simulator-id)
# Xcode may shut down its simulator after tests. Reuse the selected device and wait until ready.
xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE_ID" -b
APP="build/SimulatorData/Build/Products/Debug-iphonesimulator/MamCal.app"
mkdir -p build/screenshots
xcrun simctl install "$DEVICE_ID" "$APP"
xcrun simctl status_bar "$DEVICE_ID" override --time '9:41' --batteryState charged --batteryLevel 100
for MODE in light dark; do
  xcrun simctl ui "$DEVICE_ID" appearance "$MODE"
  xcrun simctl launch --terminate-running-process "$DEVICE_ID" app.mamcal.personal --screenshots
  sleep 3
  xcrun simctl io "$DEVICE_ID" screenshot "build/screenshots/MamCal-$MODE.png"
  xcrun simctl launch --terminate-running-process "$DEVICE_ID" app.mamcal.personal --screenshots --menu-preview
  sleep 3
  xcrun simctl io "$DEVICE_ID" screenshot "build/screenshots/MamCal-menu-$MODE.png"
done
