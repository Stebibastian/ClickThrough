#!/bin/bash
# One-line install of the latest notarized ClickThrough release.
# Usage (public repo only):
#   curl -fsSL https://raw.githubusercontent.com/Stebibastian/ClickThrough/main/web-install.sh | bash
set -euo pipefail

URL="https://github.com/Stebibastian/ClickThrough/releases/latest/download/ClickThrough.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "→ Downloading latest version …"
curl -fsSL "$URL" -o "$TMP/ClickThrough.zip"

echo "→ Unpacking …"
ditto -x -k "$TMP/ClickThrough.zip" "$TMP"

echo "→ Installing to /Applications …"
pkill -x ClickThrough 2>/dev/null || true
sleep 1
rm -rf "/Applications/ClickThrough.app"
mv "$TMP/ClickThrough.app" "/Applications/ClickThrough.app"

echo "→ Launching …"
sleep 0.5
open "/Applications/ClickThrough.app" 2>/dev/null \
  || { sleep 2; open "/Applications/ClickThrough.app" 2>/dev/null; } \
  || { sleep 3; open "/Applications/ClickThrough.app"; }
echo "✓ Installed. On first launch, grant Accessibility - the app then relaunches itself."
