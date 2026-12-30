#!/bin/zsh
# Build both Mac architectures and package a locally signed drag-and-drop installer.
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
target="$(plutil -extract LSMinimumSystemVersion raw "$app/Contents/Info.plist")"

# Reuse the native build's resources and Shortcuts metadata.
case "$(lipo -archs "$bin")" in
  arm64) other=x86_64 ;;
  x86_64) other=arm64 ;;
  *) echo "Expected a single native architecture from build.command" >&2; exit 1 ;;
esac
swiftc -target "$other-apple-macos$target" -module-cache-path "$MODULE_CACHE" \
  -Osize -whole-module-optimization -module-name TinCedor Sources/*.swift -o "$work/other"
strip -x -S "$work/other"
lipo -create "$bin" "$work/other" -output "$work/universal"
mv "$work/universal" "$bin"
codesign --force --sign - "$app"
codesign --verify --deep --strict --all-architectures "$app"
lipo "$bin" -verify_arch arm64
lipo "$bin" -verify_arch x86_64
ln -s /Applications "$work/volume/Applications"

# Produce a read-only HFS+ image without mounting a temporary writable volume.
hdiutil makehybrid -hfs -hfs-volume-name TinCedor -o "$work/stage.dmg" "$work/volume"
hdiutil convert "$work/stage.dmg" -format UDZO -o "$work/installer.dmg"
hdiutil verify "$work/installer.dmg"
output="$BUILD_DIR/TinCedor-$version.dmg"
mv "$work/installer.dmg" "$output"
shasum -a 256 "$output"
