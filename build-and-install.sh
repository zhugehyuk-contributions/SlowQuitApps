#!/bin/bash
# Build, sign with stable dev cert, and install to /Applications.
# TCC accessibility permission persists across rebuilds because signing
# cert root hash in Designated Requirement stays the same.
set -euo pipefail

cd "$(dirname "$0")"

SIGNING_IDENTITY="SlowQuitDev"

echo "==> build"
xcodebuild -project SlowQuitApps.xcodeproj \
           -scheme SlowQuitApps \
           -configuration Release \
           -derivedDataPath build \
           build 2>&1 | tail -5

echo "==> stop running instance"
killall SlowQuitApps 2>/dev/null || true
sleep 1

echo "==> install"
rm -rf /Applications/SlowQuitApps.app
cp -R build/Build/Products/Release/SlowQuitApps.app /Applications/

echo "==> re-sign with $SIGNING_IDENTITY"
codesign -s "$SIGNING_IDENTITY" -f --deep /Applications/SlowQuitApps.app

echo "==> verify"
codesign --verify --verbose /Applications/SlowQuitApps.app
codesign -d -r- /Applications/SlowQuitApps.app 2>&1 | grep designated

echo "==> launch"
open /Applications/SlowQuitApps.app
sleep 2
pgrep -lf "/Applications/SlowQuitApps" || { echo "app not running"; exit 1; }
echo "done."
