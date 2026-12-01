#!/usr/bin/env bash
# Temporary (duo-probe.yml): boots an
# iPhone Duo, opens One Hundo and Settings
# on it and saves screenshots in probe/.
set -euo pipefail
mkdir -p probe
devices=$(
  xcrun simctl list devices available -j
)
udid=$(jq -r 'first(.devices[][]
  | select(.name | test("Duo"))
  | .udid) // empty' <<<"$devices")
if [ -z "$udid" ]; then
  type=$(xcrun simctl list devicetypes -j \
    | jq -r 'first(.devicetypes[]
      | select(.name | test("Duo"))
      | .identifier) // empty')
  if [ -z "$type" ]; then
    echo "::error::No iPhone Duo type"
    exit 1
  fi
  udid=$(xcrun simctl create Duo "$type")
fi
echo "Duo: $udid"
xcrun simctl boot "$udid" || true
xcrun simctl bootstatus "$udid" -b
app=build/Build/Products
app+=/Debug-iphonesimulator/OneHundo.app
xcrun simctl install "$udid" "$app"
shot() {
  sleep 8
  xcrun simctl io "$udid" screenshot \
    "probe/$1.png"
  sips -g pixelWidth -g pixelHeight \
    "probe/$1.png"
}
xcrun simctl launch "$udid" \
  com.gastly92.onehundo -uiTesting \
  -seedSampleData -showScreen tabs
shot onehundo
xcrun simctl terminate "$udid" \
  com.gastly92.onehundo || true
xcrun simctl launch "$udid" \
  com.apple.Preferences
shot settings
xcrun simctl spawn "$udid" log show \
  --last 2m --predicate \
  'process == "OneHundo"' --style compact \
  | grep -i -E 'scene|window|size' \
  | tail -n 40 || true
