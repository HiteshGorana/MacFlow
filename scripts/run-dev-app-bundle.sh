#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIGURATION="debug"
OPEN_AFTER_BUILD=1
BUNDLE_ID="${FLOW_BUNDLE_ID:-com.flowapp.dev}"
APP_NAME="MacFlow"
APP_DIR="$ROOT_DIR/.build/${APP_NAME}.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICON_NAME="AppIcon"
ICON_PATH="$ROOT_DIR/assets/icons/${ICON_NAME}.icns"

for arg in "$@"; do
    case "$arg" in
        debug|release)
            CONFIGURATION="$arg"
            ;;
        --no-open)
            OPEN_AFTER_BUILD=0
            ;;
        *)
            echo "Usage: $0 [debug|release] [--no-open]"
            exit 1
            ;;
    esac
done

pushd "$ROOT_DIR" >/dev/null
SWIFT_MODULE_CACHE="/tmp/swift-module-cache"
SWIFTPM_CACHE="/tmp/swiftpm-cache"
mkdir -p "$SWIFT_MODULE_CACHE" "$SWIFTPM_CACHE"

SWIFTPM_MODULECACHE_OVERRIDE="$SWIFT_MODULE_CACHE" \
CLANG_MODULE_CACHE_PATH="$SWIFT_MODULE_CACHE" \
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
    <string>MacFlow needs microphone access to capture your voice for dictation.</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>MacFlow needs speech recognition access to convert voice to text.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_DIR" >/dev/null
if [[ "$OPEN_AFTER_BUILD" -eq 1 ]]; then
    open -n "$APP_DIR"
    echo "Launched $APP_DIR"
    echo "Bundle Identifier: $BUNDLE_ID"
    echo "If permission state is stale, reset with:"
    echo "  tccutil reset Microphone $BUNDLE_ID"
    echo "  tccutil reset SpeechRecognition $BUNDLE_ID"
    echo "  tccutil reset Accessibility $BUNDLE_ID"
else
    echo "Built app bundle at $APP_DIR"
fi
popd >/dev/null
