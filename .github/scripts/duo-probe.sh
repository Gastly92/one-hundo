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
# $1: file name, $2: display (1 outer,
# 3 inner).
shot() {
  xcrun simctl io "$udid" screenshot \
    --display="$2" "probe/$1.png" || true
}
# $1: display to power on, $2: off.
fold() {
  xcrun simctl io "$udid" screenConfig \
    --display="$1" power on || true
  xcrun simctl io "$udid" screenConfig \
    --display="$2" power off || true
  sleep 5
}
open() {
  xcrun simctl terminate "$udid" "$1" \
    2>/dev/null || true
  xcrun simctl launch "$udid" "$@"
  sleep 10
}
one=(com.gastly92.onehundo -uiTesting
  -seedSampleData -showScreen tabs)
xcrun simctl io "$udid" enumerate \
  | grep -i -E 'display|power|screen' \
  | head -n 40 || true
open "${one[@]}"
shot onehundo-asis-outer 1
shot onehundo-asis-inner 3
# Open: inner on, outer off.
fold 3 1
open "${one[@]}"
shot onehundo-open 3
open com.apple.Preferences
shot settings-open 3
# Closed: outer on, inner off.
fold 1 3
open "${one[@]}"
shot onehundo-closed 1
for f in probe/*.png; do
  sips -g pixelWidth -g pixelHeight "$f"
done
