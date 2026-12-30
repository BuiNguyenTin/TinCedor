#!/bin/zsh
# Package the native Apple silicon app as a drag-and-drop installer.
set -eu
cd "$(dirname "$0")"
export BUILD_DIR="${BUILD_DIR:-$PWD/.build}"
export MODULE_CACHE="${MODULE_CACHE:-$BUILD_DIR/cache}"
./build.command

work="$(mktemp -d "$BUILD_DIR/package.XXXXXX")"
trap 'rm -rf "$work"' EXIT
mkdir "$work/volume"
app="$work/volume/TinCedor.app"
ditto --norsrc --noextattr "$BUILD_DIR/TinCedor.app" "$app"
bin="$app/Contents/MacOS/TinCedor"
version="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"

if [[ "$(lipo -archs "$bin")" != arm64 ]]; then
  echo "Expected a single arm64 executable for Apple silicon." >&2
  exit 1
fi
codesign --verify --deep --strict "$app"
ln -s /Applications "$work/volume/Applications"

# Produce a read-only HFS+ image without mounting a temporary writable volume.
hdiutil makehybrid -hfs -hfs-volume-name TinCedor -o "$work/stage.dmg" "$work/volume"
hdiutil convert "$work/stage.dmg" -format UDZO -o "$work/installer.dmg"
hdiutil verify "$work/installer.dmg"
output="$BUILD_DIR/TinCedor-${version}-arm64.dmg"
mv "$work/installer.dmg" "$output"
shasum -a 256 "$output"
