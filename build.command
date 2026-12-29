#!/bin/zsh
set -eu
cd "$(dirname "$0")"
build="${BUILD_DIR:-$PWD/.build}"
target="$(uname -m)-apple-macos14.0"
res="$build/TinCode.app/Contents/Resources"
bin="$build/TinCode.app/Contents/MacOS/TinCode"
mkdir -p "$res" "$build/TinCode.app/Contents/MacOS" "$build/TinCode.iconset" "$build/cache"
args=(-module-cache-path "${MODULE_CACHE:-$build/cache}" -target "$target")
cp Info.plist "$build/TinCode.app/Contents/"
cp Resources/* "$res/"
if [[ ! -f "$build/TinCode.icns" || Tools/Icon.swift -nt "$build/TinCode.icns" ]]; then
  swiftc "$args[@]" Tools/Icon.swift -o "$build/icon"
  "$build/icon" "$build"
fi
cp "$build/TinCode.icns" "$build/Mark.png" "$res/"
echo '["AppIntent","AppEntity","AppEnum","AppShortcutsProvider"]' > "$build/protocols.json"
printf '%s\n' "$PWD"/Sources/*.swift > "$build/sources"
echo "$build/TinCode.swiftconstvalues" > "$build/constlist"
swiftc "$args[@]" -O -whole-module-optimization -module-name TinCode -Xfrontend -const-gather-protocols-file -Xfrontend "$build/protocols.json" -emit-const-values-path "$build/TinCode.swiftconstvalues" Sources/*.swift -o "$bin"
dev="/Applications/Xcode.app/Contents/Developer"
tc="$dev/Toolchains/XcodeDefault.xctoolchain"
if [[ -x "$tc/usr/bin/appintentsmetadataprocessor" ]]; then
  "$tc/usr/bin/appintentsmetadataprocessor" --output "$res" --toolchain-dir "$tc" --module-name TinCode --sdk-root "$(xcrun --show-sdk-path)" --xcode-version "$(plutil -extract ProductBuildVersion raw "$dev/../version.plist")" --platform-family macOS --deployment-target 14.0 --target-triple "$target" --source-file-list "$build/sources" --swift-const-vals-list "$build/constlist" --force
else
  echo "Xcode not found. Skipping Shortcuts metadata."
fi
codesign --force --sign - "$build/TinCode.app"
codesign --verify --strict "$build/TinCode.app"
echo "$build/TinCode.app"
