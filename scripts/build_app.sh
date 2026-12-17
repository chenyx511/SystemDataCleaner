#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

CONFIG="${1:-release}"
swift build -c "$CONFIG"

BIN="$(swift build -c "$CONFIG" --show-bin-path)/SystemDataCleaner"
APP_DIR="$ROOT/dist/系统数据清除器.app"
CONTENTS="$APP_DIR/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS" "$RESOURCES"
cp "$BIN" "$MACOS/SystemDataCleaner"
cp "$ROOT/Sources/SystemDataCleaner/Info.plist" "$CONTENTS/Info.plist"
if [[ -f "$ROOT/Assets/AppIcon.icns" ]]; then
  cp "$ROOT/Assets/AppIcon.icns" "$RESOURCES/AppIcon.icns"
fi

# Ad-hoc sign so Gatekeeper is less noisy for local use
codesign --force --deep --sign - "$APP_DIR" >/dev/null 2>&1 || true

echo "Built: $APP_DIR"
echo "Run:   open \"$APP_DIR\""
