#!/usr/bin/env bash
# Makes everything that depends on this computer or on a download: icons, Plasma theme, colors, VS Code extension.
set -euo pipefail
cd "$(dirname "$0")/.."; . lib/common.sh
YAMIS=7f963ebde1005816085b9c9d1b5c9817b0a43616
[ -d "$DARKLY_DIR" ] || { echo "Darkly's Plasma theme is missing ($DARKLY_DIR)."; exit 1; }
[ -d /usr/share/icons/breeze-dark ] || { echo "The Breeze icons are missing."; exit 1; }
mkdir -p build; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
python3 -I lib/theme.py "$DARKLY_DIR" "$T/theme" "$T/NoirMaterial.colors"
python3 -I lib/apps.py vsix "$T/noir-material.vsix"
if [ "$(cat build/icons.version 2>/dev/null)" != "$YAMIS" ] || [ ! -f build/icons/index.theme ] || [ "${1:-}" = --icons ]; then
  echo "  Downloading the YAMIS icon set..."
  U="https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set/get/$YAMIS.tar.gz"
  get() { curl -fsSL --connect-timeout 15 --max-time 180 --retry 2 -o "$T/yamis.tar.gz" "$@" "$U"; }
  get || get -4 || { echo "The icon download failed. Check your connection and run this again."; exit 1; }   # some networks have broken IPv6
  mkdir "$T/src"; tar -xzf "$T/yamis.tar.gz" -C "$T/src" --strip-components=1 --no-same-owner
  for n in brave-origin com.brave.Origin; do [ -e "$T/src/apps/scalable/$n.svg" ] || cp "$T/src/apps/scalable/brave.svg" "$T/src/apps/scalable/$n.svg"; done
  python3 -I lib/icons.py "$T/src" "$T/icons"; python3 -I lib/symbols.py build assets/symbols "$T/icons"
  cp assets/extra-icons/*.svg "$T/icons/apps/scalable/"
  rm -rf build/icons; mv "$T/icons" build/icons; echo "$YAMIS" > build/icons.version
fi
rm -rf build/theme; mv "$T/theme" build/theme; mv "$T/NoirMaterial.colors" "$T/noir-material.vsix" build/
