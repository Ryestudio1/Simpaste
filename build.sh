#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
app=build/Simpaste.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun swiftc -O -swift-version 5 -target arm64-apple-macosx26.0 -module-cache-path "$PWD/build/cache" Sources/*.swift -o "$app/Contents/MacOS/Simpaste"
cp Info.plist "$app/Contents/"
cp Assets/AppIcon.icns Assets/MenuCat.svg Assets/Lulu.png "$app/Contents/Resources/"
codesign --force --sign "${SIMP_SIGN:--}" "$app"
codesign --verify --strict "$app"
echo "Built $app"
