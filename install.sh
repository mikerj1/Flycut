#!/bin/bash
# Build Flycut (Release, ad-hoc signed for this Mac only) and install it to /Applications.
# Usage: ./install.sh
set -euo pipefail

cd "$(dirname "$0")"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
BUILD_DIR="$(pwd)/build"
APP="$BUILD_DIR/Release/Flycut.app"

echo "Building Flycut..."
mkdir -p "$BUILD_DIR"
LOG="$BUILD_DIR/build.log"
if ! xcodebuild -project Flycut.xcodeproj -target Flycut -configuration Release \
  SYMROOT="$BUILD_DIR" OBJROOT="$BUILD_DIR/obj" \
  CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM="" \
  build >"$LOG" 2>&1; then
  grep -E "error:" "$LOG" || tail -30 "$LOG"
  echo "Build failed. Full log: $LOG"
  exit 1
fi

echo "Installing to /Applications..."
osascript -e 'quit app "Flycut"' 2>/dev/null || true
for _ in {1..10}; do pgrep -x Flycut >/dev/null || break; sleep 0.5; done
pkill -x Flycut 2>/dev/null || true

rm -rf /Applications/Flycut.app
ditto "$APP" /Applications/Flycut.app
open /Applications/Flycut.app

echo "Installed $(defaults read /Applications/Flycut.app/Contents/Info.plist CFBundleShortVersionString)."
echo "If pasting stops working, re-add Flycut under System Settings > Privacy & Security > Accessibility."
