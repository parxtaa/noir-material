#!/bin/bash
# Builds the Noir window style: Darkly's window decoration with round buttons.
# Result: ~/.local/share/noir-desktop/windows/local.noir.windows.so
# Builds in a Fedora container (podman), so nothing gets installed on your system.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [ "${1:-}" = inside ]; then # second argument: the folder with the patched source
    cmake -S "$2" -B "$2/b" -G Ninja -DCMAKE_BUILD_TYPE=Release >/dev/null
    ninja -C "$2/b" -j"$(( ($(nproc) + 1) / 2 ))"
    exit
fi
out=${XDG_DATA_HOME:-$HOME/.local/share}/noir-desktop/windows
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
git clone -4 -q --depth 1 --branch v0.6.3 -c advice.detachedHead=false https://github.com/Bali10050/Darkly.git "$work/src"
git -C "$work/src" apply "$here/noir-buttons.patch"
cp "$here/CMakeLists.txt" "$here/build.sh" "$work/"
release=$(. /etc/os-release && echo "$VERSION_ID")
podman run --rm --network host -v "$work:/w:z" "registry.fedoraproject.org/fedora:$release" sh -ec '
    echo ip_resolve=4 >> /etc/dnf/dnf.conf
    dnf -y -q --setopt=install_weak_deps=False install cmake ninja-build gcc-c++ extra-cmake-modules kdecoration-devel \
        kf6-kcoreaddons-devel kf6-kcolorscheme-devel kf6-kconfig-devel kf6-kconfigwidgets-devel kf6-kguiaddons-devel kf6-ki18n-devel \
        kf6-kiconthemes-devel kf6-kwindowsystem-devel kf6-kcmutils-devel qt6-qtbase-devel qt6-qtdeclarative-devel
    bash /w/build.sh inside /w'
mkdir -p "$out"; cp "$work/b/local.noir.windows.so" "$out/"
echo "Built $out/local.noir.windows.so"
