#!/usr/bin/env bash
# The desktop. Usage: desktop.sh [--no-layout]. NOIR_WALLPAPER: a picture. NOIR_PLACE: ["City",lat,lon] for the weather.
set -euo pipefail
cd "$(dirname "$0")/.."; . lib/common.sh; DATA="$HOME/.local/share"; ND="$DATA/noir-desktop"
[ -f "$ND/backup/paths.txt" ] || { echo "Run lib/backup.sh first"; exit 1; }
WALL="${NOIR_WALLPAPER:-$ND/noir-4k.png}"
mirror assets/fonts "$DATA/fonts/noir"; fc-cache -f "$DATA/fonts/noir"
mirror build/icons "$DATA/icons/NoirMaterial"; mirror build/theme "$DATA/plasma/desktoptheme/noir"
mkdir -p "$DATA/color-schemes"; cp build/NoirMaterial.colors "$DATA/color-schemes/"; cp assets/noir-4k.png "$ND/"
for e in noir_scale noir_squash; do mirror "effects/$e" "$DATA/kwin/effects/$e"; done
for w in widgets/*/; do n="$(basename "$w")"; mirror "$w" "$DATA/plasma/plasmoids/local.noir.$n"; cp shared/* "$DATA/plasma/plasmoids/local.noir.$n/contents/ui/"; done
plasma-apply-colorscheme NoirMaterial; { [ -z "$CHANGEICONS" ] || "$CHANGEICONS" NoirMaterial || true; }
kw --notify --file kdeglobals --group Icons --key Theme NoirMaterial
F='-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
for k in font menuFont toolBarFont; do kw --notify --file kdeglobals --group General --key $k "Google Sans Flex Rounded,10.5,$F"; done
kw --notify --file kdeglobals --group General --key smallestReadableFont "Google Sans Flex Rounded,9,$F"
kw --notify --file kdeglobals --group General --key fixed "JetBrains Mono,10,$F"
kw --notify --file kdeglobals --group WM --key activeFont "Google Sans Flex Rounded,10.5,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"
kw --notify --file kdeglobals --group KDE --key widgetStyle Darkly
plasma-apply-desktoptheme noir
D=(--file kwinrc --group org.kde.kdecoration2)
kw "${D[@]}" --key library org.kde.darkly; kw "${D[@]}" --key theme Darkly; kw "${D[@]}" --key BorderSize None; kw "${D[@]}" --key BorderSizeAuto --type bool false
kw "${D[@]}" --key ButtonsOnLeft ""; kw "${D[@]}" --key ButtonsOnRight IAX
C=(--file darklyrc --group Common); W=(--file darklyrc --group Windeco)
kw "${C[@]}" --key CornerRadius 24; kw "${C[@]}" --key OutlineEnabled --type bool false; kw "${C[@]}" --key ShadowSize ShadowLarge
kw "${C[@]}" --key FloatingTitlebar --type bool false; kw "${W[@]}" --key FloatingTitlebar --type bool false
kw "${W[@]}" --key ButtonSize ButtonLarge; kw "${W[@]}" --key TitleAlignment AlignCenterFullWidth; kw "${W[@]}" --key DrawTitleBarSeparator --type bool false
# motion: solid windows, no blur, no wobble
P=(--file kwinrc --group Plugins)
for e in scale squash blur wobblywindows translucency magiclamp floatingTitlebar; do kw "${P[@]}" --key ${e}Enabled --type bool false; done
for e in noir_scale noir_squash; do kw "${P[@]}" --key ${e}Enabled --type bool true; done
"$QDBUS" org.kde.KWin /KWin reconfigure || true
fx() { "$QDBUS" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2" >/dev/null || true; }
for e in scale squash blur wobblywindows floatingTitlebar noir_scale noir_squash; do fx unloadEffect $e; done
for e in noir_scale noir_squash; do fx loadEffect $e; done
kw --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$WALL"
systemctl --user restart plasma-plasmashell; wait_shell
if [ "${1:-}" != --no-layout ]; then
  # keep the weather city that is set now, unless a new one was given
  PLACE="${NOIR_PLACE:-$(sh_js "$(cat lib/place.js)" | grep '^\[' || echo null)}"
  L=""; add() { local d; for d in "$@"; do for p in "$DATA" /usr/local/share /usr/share /var/lib/flatpak/exports/share "$DATA/flatpak/exports/share"; do if [ -f "$p/applications/$d.desktop" ]; then L="$L\"applications:$d.desktop\","; return; fi; done; done; }
  add org.kde.dolphin; add brave-origin com.brave.Origin brave-browser com.brave.Browser; add org.mozilla.firefox firefox; add kitty org.kde.konsole
  add code com.microsoft.VSCode com.visualstudio.code; add org.telegram.desktop; add vlc org.videolan.VLC; add systemsettings
  sh_js "$(sed "s|@LAUNCHERS@|[${L%,}]|" lib/panels.js)"; sleep 1.5; sh_js "var place = $PLACE; $(cat lib/desktop.js)"
fi
plasma-apply-wallpaperimage "$WALL"
