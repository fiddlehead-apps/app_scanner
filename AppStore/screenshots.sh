#!/bin/bash
# Takes the App Store screenshots in the simulator, in German and English, for iPhone and iPad.
#
#   AppStore/screenshots.sh            all devices and languages
#   AppStore/screenshots.sh de         one language
#
# Builds a Debug version (its -debugScreen launch arguments open the screens), fills the list
# with made-up scans (seed.py), scans a generated letter, then saves the screens to
# AppStore/screenshots/<de-DE|en-US>/<device>-<n>-<screen>.png, where fastlane metadata
# uploads them from.
#
# Environment:
#   IPHONE, IPAD   simulator names (default: iPhone 18 Pro Max, iPad Pro 13-inch (M5))
#   WAIT           seconds to wait for a scan to be read (default: 25)

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
IPHONE="${IPHONE:-iPhone 18 Pro Max}"
IPAD="${IPAD:-iPad Pro 13-inch (M5)}"
WAIT="${WAIT:-25}"
BUNDLE=eu.fiddlehead.sola.scanner
OUT="${BUILD_DIR:-/tmp/sola-build}"
APP="$OUT/scanner-shots/Build/Products/Debug-iphonesimulator/Sola Scanner.app"
LANGS=("${@:-de}")
[ $# -eq 0 ] && LANGS=(de en)

echo "Building …"
xcodebuild -project "$ROOT/SolaScanner.xcodeproj" -scheme SolaScanner -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$OUT/scanner-shots" \
  CODE_SIGNING_ALLOWED=NO build >"$OUT/scanner-shots.log" 2>&1 \
  || { echo "Build failed, see $OUT/scanner-shots.log"; exit 1; }

# shoot device lang
shoot() {
  local device="$1" lang="$2" kind="$3"
  local locale; [ "$lang" = de ] && locale=de_DE || locale=en_US
  local dir="$HERE/screenshots/${locale/_/-}"   # fastlane folder names: de-DE, en-US
  local args=(-AppleLanguages "($lang)" -AppleLocale "$locale")
  mkdir -p "$dir"
  echo "$device, $lang"
  xcrun simctl boot "$device" 2>/dev/null
  xcrun simctl bootstatus "$device" -b >/dev/null
  xcrun simctl ui "$device" appearance light
  xcrun simctl status_bar "$device" override --time 9:41 --dataNetwork wifi --wifiMode active \
    --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
  xcrun simctl uninstall "$device" "$BUNDLE" 2>/dev/null
  xcrun simctl install "$device" "$APP"

  # First launch creates the app's folders; then the made-up scans go in.
  xcrun simctl launch "$device" "$BUNDLE" "${args[@]}" >/dev/null; sleep 3
  xcrun simctl terminate "$device" "$BUNDLE"
  local data; data="$(xcrun simctl get_app_container "$device" "$BUNDLE" data)"
  mkdir -p "$data/Library/Application Support"
  /usr/bin/python3 -I "$HERE/seed.py" "$lang" "$data/Library/Application Support/scanner.json"

  # screen n name [debugScreen] [wait]
  screen() {
    xcrun simctl terminate "$device" "$BUNDLE" 2>/dev/null
    if [ -n "$3" ]; then
      xcrun simctl launch "$device" "$BUNDLE" "${args[@]}" -debugScreen "$3" >/dev/null
    else
      xcrun simctl launch "$device" "$BUNDLE" "${args[@]}" >/dev/null
    fi
    sleep "${4:-4}"
    xcrun simctl io "$device" screenshot --type=png "$dir/$kind-$1-$2.png" >/dev/null 2>&1
  }
  screen 2 scan sample "$WAIT"     # reads the letter, saves it and puts it on top of the list
  screen 1 home
  screen 3 document document
  screen 4 pdf pdf 8
  screen 5 settings settings
  xcrun simctl terminate "$device" "$BUNDLE" 2>/dev/null
  xcrun simctl status_bar "$device" clear
  xcrun simctl shutdown "$device"
}

for lang in "${LANGS[@]}"; do
  shoot "$IPHONE" "$lang" iphone
  shoot "$IPAD" "$lang" ipad
done
# The simulator saves PNGs with an alpha channel, which App Store Connect rejects.
swift "$ROOT/tools/noalpha.swift" "$HERE"/screenshots/*/*.png
echo "Done: $HERE/screenshots"
