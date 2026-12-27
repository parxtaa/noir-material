#!/usr/bin/bash
# Puts the login screen back as it was before Noir Material (without the Nothing theme).
set -eu
R="${NOIR_ROOT:-}"; B=$R/var/lib/noir-login-backup; C=$R/var/lib/plasmalogin/.config
[ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo "Run this with sudo."; exit 1; }
[ -f "$B/done" ] || { echo "No login backup found"; exit 1; }
sed -i '/^# BEGIN Noir Material$/,/^# END Noir Material$/d' "$R/etc/plasmalogin.conf"
for f in kdeglobals plasmarc; do if [ -e "$B/$f" ]; then cp -a "$B/$f" "$C/$f"; else rm -f "$C/$f"; fi; done
echo "Login screen restored."
