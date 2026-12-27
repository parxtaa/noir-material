#!/usr/bin/env bash
# Apps. Usage: apps.sh [kitty] [vscode] [firefox] [vlc] [telegram] [brave]
set -uo pipefail
cd "$(dirname "$0")/.."; ND="$HOME/.local/share/noir-desktop"; CFG="$HOME/.config"
mkdir -p "$ND/undo.d" "$ND/tools"; cp lib/firefox.py lib/brave.py "$ND/tools/"; cp lib/undo-apps.sh "$ND/undo.d/apps.sh"
for a in "$@"; do case $a in
  kitty) mkdir -p "$CFG/kitty"; touch "$CFG/kitty/kitty.conf"; cp apps/kitty/noir.conf "$CFG/kitty/"; grep -q '^include noir.conf' "$CFG/kitty/kitty.conf" || printf '\n\n# Noir Material (keep last)\ninclude noir.conf\n' >> "$CFG/kitty/kitty.conf"; pkill -USR1 -x kitty; echo "kitty done";;
  vscode) code --install-extension build/noir-material.vsix --force >/dev/null 2>&1 && python3 -I lib/apps.py vscode "$CFG/Code/User/settings.json" && echo "VS Code done";;
  firefox) python3 -I lib/firefox.py apply apps/firefox;;
  vlc) if pgrep -x vlc >/dev/null; then echo "VLC is open, skipped"; elif [ -f "$CFG/vlc/vlcrc" ]; then python3 -I lib/apps.py vlc "$CFG/vlc/vlcrc"; echo "VLC done"; fi;;
  telegram) cp apps/telegram/Noir.tdesktop-theme "$ND/"; echo "Telegram theme: $ND/Noir.tdesktop-theme";;
  brave) cp assets/brave-newtab.png "$ND/"
    for b in Brave-Origin Brave-Browser; do [ ! -f "$CFG/BraveSoftware/$b/Default/Preferences" ] || python3 -I lib/brave.py apply "$CFG/BraveSoftware/$b" "$ND/brave-previous${b#Brave-Origin}.json" "$ND/brave-newtab.png"; done;;
esac; done
