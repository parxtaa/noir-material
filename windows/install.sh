#!/bin/bash
# Turns the Noir window style on. "install.sh remove" goes back to plain Darkly.
# Only copying one file into the system folder needs your password.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
built=${XDG_DATA_HOME:-$HOME/.local/share}/noir-desktop/windows/local.noir.windows.so
dest=/usr/lib64/qt6/plugins/org.kde.kdecoration3
# --notify also makes KDE redraw the button pictures that Brave and GTK apps use
use() { # LIBRARY THEME
    kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key library "$1"
    kwriteconfig6 --notify --file kwinrc --group org.kde.kdecoration2 --key theme "$2"
    qdbus-qt6 org.kde.KWin /KWin reconfigure >/dev/null
}
if [ "${1:-}" = remove ]; then
    use org.kde.darkly Darkly
    sleep 1
    sudo rm -f "$dest/local.noir.windows.so"
    echo "Back to Darkly's own buttons."
    exit
fi
[ -d "$dest" ] || { echo "This needs Fedora with Plasma 6 ($dest is missing)."; exit 1; }
[ -f "$built" ] || "$here/build.sh"
# a new file each time, so a running KWin never sees a half written one
sudo install -m 755 "$built" "$dest/.noir-new"
sudo mv -f "$dest/.noir-new" "$dest/local.noir.windows.so"
if command -v restorecon >/dev/null; then sudo restorecon "$dest/local.noir.windows.so"; fi
use local.noir.windows "Noir Material"
echo "Done. Your windows have the round buttons now."
