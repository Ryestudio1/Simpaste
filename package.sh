#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
name="Simpaste-$version-arm64.dmg"
SIMP_SIGN=- bash build.sh
stage=$(mktemp -d "$PWD/build/distribution.XXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/volume"
ditto --norsrc --noextattr build/Simpaste.app "$stage/volume/Simpaste.app"
codesign --verify --strict "$stage/volume/Simpaste.app"
ln -s /Applications "$stage/volume/Applications"
cp LICENSE "$stage/volume/LICENSE.txt"
cp Assets/NOTICE.md "$stage/volume/视觉素材说明.md"
mkdir "$stage/volume/使用指南"
cp -R docs/. "$stage/volume/使用指南/"
hdiutil create -quiet -fs HFS+ -format UDZO -volname "Simpaste $version" -srcfolder "$stage/volume" "$stage/$name"
hdiutil verify "$stage/$name"
mv "$stage/$name" build/
(cd build && shasum -a 256 "$name" | tee "$name.sha256")
