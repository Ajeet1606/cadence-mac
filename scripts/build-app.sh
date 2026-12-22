#!/usr/bin/env bash
set -euo pipefail

CONFIG="${1:-release}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_DIR="$PROJECT_DIR/build/Cadence.app"

# On Command Line Tools with macOS 27.2 SDK, SwiftUI @State requires SwiftUIMacros
# which only ships in full Xcode. Fall back to MacOSX26.5.sdk when available.
EXTRA_ENV=()
if [ -z "${SDKROOT:-}" ] && [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk" ]; then
    DEV_DIR="$(xcode-select -p 2>/dev/null || true)"
    if [ "$DEV_DIR" = "/Library/Developer/CommandLineTools" ]; then
        echo "Using MacOSX26.5.sdk for Command Line Tools compatibility..."
        EXTRA_ENV=(SDKROOT="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk")
    fi
fi

echo "Building Cadence ($CONFIG)..."
cd "$PROJECT_DIR"
env "${EXTRA_ENV[@]}" swift build -c "$CONFIG" --disable-sandbox

BIN_PATH="$(env "${EXTRA_ENV[@]}" swift build -c "$CONFIG" --disable-sandbox --show-bin-path)/Cadence"

echo "Packaging $APP_DIR..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/Cadence"
chmod +x "$APP_DIR/Contents/MacOS/Cadence"
cp "$PROJECT_DIR/Sources/Cadence/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
if [ -f "$PROJECT_DIR/Sources/Cadence/Resources/AppIcon.icns" ]; then
    cp "$PROJECT_DIR/Sources/Cadence/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
fi
if [ -f "$PROJECT_DIR/Sources/Cadence/Resources/logo-mark.png" ]; then
    cp "$PROJECT_DIR/Sources/Cadence/Resources/logo-mark.png" "$APP_DIR/Contents/Resources/logo-mark.png"
fi

if command -v codesign >/dev/null 2>&1; then
    codesign --force --sign - "$APP_DIR"
fi

echo "Done: $APP_DIR"
echo "Run with: open \"$APP_DIR\""
