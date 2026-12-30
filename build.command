#!/bin/zsh
set -eu
cd "$(dirname "$0")"
build="${BUILD_DIR:-$PWD/.build}"
target="$(uname -m)-apple-macos14.0"
res="$build/TinCedor.app/Contents/Resources"
bin="$build/TinCedor.app/Contents/MacOS/TinCedor"
mkdir -p "$res" "$build/TinCedor.app/Contents/MacOS" "$build/TinCedor.iconset" "$build/cache"
args=(-module-cache-path "${MODULE_CACHE:-$build/cache}" -target "$target")
cp Info.plist "$build/TinCedor.app/Contents/"
cp Resources/*.txt "$res/"
# Remove the redundant uncompressed file when updating a previous build.
rm -f "$res/highlight.min.js"
if [[ ! -f "$res/Syntax.bin" || Resources/highlight.min.js -nt "$res/Syntax.bin" || Tools/Pack.swift -nt "$res/Syntax.bin" ]]; then
  swiftc "$args[@]" Tools/Pack.swift -o "$build/pack"
  "$build/pack" Resources/highlight.min.js "$res/Syntax.bin"
fi
if [[ ! -f "$build/TinCedor.icns" || Tools/Icon.swift -nt "$build/TinCedor.icns" ]]; then
  swiftc "$args[@]" Tools/Icon.swift -o "$build/icon"
  "$build/icon" "$build"
fi
cp "$build/TinCedor.icns" "$build/Mark.png" "$res/"
echo '["AppIntent","AppEntity","AppEnum","AppShortcutsProvider"]' > "$build/protocols.json"
printf '%s\n' "$PWD"/Sources/*.swift > "$build/sources"
echo "$build/TinCedor.swiftconstvalues" > "$build/constlist"
swiftc "$args[@]" -Osize -whole-module-optimization -module-name TinCedor -Xfrontend -const-gather-protocols-file -Xfrontend "$build/protocols.json" -emit-const-values-path "$build/TinCedor.swiftconstvalues" Sources/*.swift -o "$bin"
dev="/Applications/Xcode.app/Contents/Developer"
tc="$dev/Toolchains/XcodeDefault.xctoolchain"
if [[ -x "$tc/usr/bin/appintentsmetadataprocessor" ]]; then
  "$tc/usr/bin/appintentsmetadataprocessor" --output "$res" --toolchain-dir "$tc" --module-name TinCedor --sdk-root "$(xcrun --show-sdk-path)" --xcode-version "$(plutil -extract ProductBuildVersion raw "$dev/../version.plist")" --platform-family macOS --deployment-target 14.0 --target-triple "$target" --source-file-list "$build/sources" --swift-const-vals-list "$build/constlist" --force
else
  echo "Xcode not found. Skipping Shortcuts metadata."
fi
strip -x -S "$bin"
codesign --force --sign - "$build/TinCedor.app"
codesign --verify --strict "$build/TinCedor.app"
echo "$build/TinCedor.app"
