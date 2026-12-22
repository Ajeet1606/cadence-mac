#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_DIR="$PROJECT_DIR/build/Cadence.app"
DMG_STAGING="$PROJECT_DIR/build/dmg-staging"
VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$PROJECT_DIR/Sources/Cadence/Resources/Info.plist")"
DMG_PATH="$PROJECT_DIR/build/Cadence-${VERSION}.dmg"

# Build release .app bundle first
"$SCRIPT_DIR/build-app.sh" release

echo "Staging DMG contents..."
rm -rf "$DMG_STAGING" "$DMG_PATH"
mkdir -p "$DMG_STAGING"
cp -R "$APP_DIR" "$DMG_STAGING/Cadence.app"
ln -s /Applications "$DMG_STAGING/Applications"

echo "Creating compressed DMG at $DMG_PATH..."
hdiutil create \
    -volname "Cadence" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

rm -rf "$DMG_STAGING"

echo "Done: $DMG_PATH"
ls -lh "$DMG_PATH"
