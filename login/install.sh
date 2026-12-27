#!/usr/bin/bash
# Noir Material for the login screen. Usage: sudo login/install.sh [PICTURE]. Undo: sudo noir-login-undo
set -eu
S="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"; R="${NOIR_ROOT:-}"
[ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo "Run this with sudo."; exit 1; }
PIC="$(readlink -f "${1:-$S/assets/noir-4k.png}")"
[ -f "$PIC" ] || { echo "Picture not found: ${1:-}. Nothing was changed."; exit 1; }
B=$R/var/lib/noir-login-backup; H=$R/var/lib/plasmalogin; C=$H/.config; U=$R/usr/local; E=$R/etc/plasmalogin.conf.d; M=$R/etc/plasmalogin.conf
[ -d "$H" ] || { echo "The login manager folder is missing, nothing was changed."; exit 1; }
for f in assets/noir-4k.png build/NoirMaterial.colors build/icons/index.theme build/theme/metadata.json assets/fonts login/config/kdeglobals login/wallpaper.conf; do [ -e "$S/$f" ] || { echo "Missing $f, nothing was changed."; exit 1; }; done
# 1. take the old Nothing theme off with its own undo command
if [ -e "$E/90-nothing.conf" ]; then
  if [ -n "$R" ]; then NOTHING_ROOT=$R bash "$U/sbin/nothing-login-undo"; else P=$(command -v nothing-login-undo || echo /usr/local/sbin/nothing-login-undo); "$P"; fi
fi
# 2. keep what was there
if [ ! -f "$B/done" ]; then mkdir -p "$B"; chmod 700 "$B"; for f in kdeglobals plasmarc; do [ ! -e "$C/$f" ] || cp -a "$C/$f" "$B/$f"; done; touch "$B/done"; fi
# 3. shared files
mkdir -p "$U/share/wallpapers" "$U/share/color-schemes" "$U/share/icons/NoirMaterial" "$U/share/plasma/desktoptheme/noir" "$U/share/fonts/noir" "$U/sbin"
install -m644 "$PIC" "$U/share/wallpapers/noir-desktop.png"
install -m644 "$S/build/NoirMaterial.colors" "$U/share/color-schemes/NoirMaterial.colors"
cp -r --no-preserve=all "$S/build/icons/." "$U/share/icons/NoirMaterial/"; cp -r --no-preserve=all "$S/build/theme/." "$U/share/plasma/desktoptheme/noir/"; cp -r --no-preserve=all "$S/assets/fonts/." "$U/share/fonts/noir/"
chmod -R u=rwX,go=rX "$U/share/icons/NoirMaterial" "$U/share/plasma" "$U/share/fonts/noir"
install -m755 "$S/login/undo.sh" "$U/sbin/noir-login-undo"
# 4. settings for the login screen's own account
if [ -z "$R" ]; then O=(-o plasmalogin -g plasmalogin); else O=(); fi
[ -d "$C" ] || install -d -m700 "${O[@]}" "$C"
for f in kdeglobals plasmarc; do install -m600 "${O[@]}" "$S/login/config/$f" "$C/$f"; done
# the wallpaper is only read from the main settings file, so it goes there between two marker lines
[ -e "$B/plasmalogin.conf" ] || [ ! -e "$M" ] || cp -a "$M" "$B/plasmalogin.conf"
[ -e "$M" ] || install -m644 /dev/null "$M"
sed -i '/^# BEGIN Noir Material$/,/^# END Noir Material$/d' "$M"
{ echo "# BEGIN Noir Material"; cat "$S/login/wallpaper.conf"; echo "# END Noir Material"; } >> "$M"
[ -n "$R" ] || { restorecon -RF "$C" "$U/share/icons/NoirMaterial" "$U/share/plasma" "$U/share/fonts/noir" "$U/share/wallpapers" "$U/share/color-schemes" "$U/sbin/noir-login-undo" "$M"; fc-cache -f "$U/share/fonts" || true
  bad=0; for f in "$C/kdeglobals" "$C/plasmarc" "$M" "$U/share/wallpapers/noir-desktop.png" "$U/share/icons/NoirMaterial/index.theme" "$U/share/plasma/desktoptheme/noir/metadata.json"; do runuser -u plasmalogin -- test -r "$f" || { echo "The login screen cannot read $f"; bad=1; }; done
  runuser -u plasmalogin -- fc-list | grep -q "Google Sans Flex Rounded" || { echo "The login screen cannot see the font"; bad=1; }
  [ $bad = 0 ] || { echo "Something is not readable, so the login screen is being put back."; "$U/sbin/noir-login-undo"; exit 1; }; }
echo "Login screen: Noir Material is installed. Undo any time with: sudo noir-login-undo"
