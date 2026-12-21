#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

APP_NAME="Widgie Clock.app"
BUNDLE_ID="com.ericlink.WidgieClock"
INSTALL_DIR="/Applications"
TARGET="$INSTALL_DIR/$APP_NAME"

# Quit the running clock first, so the build and copy do not replace
# a binary that is in use.
if pgrep -x WidgieClock >/dev/null; then
    echo "Quitting Widgie Clock..."
    osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
    i=0
    while pgrep -x WidgieClock >/dev/null && [ "$i" -lt 10 ]; do
        sleep 0.5
        i=$((i + 1))
    done
    pkill -x WidgieClock 2>/dev/null || true
fi

./scripts/build-app.sh

echo "Installing to $TARGET..."
rm -rf "$TARGET"
ditto ".build/$APP_NAME" "$TARGET"
codesign --verify --deep --strict "$TARGET"

open "$TARGET"
echo "$TARGET"
