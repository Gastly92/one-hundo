#!/usr/bin/env python3
"""Fails unless the app's entitlements file
asks for what iCloud sync needs: push (for
CloudKit's change notices), CloudKit and
One Hundo's container. TestFlight checks
the signed app has what the file asks for
(the template's entitlements.sh); this
keeps the file itself from losing one.
"""
import plistlib
import sys

PATH = "OneHundo/OneHundo.entitlements"
CLOUD = "com.apple.developer.icloud"
NEEDS = {
    "aps-environment": None,
    f"{CLOUD}-services": "CloudKit",
    f"{CLOUD}-container-identifiers":
        "iCloud.com.gastly92.onehundo",
}

path = sys.argv[1] if sys.argv[1:] else PATH
with open(path, "rb") as file:
    have = plistlib.load(file)
missing = [
    key if item is None else f"{key}: {item}"
    for key, item in NEEDS.items()
    if key not in have
    or item is not None
    and item not in have[key]
]
for entry in missing:
    print(f"::error::{path} lacks {entry}")
if missing:
    sys.exit(1)
print(f"{path} has all {len(NEEDS)}"
      " entitlements iCloud sync needs.")
