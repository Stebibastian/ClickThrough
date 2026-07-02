#!/bin/bash
# Ein Befehl: Signatur einrichten (lautlos) → bauen → nach /Applications → starten.
set -euo pipefail
cd "$(dirname "$0")"

./make-cert.sh || echo "  (certificate setup skipped - using existing or ad-hoc)"
./make-app.sh

DEST="/Applications/ClickThrough.app"

# Laufende Instanz beenden, sonst kann 'open' mit Fehler -600 scheitern.
pkill -x ClickThrough 2>/dev/null || true
sleep 1

echo "→ Installing to $DEST …"
rm -rf "$DEST"
cp -R "ClickThrough.app" "$DEST"

# Launch Services neu registrieren, damit Finder/Programme sofort den neuen Stand zeigen.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST" 2>/dev/null || true

echo "→ Launching …"
open "$DEST" 2>/dev/null || { sleep 2; open "$DEST"; }
echo "✓ Installed. Das Cursor-Icon erscheint in der Menüleiste."
echo "  Erster Start: Bedienungshilfen freigeben - die App startet sich dann selbst neu."
