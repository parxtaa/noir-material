#!/usr/bin/env bash
# Saves the current desktop once, so noir-undo can always return to it.
set -euo pipefail
ND="$HOME/.local/share/noir-desktop"; BK="$ND/backup"
[ -f "$BK/paths.txt" ] && { echo "Backup already exists: $BK"; exit 0; }
mkdir -p "$BK/files"; : > "$BK/absent.txt"
printf '%s\n' kdeglobals kdedefaults plasmarc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc kwinrc kwinrulesrc \
  kcminputrc kscreenlockerrc ksplashrc darklyrc breezerc dolphinrc konsolerc gtk-3.0 gtk-4.0 gtkrc gtkrc-2.0 xsettingsd kitty vlc fontconfig \
  Code/User/settings.json | sed 's|^|.config/|' > "$BK/paths.new"; echo .gtkrc-2.0 >> "$BK/paths.new"
while read -r p; do
  if [ -e "$HOME/$p" ]; then (cd "$HOME" && cp -a --parents "$p" "$BK/files/"); else echo "$p" >> "$BK/absent.txt"; fi
done < "$BK/paths.new"
dconf dump /org/gnome/desktop/interface/ > "$BK/gnome-interface.dconf" || true
mv "$BK/paths.new" "$BK/paths.txt"   # last, so a half-made backup never counts
echo "Saved to $BK"
