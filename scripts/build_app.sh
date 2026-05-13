#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="ChemEGETrainer"
APP_DIR="$ROOT_DIR/.build/release/${APP_NAME}.app"
DESKTOP_APP_DIR="$HOME/Desktop/${APP_NAME}.app"

cd "$ROOT_DIR"
swift build -c release

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp "$ROOT_DIR/.build/release/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"
cp "$ROOT_DIR/Sources/ChemEGETrainer/Resources/"*.png "$APP_DIR/Contents/Resources/"
swift "$ROOT_DIR/scripts/generate_icon.swift" "$APP_DIR/Contents/Resources/AppIcon.icns"
strip -S -x "$APP_DIR/Contents/MacOS/$APP_NAME" 2>/dev/null || true

cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>local.chem-ege-trainer</string>
    <key>CFBundleName</key>
    <string>Chem EGE Trainer</string>
    <key>CFBundleDisplayName</key>
    <string>Chem EGE Trainer</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

if command -v codesign >/dev/null 2>&1; then
  xattr -cr "$APP_DIR" 2>/dev/null || true
  codesign --force --deep --sign - "$APP_DIR" >/dev/null
fi

rm -rf "$DESKTOP_APP_DIR"
cp -R "$APP_DIR" "$DESKTOP_APP_DIR"
xattr -cr "$DESKTOP_APP_DIR" 2>/dev/null || true

echo "$APP_DIR"
echo "$DESKTOP_APP_DIR"
