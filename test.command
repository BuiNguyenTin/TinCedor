#!/bin/zsh
set -eu
cd "$(dirname "$0")"
root="$PWD"
build="${BUILD_DIR:-$root/.build}"
export BUILD_DIR="$build"
export MODULE_CACHE="${MODULE_CACHE:-$build/cache}"
./build.command
mkdir -p "$build/check"
cp "$build/TinCode.app/Contents/Resources/Syntax.bin" "$build/Mark.png" "$build/check/"
swiftc -target "$(uname -m)-apple-macos14.0" -module-cache-path "$MODULE_CACHE" Sources/{Artwork,Canvas,Photo,Render,Shortcuts,Studio,Style,Syntax}.swift Tests/main.swift -o "$build/check/tests"
cp "$build/TinCode.app/Contents/MacOS/TinCode" "$build/check/TinCodeCheck"
cd "$build/check"
./tests
./TinCodeCheck --check
