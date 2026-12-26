#!/bin/zsh
# Builds a debug copy and drives it on the sample controller. Usage: ./check.sh <folder for pictures>
cd "${0:A:h}"; mkdir -p build "$1"; xcodegen generate --quiet
xcodebuild -project PaddleMapper.xcodeproj -scheme PaddleMapper -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build/work CODE_SIGN_IDENTITY=- build > build/check.log 2>&1 || { grep -E '\.swift.*error:' build/check.log | sort -u; exit 1; }
app="build/work/Build/Products/Debug/X-Pad Mapper.app/Contents/MacOS/X-Pad Mapper"
# Each way of leaving must end the app by itself. They run side by side.
for way in menu close saved stuck; do (
  "$app" --quit $way > "$1/quit-$way.log" 2>&1 & p=$!
  for i in {1..60}; do kill -0 $p 2>/dev/null || break; sleep 0.25; done
  if kill -9 $p 2>/dev/null; then end="FAIL quit $way: still running after 15 seconds"
  elif wait $p; then end="ok   quit $way: the app ends by itself"; else end="FAIL quit $way: the app crashed"; fi
  { grep -E '^(ok|FAIL)' "$1/quit-$way.log"; print -r -- "$end"; }
) & done; wait
"$app" --clicks "$1" 2>&1 | grep -E '^(ok|FAIL)'
[[ "$2" == clicks ]] || "$app" --full "$1" 2>&1 | grep -E '^(ok|FAIL)'
[[ "$2" == clicks ]] || "$app" --tour "$1" 2>&1 | grep -E '^(ok|FAIL)'
