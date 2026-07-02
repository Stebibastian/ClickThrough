#!/bin/bash
# Entfernt ClickThrough vollständig: App, Voreinstellungen, Bedienungshilfen-Eintrag
# (TCC), lokalen Signier-Schlüsselbund und Build-Artefakte.
set -euo pipefail
cd "$(dirname "$0")"

BUNDLE_ID="com.realview.clickthrough"
SIGN_KC="$HOME/Library/Keychains/clickthrough-signing.keychain-db"

echo "→ Beende laufende Instanz …"
pkill -x ClickThrough 2>/dev/null || true
sleep 1

echo "→ Entferne App …"
rm -rf "/Applications/ClickThrough.app"
rm -rf "ClickThrough.app" .build

echo "→ Entferne Voreinstellungen …"
defaults delete "$BUNDLE_ID" 2>/dev/null || true
rm -f "$HOME/Library/Preferences/$BUNDLE_ID.plist" 2>/dev/null || true

echo "→ Entferne Bedienungshilfen-Eintrag (TCC) …"
tccutil reset Accessibility "$BUNDLE_ID" 2>/dev/null || true

echo "→ Entferne lokalen Signier-Schlüsselbund …"
if [ -f "$SIGN_KC" ]; then
    security delete-keychain "$SIGN_KC" 2>/dev/null || true
fi

echo "✓ ClickThrough wurde entfernt."
