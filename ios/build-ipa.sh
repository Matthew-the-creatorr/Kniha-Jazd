#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
xcodegen generate --spec project.yml
out="$PWD/build-device"
xcodebuild -project KnihaJazd.xcodeproj -scheme KnihaJazd -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$out" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  MARKETING_VERSION=0.6.1 CURRENT_PROJECT_VERSION=61 build
app="$out/Build/Products/Release-iphoneos/KnihaJazd.app"
bin="$app/KnihaJazd"
test -x "$bin"
xcrun lipo "$bin" -verify_arch arm64
xcrun vtool -show-build "$bin" | grep -E 'platform[[:space:]]+IOS[[:space:]]*
plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleSupportedPlatforms.0 raw "$app/Info.plist")" = iPhoneOS
test "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = sk.knihajazd.mobile
for key in NSCameraUsageDescription NSLocationWhenInUseUsageDescription; do
  test -n "$(plutil -extract "$key" raw "$app/Info.plist")"
done
test "$(plutil -extract UIBackgroundModes.0 raw "$app/Info.plist")" = location
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/Payload"
ditto --norsrc "$app" "$tmp/Payload/KnihaJazd.app"
ipa=KnihaJazd-iPhone-v0.6-Unsigned.ipa
(cd "$tmp" && /usr/bin/zip -qry "$ipa" Payload && unzip -tq "$ipa")
mv "$tmp/$ipa" "$out/$ipa"
shasum -a 256 "$out/$ipa"

plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleSupportedPlatforms.0 raw "$app/Info.plist")" = iPhoneOS
test "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = sk.knihajazd.mobile
for key in NSCameraUsageDescription NSLocationWhenInUseUsageDescription; do
  test -n "$(plutil -extract "$key" raw "$app/Info.plist")"
done
test "$(plutil -extract UIBackgroundModes.0 raw "$app/Info.plist")" = location
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/Payload"
ditto --norsrc "$app" "$tmp/Payload/KnihaJazd.app"
ipa=KnihaJazd-iPhone-v0.6-Unsigned.ipa
(cd "$tmp" && /usr/bin/zip -qry "$ipa" Payload && unzip -tq "$ipa")
mv "$tmp/$ipa" "$out/$ipa"
shasum -a 256 "$out/$ipa"
