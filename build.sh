#!/bin/zsh
# Builds a signed release into build/X-Pad Mapper.app. Signing uses your own Apple Development certificate.
set -e
cd "${0:A:h}"
mkdir -p build
(cd Core && swift test) > build/tests.log 2>&1 & tests=$!   # runs beside the build
xcodegen generate --quiet
team=$(security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject -nameopt multiline | awk -F' = ' '/organizationalUnitName/{print $2; exit}')
[[ -n "$team" ]] || { echo "No Apple Development certificate found. Add your Apple ID in Xcode > Settings > Accounts."; exit 1; }
xcodebuild -quiet -project PaddleMapper.xcodeproj -scheme PaddleMapper -configuration Release -destination 'platform=macOS,arch=arm64' -derivedDataPath build/work \
  DEVELOPMENT_TEAM="$team" CODE_SIGN_IDENTITY="Apple Development" build
wait $tests || { cat build/tests.log; echo "Tests failed."; exit 1; }
rm -rf "build/X-Pad Mapper.app"
ditto "build/work/Build/Products/Release/X-Pad Mapper.app" "build/X-Pad Mapper.app"
# Sign explicitly: exact identifiers, hardened runtime, no entitlements. Inner code first.
codesign --force --options runtime --identifier local.paddlemapper.helper --sign "Apple Development" "build/X-Pad Mapper.app/Contents/MacOS/local.paddlemapper.helper"
codesign --force --options runtime --identifier local.paddlemapper.app --sign "Apple Development" "build/X-Pad Mapper.app"
codesign --verify --deep --strict "build/X-Pad Mapper.app"
# The app and helper only trust each other under these exact identities.
for pair in "app:build/X-Pad Mapper.app" "helper:build/X-Pad Mapper.app/Contents/MacOS/local.paddlemapper.helper"; do
  codesign --verify -R="anchor apple generic and identifier \"local.paddlemapper.${pair%%:*}\" and certificate leaf[subject.OU] = \"$team\"" "${pair#*:}"
done
# The 3D model's license requires its credit. No credit, no app.
./check_credit.sh "build/X-Pad Mapper.app" || { rm -rf "build/X-Pad Mapper.app"; exit 1; }
echo "Built build/X-Pad Mapper.app"
