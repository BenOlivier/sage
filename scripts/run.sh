#!/bin/bash
set -e

UDID="19D1C247-6465-4625-BD17-C29331C6497C"
BUNDLE_ID="com.benolivier.sage"
APP="/Users/ben/Library/Developer/Xcode/DerivedData/sage-fhhlhujybkvmrybzwllkoeioptzu/Build/Products/Debug-iphonesimulator/sage.app"

echo "▶ Building..."
xcodebuild \
  -project sage.xcodeproj \
  -scheme sage \
  -destination "platform=iOS Simulator,id=$UDID" \
  -configuration Debug \
  build 2>&1 | grep -E "error:|warning:.*\.swift|BUILD"

echo "▶ Installing..."
xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
xcrun simctl install "$UDID" "$APP"

echo "▶ Launching..."
xcrun simctl launch "$UDID" "$BUNDLE_ID"
echo "✓ Done"
