#!/usr/bin/env bash
# Noir Material for KDE Plasma 6. Run as your normal user, not root. Undo any time with: noir-undo
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"; . lib/common.sh
ND="$HOME/.local/share/noir-desktop"; CFG="$HOME/.config"
YES=0 LAYOUT=ask APPS=ask LOCK=ask LOGIN=ask PACKAGES=1 CITY="" WALL="" LOCKWALL=""

usage() { cat <<'U'
Usage: ./install.sh [options]
  --city NAME               city for the weather card (looked up with Open-Meteo)
  --wallpaper FILE          your own picture for the desktop (default: grey circles)
  --lock-wallpaper FILE     your own picture for the lock and login screens (default: same as the desktop)
  --layout / --no-layout    replace your panels with the top bar, dock and widgets
  --apps / --no-apps        theme kitty, VS Code, Firefox, Brave, VLC and Telegram, if installed
  --lock / --no-lock        lock screen with the large clock
  --login / --no-login      login screen (Plasma Login Manager only, needs your password)
  --no-packages             do not install any packages
  -y, --yes                 say yes to every question
  -h, --help                show this help
U
}
while [ $# -gt 0 ]; do case "$1" in
  --city) CITY="${2:?--city needs a name}"; shift;;
  --wallpaper) WALL="${2:?--wallpaper needs a file}"; shift;;
  --lock-wallpaper) LOCKWALL="${2:?--lock-wallpaper needs a file}"; shift;;
  --layout) LAYOUT=1;; --no-layout) LAYOUT=0;; --apps) APPS=1;; --no-apps) APPS=0;;
  --lock) LOCK=1;; --no-lock) LOCK=0;; --login) LOGIN=1;; --no-login) LOGIN=0;;
  --no-packages) PACKAGES=0;; -y|--yes) YES=1;; -h|--help) usage; exit 0;;
  *) echo "Unknown option: $1"; usage; exit 1;;
esac; shift; done

step() { printf '\n\033[1;34m●\033[0m \033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }
die() { echo "$*"; exit 1; }
ask() { local a; [ $YES = 1 ] && return 0; [ -t 0 ] || return 1; read -rp "  $1 [y/N] " a; [[ "$a" == [yY]* ]]; }
decide() { local -n ref=$1; if [ "$ref" = ask ]; then if ask "$2"; then ref=1; else ref=0; fi; fi; }
picture() { [ -f "$1" ] || die "Picture not found: $1"; readlink -f "$1"; }

# ---- checks, before anything is changed
[ "$(id -u)" != 0 ] || die "Run this as your normal user. It asks for your password when it needs it."
[[ "$(plasmashell --version 2>/dev/null || true)" == *" 6."* ]] || die "KDE Plasma 6 is required."
[ -n "$QDBUS" ] || die "qdbus for Qt 6 is missing (package qt6-qttools on Fedora, qt6-tools on Arch)."
sh_js 'print("up")' >/dev/null 2>&1 || die "Run this from inside your Plasma desktop session."
[ -z "$WALL" ] || WALL="$(picture "$WALL")"; [ -z "$LOCKWALL" ] || LOCKWALL="$(picture "$LOCKWALL")"

step "What would you like?"
decide LAYOUT "Replace your current panels with the top bar, dock and widgets?"
decide APPS "Theme your apps (kitty, VS Code, Firefox, Brave, VLC, Telegram)?"
decide LOCK "Theme the lock screen?"
decide LOGIN "Theme the login screen (needs your password)?"
if [ $LAYOUT = 1 ] && [ -z "$CITY" ] && [ $YES = 0 ] && [ -t 0 ]; then read -rp "  City for the weather card (blank to set it later): " CITY; fi

if [ $PACKAGES = 1 ]; then
  if command -v dnf >/dev/null; then
    NEED=(); for p in jetbrains-mono-fonts python3 curl tar rsync fontconfig breeze-icon-theme; do rpm -q "$p" >/dev/null 2>&1 || NEED+=("$p"); done
    if ! rpm -q darkly >/dev/null 2>&1; then
      if ! dnf -q repolist --enabled 2>/dev/null | grep -q '^terra '; then
        note "The Darkly window style comes from Terra, a third-party Fedora repo (terra.fyralabs.com)."
        # shellcheck disable=SC2016  # dnf expands $releasever itself
        if ask "Add the Terra repo?"; then sudo dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release; fi
      fi
      NEED+=(darkly)
    fi
    if [ ${#NEED[@]} -gt 0 ]; then step "Installing packages (needs your password)"; note "${NEED[*]}"; sudo dnf install -y --setopt=install_weak_deps=False "${NEED[@]}" || note "Some packages could not be installed."; fi
  else note "Packages are only installed for you on Fedora. See the README for what is needed."; fi
fi
MISS=(); for c in python3 curl tar rsync fc-cache kwriteconfig6 kreadconfig6 plasma-apply-colorscheme plasma-apply-desktoptheme plasma-apply-wallpaperimage; do command -v $c >/dev/null || MISS+=("$c"); done
[ -d "$DARKLY_DIR" ] || MISS+=("Darkly"); [ -d /usr/share/icons/breeze-dark ] || MISS+=("Breeze icons")
[ ${#MISS[@]} = 0 ] || die "Still missing: ${MISS[*]}. Nothing was changed on your desktop."

step "Building icons and theme"; bash lib/build.sh
if [ -n "$CITY" ]; then NOIR_PLACE="$(python3 -I lib/city.py "$CITY")" && export NOIR_PLACE || { unset NOIR_PLACE; note "Right-click the weather card to set the city."; }; fi

step "Backing up your settings"; bash lib/backup.sh
mkdir -p "$HOME/.local/bin"; install -m755 lib/noir-undo "$HOME/.local/bin/noir-undo"

step "Applying the desktop"; [ -z "$WALL" ] || export NOIR_WALLPAPER="$WALL"
if [ $LAYOUT = 1 ]; then bash lib/desktop.sh; else bash lib/desktop.sh --no-layout; fi

if [ $LOCK = 1 ]; then step "Lock screen"; bash lib/lock.sh "${LOCKWALL:-${WALL:-$ND/noir-4k.png}}"; fi

if [ $APPS = 1 ]; then
  step "Apps"; A=(telegram)
  for c in kitty firefox vlc; do ! command -v $c >/dev/null || A+=($c); done; ! command -v code >/dev/null || A+=(vscode)
  ! compgen -G "$CFG/BraveSoftware/*/Default/Preferences" >/dev/null || A+=(brave)
  bash lib/apps.sh "${A[@]}" || note "Some apps were skipped."
  note "Telegram on Android: send apps/telegram/Noir.attheme to your Saved Messages and tap it."
fi

if [ $LOGIN = 1 ]; then
  step "Login screen"
  if [ -d /var/lib/plasmalogin ]; then sudo "$PWD/login/install.sh" "${LOCKWALL:-${WALL:-$PWD/assets/noir-4k.png}}" || note "The login screen was not changed."; else note "Skipped: this needs Plasma Login Manager."; fi
fi

step "Done"
note "Log out and back in to finish applying the fonts."
note "To go back to your old desktop: ~/.local/bin/noir-undo"
