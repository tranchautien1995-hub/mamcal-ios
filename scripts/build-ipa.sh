#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || { echo "Install XcodeGen: brew install xcodegen"; exit 1; }
xcodegen generate
xcodebuild -project MamCal.xcodeproj -scheme MamCal -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY='' \
  IPHONEOS_DEPLOYMENT_TARGET=15.1 build
APP="build/DerivedData/Build/Products/Release-iphoneos/MamCal.app"
test -f "$APP/MamCal"
# Ad-hoc signing supplies a CodeDirectory for TrollStore. No Apple account/provisioning profile.
codesign --force --sign - --timestamp=none --generate-entitlement-der \
  --entitlements scripts/TrollStore.entitlements "$APP"
codesign --verify --deep --strict "$APP"
mkdir -p build/Payload
ditto "$APP" build/Payload/MamCal.app
(cd build && /usr/bin/zip -qry MamCal-iOS15.1-TrollStore.ipa Payload)
unzip -t build/MamCal-iOS15.1-TrollStore.ipa
/usr/libexec/PlistBuddy -c 'Print :MinimumOSVersion' "$APP/Info.plist"
echo "IPA: build/MamCal-iOS15.1-TrollStore.ipa"
