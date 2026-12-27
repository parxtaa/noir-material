#!/usr/bin/env bash
# Lock screen: Noir wallpaper plugin with the large clock. Undone by noir-undo. Usage: lock.sh [PICTURE]
set -euo pipefail
cd "$(dirname "$0")/.."; D="$HOME/.local/share"; W="$D/plasma/wallpapers/local.noir.lock"
rm -rf "$W"; mkdir -p "$W" "$D/plasma/desktoptheme/noir" "$D/noir-desktop/undo.d"
cp -r lock/metadata.json lock/contents "$W/"; cp -r build/theme/. "$D/plasma/desktoptheme/noir/"
cp lock/undo.sh "$D/noir-desktop/undo.d/lock.sh"
k() { kwriteconfig6 --file kscreenlockerrc "$@"; }
k --group Greeter --key WallpaperPlugin local.noir.lock
k --group Greeter --group LnF --group General --key alwaysShowClock --type bool true
k --group Greeter --group LnF --group General --key hideClockWhenIdle --type bool true
k --group Greeter --group Wallpaper --group local.noir.lock --group General --key Image "file://${1:-$D/noir-desktop/noir-4k.png}"
echo "lock screen done"
