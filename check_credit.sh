#!/bin/zsh
# The 3D model is used under CC BY 4.0, which requires its credit. No credit, no app: build.sh calls this and stops if it fails.
# Usage: ./check_credit.sh "<App>.app"   (run from the project folder)
credit='"Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).'
missing=()
[[ "$(plutil -extract ModelCredit raw "$1/Contents/Info.plist" 2>/dev/null)" == "$credit" ]] || missing+=("the app's Info.plist")
for f in README.md THIRD_PARTY.md; do grep -qF -- "$credit" $f || missing+=($f); done
grep -qF -- "$credit" docs/controller.js || missing+=("the website's drawing")
grep -qF -- "$credit" Core/Sources/LineArt/OutlineData.swift || missing+=("the line drawing's data")
grep -q 'About.show()' App/PaddleMapperApp.swift && grep -q 'ModelCredit.text' App/PaddleMapperApp.swift || missing+=("the About window")
(( $#missing == 0 )) && exit 0
echo "The 3D model's credit is missing from: ${(j:, :)missing}. Put it back; its license requires it."
exit 1
