#!/bin/bash
# Package build/ego tiny.app as the installer DMG that EGO_TINY_DOWNLOAD
# (tiny/links.env) points to. Run tiny/build-tiny.sh first.
#
# The DMG holds a copy of the proprietary ego lite app, patched. Keep it for
# your own machines; do not publish it without Citro Labs' permission.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
APP="$REPO/build/ego tiny.app"
[ -d "$APP" ] || { echo "build/ego tiny.app not found; run tiny/build-tiny.sh" >&2; exit 1; }
. "$REPO/tiny/links.env"
DMG="$REPO/build/$(basename "$EGO_TINY_DOWNLOAD")"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -Rc "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -quiet -volname "ego tiny" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG"
# Checksum file names the DMG without a path, so it verifies next to the DMG.
(cd "$(dirname "$DMG")" && shasum -a 256 "$(basename "$DMG")") | tee "$DMG.sha256"
# The ego lite version this build is based on (shown on the download page).
plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist" > "$REPO/build/version.txt"
echo "built: $DMG"
echo "publish $(basename "$DMG"), its .sha256 and version.txt to $EGO_TINY_DOWNLOAD's directory"
echo "(LAN/tailnet-only site; procedure in home-server-iac apps/ego-tiny/README.md)"
