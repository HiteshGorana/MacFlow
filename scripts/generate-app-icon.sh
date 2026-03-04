#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICON_NAME="${1:-AppIcon}"
ASSETS_DIR="$ROOT_DIR/assets/icons"
ICONSET_DIR="$ASSETS_DIR/${ICON_NAME}.iconset"
MASTER_PNG="$ASSETS_DIR/${ICON_NAME}-1024.png"
ICNS_PATH="$ASSETS_DIR/${ICON_NAME}.icns"
SWIFT_MODULE_CACHE="/tmp/swift-module-cache"

mkdir -p "$ASSETS_DIR"
mkdir -p "$SWIFT_MODULE_CACHE"
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

SWIFTPM_MODULECACHE_OVERRIDE="$SWIFT_MODULE_CACHE" \
CLANG_MODULE_CACHE_PATH="$SWIFT_MODULE_CACHE" \
xcrun swift "$ROOT_DIR/scripts/generate_app_icon.swift" "$MASTER_PNG"

sips -z 16 16 "$MASTER_PNG" --out "$ICONSET_DIR/icon_16x16.png" >/dev/null
sips -z 32 32 "$MASTER_PNG" --out "$ICONSET_DIR/icon_16x16@2x.png" >/dev/null
sips -z 32 32 "$MASTER_PNG" --out "$ICONSET_DIR/icon_32x32.png" >/dev/null
sips -z 64 64 "$MASTER_PNG" --out "$ICONSET_DIR/icon_32x32@2x.png" >/dev/null
sips -z 128 128 "$MASTER_PNG" --out "$ICONSET_DIR/icon_128x128.png" >/dev/null
sips -z 256 256 "$MASTER_PNG" --out "$ICONSET_DIR/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$MASTER_PNG" --out "$ICONSET_DIR/icon_256x256.png" >/dev/null
sips -z 512 512 "$MASTER_PNG" --out "$ICONSET_DIR/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$MASTER_PNG" --out "$ICONSET_DIR/icon_512x512.png" >/dev/null
sips -z 1024 1024 "$MASTER_PNG" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null

iconutil -c icns "$ICONSET_DIR" -o "$ICNS_PATH"

echo "Generated icon assets:"
echo "  $MASTER_PNG"
echo "  $ICONSET_DIR"
echo "  $ICNS_PATH"
