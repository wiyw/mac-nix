#!/usr/bin/env python3
"""Repair the macOS wallpaper store after Muro (the live-wallpaper app) was removed.

Every wallpaper choice that still references Muro's now-missing videos is
rewritten to a static Tokyo Night image. A backup of the store is kept next
to the original.
"""
import plistlib
import shutil
import subprocess
import sys

STORE = "/Users/greyson/Library/Application Support/com.apple.wallpaper/Store/Index.plist"
IMAGE = "file:///Users/greyson/Pictures/tokyo-space-lock.png"
DEAD_PROVIDER = "com.mrrockysl.muro.wallpaper-extension"
IMAGE_PROVIDER = "com.apple.wallpaper.choice.image"


def image_config():
    return plistlib.dumps({"type": "imageFile", "url": {"relative": IMAGE}})


def walk(node):
    """Yield every wallpaper choice dict (a dict with a Provider key)."""
    if isinstance(node, dict):
        if "Provider" in node and "Content" not in node:
            yield node
        for value in node.values():
            yield from walk(value)
    elif isinstance(node, list):
        for value in node:
            yield from walk(value)


def main():
    with open(STORE, "rb") as f:
        store = plistlib.load(f)

    changed = 0
    for choice in walk(store):
        if choice.get("Provider") == DEAD_PROVIDER:
            choice["Provider"] = IMAGE_PROVIDER
            choice["Configuration"] = image_config()
            choice["Files"] = []
            changed += 1

    if not changed:
        print("nothing to repair")
        return 0

    shutil.copy2(STORE, STORE + ".pre-repair")
    tmp = STORE + ".tmp"
    with open(tmp, "wb") as f:
        plistlib.dump(store, f)

    if subprocess.run(["plutil", "-lint", tmp], capture_output=True).returncode != 0:
        print("repaired plist failed lint; leaving the original in place", file=sys.stderr)
        return 1

    shutil.move(tmp, STORE)
    subprocess.run(["killall", "WallpaperAgent"], capture_output=True)
    print(f"repaired {changed} wallpaper entries")
    return 0


if __name__ == "__main__":
    sys.exit(main())
