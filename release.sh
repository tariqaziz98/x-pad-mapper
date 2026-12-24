#!/bin/zsh
# Makes the download: build/X-Pad-Mapper-<version>.dmg, signed with the project's own certificate, which holds no personal details.
# ./release.sh "<earlier app>.app" keeps the helper of that version, so nobody has to approve it again.
# Do that only when nothing the helper does has changed (Helper, USBTransport, FramePolicy, HelperXPC).
# The first run makes that certificate in a keychain of its own. Keep that folder: updates must use the same certificate.
set -eo pipefail
keep="${1:+${1:A}}"
cd "${0:A:h}"
name="X-Pad Mapper"
keys="$HOME/Library/Application Support/X-Pad Mapper Signing"; chain="$keys/signing.keychain-db"
if [[ ! -e "$chain" ]]; then
  umask 077; mkdir -p "$keys"; tmp=$(mktemp -d); pass=$(openssl rand -hex 24); made=0
  trap 'rm -rf $tmp; (( made )) || { security delete-keychain "$chain" 2>/dev/null; rm -f "$keys/password" "$keys/certificate.pem"; }' EXIT
  /usr/bin/openssl req -x509 -newkey rsa:3072 -nodes -days 3650 -subj "/CN=$name" -keyout $tmp/key -out $tmp/cert \
    -config <(print "[req]\ndistinguished_name=d\nx509_extensions=e\n[d]\n[e]\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=critical,codeSigning\nbasicConstraints=critical,CA:false") 2>/dev/null
  /usr/bin/openssl pkcs12 -export -inkey $tmp/key -in $tmp/cert -out $tmp/p12 -passout pass:$pass -name "$name"
  print -r -- $pass > "$keys/password"
  security create-keychain -p $pass "$chain"
  security unlock-keychain -p $pass "$chain"
  security import $tmp/p12 -f pkcs12 -k "$chain" -P $pass -T /usr/bin/codesign > /dev/null
  security set-key-partition-list -S apple-tool:,apple: -s -k $pass "$chain" > /dev/null
  cp $tmp/cert "$keys/certificate.pem"; made=1
  umask 022
fi
security unlock-keychain -p "$(<"$keys/password")" "$chain"
hash=$(/usr/bin/openssl x509 -in "$keys/certificate.pem" -outform DER | shasum | cut -d' ' -f1)

mkdir -p build
(cd Core && swift test) > build/tests.log 2>&1 & tests=$!
xcodegen generate --quiet
xcodebuild -quiet -project PaddleMapper.xcodeproj -scheme PaddleMapper -configuration Release -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build/release CODE_SIGNING_ALLOWED=NO ARCHS=arm64 ONLY_ACTIVE_ARCH=NO GCC_WARN_INHIBIT_ALL_WARNINGS=YES SWIFT_SUPPRESS_WARNINGS=YES build
wait $tests || { cat build/tests.log; echo "Tests failed."; exit 1; }

stage=build/dmg; rm -rf $stage; mkdir -p $stage
app="$stage/$name.app"; id=local.xpadmapper; old=local.paddlemapper.helper
ditto "build/release/Build/Products/Release/$name.app" "$app"
strip -S "$app/Contents/MacOS/"*   # removes build notes, which name folders on this Mac
# The download has IDs of its own: macOS ties an ID to its first signer, so it must not share one with copies built with Xcode.
# Without an Apple team, macOS approves one exact helper. Its name ends in a code made from its contents:
# the same helper keeps its name and approval in the next version, and a changed one is approved again.
label=$id.helper.$(shasum -a 256 "$app/Contents/MacOS/$old" | cut -c1-8)
helper="$app/Contents/MacOS/$label"; daemons="$app/Contents/Library/LaunchDaemons"
mv "$app/Contents/MacOS/$old" "$helper"
sed -e "s/$old/$label/g" -e "s/local\.paddlemapper\.app/$id.app/g" "$daemons/$old.plist" > "$daemons/$label.plist"; rm "$daemons/$old.plist"
plutil -replace CFBundleIdentifier -string $id.app "$app/Contents/Info.plist"
if [[ -n "$keep" ]]; then
  rm "$helper" "$daemons/$label.plist"
  label=$(basename "$keep/Contents/Library/LaunchDaemons/"$id.helper.*.plist .plist); helper="$app/Contents/MacOS/$label"
  ditto "$keep/Contents/MacOS/$label" "$helper"; ditto "$keep/Contents/Library/LaunchDaemons/$label.plist" "$daemons/$label.plist"
  echo "Kept the helper $label"
fi
for pair in "$label:$helper" "$id.app:$app"; do
  # A kept helper stays exactly as it was approved.
  [[ -n "$keep" && "${pair#*:}" == "$helper" ]] || codesign --force --timestamp=none --options runtime --keychain "$chain" --identifier ${pair%%:*} --sign $hash "${pair#*:}"
  codesign --verify --strict -R="identifier \"${pair%%:*}\" and certificate leaf = H\"$hash\"" "${pair#*:}"
done
codesign --verify --deep --strict "$app"
touch "$app"   # a new date tells macOS to stop showing the icon it saved from the version before
./check_credit.sh "$app"
# Nothing personal may end up in the download.
who="$(id -un)|/Users/|$(id -F)|@(gmail|outlook|icloud)"
if grep -rlaiE "$who" "$app"; then echo "The files above hold personal details. Stopped."; exit 1; fi

ln -s /Applications $stage/Applications
cp THIRD_PARTY.md "$stage/Credits and licenses.txt"
cat > "$stage/Read me first.txt" <<'T'
How to install X-Pad Mapper

1. Drag X-Pad Mapper to the Applications folder.
2. Open it from the Applications folder. macOS says it cannot check the app. Click Done.
3. Open System Settings, then Privacy & Security. Scroll down. Next to X-Pad Mapper, click Open Anyway.
4. Open the app again if it does not open by itself.

macOS blocks the app at first because Apple has not checked it. If you do not trust it, do not open it.
You can read all of the code, or build the app yourself: https://github.com/tariqaziz98/x-pad-mapper

You need an Xbox Elite Series 2, a USB cable that can send data, and a Mac with an Apple chip and macOS 26 or later.

X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft.
The app changes settings stored on your controller. Use it at your own risk.
T
version=$(defaults read "$PWD/$app/Contents/Info" CFBundleShortVersionString)
dmg="build/X-Pad-Mapper-$version.dmg"; rm -f $dmg
hdiutil create -quiet -volname "$name" -srcfolder $stage -fs APFS -format ULFO $dmg
hdiutil verify -quiet $dmg
echo "Made $dmg"; shasum -a 256 $dmg
