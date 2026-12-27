# Shared by the scripts: finds tools whose names or places differ between distros.
export PATH="$PATH:/usr/lib64/qt6/bin:/usr/lib/qt6/bin"
QDBUS="$(command -v qdbus-qt6 || command -v qdbus6 || true)"
CHANGEICONS=""; for _p in /usr/libexec /usr/lib /usr/lib/*/libexec /usr/lib64/libexec; do if [ -x "$_p/plasma-changeicons" ]; then CHANGEICONS="$_p/plasma-changeicons"; break; fi; done
DARKLY_DIR="${DARKLY_DIR:-/usr/share/plasma/desktoptheme/darkly}"
kw() { kwriteconfig6 "$@"; }
sh_js() { "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
wait_shell() { local _; for _ in $(seq 80); do if sh_js 'print(desktops().length > 0 && desktops()[0].id > 0 ? "up" : "")' 2>/dev/null | grep -q up; then sleep 1.5; return 0; fi; sleep .25; done; echo "The desktop did not come back in time."; return 1; }
mirror() { mkdir -p "$2"; rsync -a --delete "$1/" "$2/"; }
