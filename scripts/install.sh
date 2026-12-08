#!/bin/bash
# Build → .app with icon → /Applications → Desktop shortcut
set -e
cd "$(dirname "$0")/.."
APP=DoubleDown
swift build -c release
B=build/$APP.app
rm -rf build && mkdir -p $B/Contents/MacOS $B/Contents/Resources
cp .build/release/$APP $B/Contents/MacOS/

swift scripts/icon.swift build/icon.png
I=build/AppIcon.iconset; mkdir -p $I
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon.png --out $I/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) build/icon.png --out $I/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns $I -o $B/Contents/Resources/AppIcon.icns

cat > $B/Contents/Info.plist <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Double Down</string>
<key>CFBundleExecutable</key><string>$APP</string>
<key>CFBundleIdentifier</key><string>com.local.doubledown</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PL

rm -rf "/Applications/Double Down.app"
cp -R $B "/Applications/Double Down.app"
ln -sf "/Applications/Double Down.app" ~/Desktop/"Double Down"
echo "Installed to /Applications + Desktop shortcut"
