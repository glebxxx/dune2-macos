#!/bin/bash
# Assemble "Super Dune II.app" from a built engine tree and wrap it in a DMG. The app contains no game data:
# its launcher downloads Super Dune II from the Internet Archive on the first start.
#
# Usage: source/package.sh <built dunelegacy source tree> [output dir]     (default output: ./dist)
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "${1:?path to the built dunelegacy source tree}" && pwd)"
OUT="$(mkdir -p "${2:-$REPO/dist}" && cd "${2:-$REPO/dist}" && pwd)"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$REPO/source/Info.plist")"

APP="$OUT/Super Dune II.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$REPO/source/Info.plist" "$APP/Contents/"
cp "$REPO/source/SuperDuneII" "$SRC/build/src/dunelegacy" "$APP/Contents/MacOS/"
chmod +x "$APP/Contents/MacOS/SuperDuneII"
cp "$REPO/source/dunelegacy.icns" "$APP/Contents/Resources/"

# the engine's own data (free): its UI graphics, the open Super Dune 2 re-creation, translations and maps
cp "$SRC"/data/{LEGACY.PAK,OPENSD2.PAK,GFXHD.PAK,Dune2-Versions.txt} "$APP/Contents/Resources/"
cp -R "$SRC/data/locale" "$SRC/data/maps" "$APP/Contents/Resources/"
find "$APP/Contents/Resources/locale" -type f \( -name "*.cmake" -o -name CMakeLists.txt \) -delete

python3 -I "$REPO/source/make_bundle.py" "$APP" dunelegacy
codesign --verify --deep "$APP"

DMG="$OUT/Dune-2-macOS-$VERSION.dmg"
STAGE="$(mktemp -d)"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -quiet -volname "Super Dune II" -srcfolder "$STAGE" -format UDZO "$DMG"
rm -rf "$STAGE"

echo "Built $APP"
echo "Built $DMG"
