#!/usr/bin/env bash
# Run by noir-undo. kitty, VLC and VS Code settings come back from the main backup.
ND="$HOME/.local/share/noir-desktop"; r=0
python3 -I "$ND/tools/firefox.py" undo - || r=1
for b in Brave-Origin Brave-Browser; do s="$ND/brave-previous${b#Brave-Origin}.json"; [ ! -f "$s" ] || python3 -I "$ND/tools/brave.py" undo "$HOME/.config/BraveSoftware/$b" "$s" || r=1; done
! command -v code >/dev/null || code --uninstall-extension local.noir-material >/dev/null 2>&1 || true
[ $r = 0 ] || echo "Close Firefox and Brave, then run noir-undo again to finish them."
exit $r
