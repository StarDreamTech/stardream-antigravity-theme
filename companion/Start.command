#!/bin/zsh
set -eu
cd "${0:A:h}"
app="$PWD/.build/StarDreamXingya.app"
binary="$app/Contents/MacOS/StarDreamXingya"
if [[ ! -x "$binary" || -n "$(find . -maxdepth 1 \( -name '*.swift' -o -name Info.plist \) -newer "$binary" -print -quit)" ]]; then
  mkdir -p "$app/Contents/MacOS"
  swiftc -O ./*.swift -o "$binary"
  cp Info.plist "$app/Contents/Info.plist"
  codesign --force --sign - "$app"
fi
if [[ "${1:-}" == --foreground ]]; then
  exec "$binary" --foreground
fi
open -g "$app"
