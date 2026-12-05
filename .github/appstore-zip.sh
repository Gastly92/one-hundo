#!/usr/bin/env bash
# Zips the App Store screenshots
# (OneHundoTests/__Snapshots__/AppStoreTests)
# for upload from an iPhone: one folder per
# slot in App Store Connect's Media
# Manager, each picture named 1-challenge
# to 7-dark so they sort in upload order.
# Checks each picture is its slot's size.
# Run from the repo root; writes
# appstore-screenshots-<version>.zip into
# the folder given (default: here). Don't
# commit the zip: it only repeats images
# already in the repo.
set -euo pipefail

dir=OneHundoTests/__Snapshots__/AppStoreTests
out=${1:-.}
key=MARKETING_VERSION
pattern="s/.*$key: \"\(.*\)\"/\1/p"
version=$(sed -n "$pattern" project.yml)
name="One Hundo $version screenshots"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Folder, file name suffix, then the size
# App Store Connect takes, for each slot.
slots=(
  "1 Medium (required)|-medium|1206x2622"
  "2 Large||1320x2868"
  "3 iPhone Duo|-duo|2007x2853"
)

# A PNG's width x height, from its header.
size() {
  local w h
  w=$(od -An -tu4 --endian=big -j16 -N4 "$1")
  h=$(od -An -tu4 --endian=big -j20 -N4 "$1")
  echo "$((w))x$((h))"
}

# The shots' names, from the required size.
shots=()
for file in "$dir"/*-medium.png; do
  file=${file##*/testScreenshots.}
  shots+=("${file%-medium.png}")
done
if ((${#shots[@]} != 7)); then
  echo "Found ${#shots[@]} shots, not 7" >&2
  exit 1
fi

for slot in "${slots[@]}"; do
  IFS='|' read -r folder suffix want \
    <<<"$slot"
  mkdir -p "$tmp/$name/$folder"
  for shot in "${shots[@]}"; do
    file="$dir/testScreenshots.$shot$suffix.png"
    got=$(size "$file")
    if [[ $got != "$want" ]]; then
      echo "$file: $got, not $want" >&2
      exit 1
    fi
    cp "$file" "$tmp/$name/$folder/$shot.png"
  done
done

zip="appstore-screenshots-$version.zip"
mkdir -p "$out"
(cd "$tmp" && zip -qrX "$zip" "$name")
mv "$tmp/$zip" "$out/"
echo "$out/$zip"
