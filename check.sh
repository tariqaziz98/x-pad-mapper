#!/bin/zsh
# Builds a debug copy and drives it on the sample controller. Usage: ./check.sh <folder for pictures>
cd "${0:A:h}"; mkdir -p build "$1"; xcodegen generate --quiet
xcodebuild -project PaddleMapper.xcodeproj -scheme PaddleMapper -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build/work CODE_SIGN_IDENTITY=- build > build/check.log 2>&1 || { grep -E '\.swift.*error:' build/check.log | sort -u; exit 1; }
app="build/work/Build/Products/Debug/X-Pad Mapper.app/Contents/MacOS/X-Pad Mapper"
"$app" --clicks "$1" 2>&1 | grep -E '^(ok|FAIL)'
[[ "$2" == clicks ]] || "$app" --tour "$1" 2>&1 | grep -E '^(ok|FAIL)'
