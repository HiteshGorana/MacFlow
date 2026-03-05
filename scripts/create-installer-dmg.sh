#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIGURATION="release"
APP_NAME="MacFlow"
APP_BUNDLE_PATH="$ROOT_DIR/.build/${APP_NAME}.app"
DIST_DIR="$ROOT_DIR/dist"
DMG_NAME="MacFlow"
VOLUME_NAME="${DMG_NAME} Installer"
TEMP_DMG_PATH="$ROOT_DIR/.build/${DMG_NAME}-Installer.temp.dmg"
STYLE_DMG=1

for arg in "$@"; do
    case "$arg" in
        debug|release)
            CONFIGURATION="$arg"
            ;;
        --no-style)
            STYLE_DMG=0
            ;;
        *)
            echo "Usage: $0 [debug|release] [--no-style]"
            exit 1
            ;;
    esac
done

mkdir -p "$DIST_DIR"
"$ROOT_DIR/scripts/run-dev-app-bundle.sh" "$CONFIGURATION" --no-open

if [[ ! -d "$APP_BUNDLE_PATH" ]]; then
    echo "App bundle not found at $APP_BUNDLE_PATH"
    exit 1
fi

STAGING_DIR="$(mktemp -d "$ROOT_DIR/.build/installer-staging.XXXXXX")"
DMG_PATH="$DIST_DIR/${DMG_NAME}-Installer-${CONFIGURATION}.dmg"
DEVICE=""

cleanup() {
    if [[ -n "$DEVICE" ]]; then
        hdiutil detach "$DEVICE" >/dev/null 2>&1 || true
    fi
    rm -f "$TEMP_DMG_PATH"
    rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

cp -R "$APP_BUNDLE_PATH" "$STAGING_DIR/${APP_NAME}.app"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$DMG_PATH" "$TEMP_DMG_PATH"
hdiutil create \
    -srcfolder "$STAGING_DIR" \
    -volname "$VOLUME_NAME" \
    -fs HFS+ \
    -format UDRW \
    -ov \
    "$TEMP_DMG_PATH" >/dev/null

DEVICE="$(hdiutil attach -readwrite -noverify -noautoopen "$TEMP_DMG_PATH" | awk '/Apple_HFS/ {print $1; exit}')"
if [[ -z "$DEVICE" ]]; then
    echo "Failed to mount temporary DMG."
    exit 1
fi

if [[ "$STYLE_DMG" -eq 1 && "${CI:-}" != "true" ]]; then
    osascript <<EOF >/dev/null
tell application "Finder"
    tell disk "$VOLUME_NAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set bounds of container window to {120, 120, 700, 430}
        set viewOptions to the icon view options of container window
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 112
        set text size of viewOptions to 14
        set position of item "${APP_NAME}.app" of container window to {170, 170}
        set position of item "Applications" of container window to {470, 170}
        update without registering applications
        delay 1
        close
    end tell
end tell
EOF
fi

hdiutil detach "$DEVICE" >/dev/null
DEVICE=""

hdiutil convert "$TEMP_DMG_PATH" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -ov \
    -o "$DMG_PATH" >/dev/null

echo "Created installer DMG:"
echo "  $DMG_PATH"
echo
echo "Open the DMG and drag ${APP_NAME}.app into Applications."
