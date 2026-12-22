#!/usr/bin/env bash
# Build and install the Deep Space screen saver.
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="Deep Space"
EXEC="SpaceSaver"
BUILD="build/$NAME.saver"
DEST="$HOME/Library/Screen Savers/$NAME.saver"

rm -rf "$BUILD"
mkdir -p "$BUILD/Contents/MacOS" "$BUILD/Contents/Resources"
cp home/rice/screensaver/space/index.html "$BUILD/Contents/Resources/"

cat >"$BUILD/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>com.greyson.spacesaver</string>
  <key>CFBundleName</key><string>Deep Space</string>
  <key>CFBundleExecutable</key><string>SpaceSaver</string>
  <key>CFBundlePackageType</key><string>BNDL</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>NSPrincipalClass</key><string>SpaceSaverView</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
</dict>
</plist>
PLIST

xcrun clang -dynamiclib -fobjc-arc -O2 \
  -o "$BUILD/Contents/MacOS/$EXEC" \
  home/rice/screensaver/SpaceSaverView.m \
  -framework Cocoa -framework WebKit \
  -Xlinker -F -Xlinker /System/Library/PrivateFrameworks \
  -Xlinker -framework -Xlinker ScreenSaver

mkdir -p "$HOME/Library/Screen Savers"
rm -rf "$DEST"
cp -R "$BUILD" "$DEST"
echo "installed $DEST"
