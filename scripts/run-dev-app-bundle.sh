#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIGURATION="${1:-debug}"
BUNDLE_ID="${FLOW_BUNDLE_ID:-com.flowapp.dev}"
APP_NAME="Flow"
APP_DIR="$ROOT_DIR/.build/${APP_NAME}.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICON_NAME="AppIcon"
ICON_PATH="$ROOT_DIR/assets/icons/${ICON_NAME}.icns"

if [[ "$CONFIGURATION" != "debug" && "$CONFIGURATION" != "release" ]]; then
    echo "Usage: $0 [debug|release]"
    exit 1
fi

pushd "$ROOT_DIR" >/dev/null
swift build -c "$CONFIGURATION" --product FlowApp

BIN_PATH="$ROOT_DIR/.build/$CONFIGURATION/FlowApp"
if [[ ! -x "$BIN_PATH" ]]; then
    echo "Built executable not found at $BIN_PATH"
    exit 1
fi

if [[ ! -f "$ICON_PATH" && -x "$ROOT_DIR/scripts/generate-app-icon.sh" ]]; then
    "$ROOT_DIR/scripts/generate-app-icon.sh" "$ICON_NAME"
fi

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
cp "$BIN_PATH" "$MACOS_DIR/$APP_NAME"
if [[ -f "$ICON_PATH" ]]; then
    cp "$ICON_PATH" "$RESOURCES_DIR/${ICON_NAME}.icns"
fi

cat >"$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleIconFile</key>
    <string>${ICON_NAME}.icns</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSMicrophoneUsageDescription</key>
    <string>Flow needs microphone access to capture your voice for dictation.</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>Flow needs speech recognition access to convert voice to text.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_DIR" >/dev/null
open -n "$APP_DIR"

echo "Launched $APP_DIR"
echo "Bundle Identifier: $BUNDLE_ID"
echo "If permission state is stale, reset with:"
echo "  tccutil reset Microphone $BUNDLE_ID"
echo "  tccutil reset SpeechRecognition $BUNDLE_ID"
echo "  tccutil reset Accessibility $BUNDLE_ID"
popd >/dev/null
