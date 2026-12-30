#!/usr/bin/env bash
# Run only inside a disposable, uncredentialed Arch container.
set -euo pipefail
arch=$1
[[ $(uname -m) == "$arch" ]]
flags=(--noconfirm)
if [[ $arch == aarch64 ]]; then flags+=(--disable-sandbox-filesystem); fi
pacman -Syu "${flags[@]}" --needed git cmake clang rust boost fcitx5 fcitx5-qt libime libc++ \
  json-c curl openssl bubblewrap util-linux python python-fonttools python-pillow fontconfig \
  qt6-base qt6-svg qt6-webengine layer-shell-qt pipewire ffmpeg opencc wl-clipboard libnotify polkit
useradd -m builder
cd /home/builder
mkdir srcpkg binpkg
cp /recipe/* srcpkg/
cp /input/aur/{PKGBUILD,fcitx5-wetypex.install} /input/native/*.pkg.tar.zst binpkg/
chown -R builder:builder srcpkg binpkg
build() { runuser -u builder -- env CMAKE_BUILD_PARALLEL_LEVEL=2 "$@"; }
cd srcpkg
build makepkg --printsrcinfo > /out/SRCINFO
build makepkg --noconfirm --check
sourcepkg=$(build makepkg --packagelist)
name=fcitx5-wetypex-next
[[ $(pacman -Qp "$sourcepkg") == "$name $2" ]]
bsdtar -xOf "$sourcepkg" .PKGINFO > /tmp/pkginfo
grep -Fx "arch = $arch" /tmp/pkginfo
grep -Fx 'conflict = fcitx5-wetypex' /tmp/pkginfo
grep -Fx "conflict = $name-bin" /tmp/pkginfo
grep -Fx "provides = fcitx5-wetypex=${2%-*}" /tmp/pkginfo
cd "src/fcitx5-wetypex-${2%-*}"
build python3 -m unittest discover -s tools
for script in scripts/*.sh.in; do sh -n "$script"; done
for script in packaging/*.sh; do bash -n "$script"; done
cd /home/builder/binpkg
build makepkg --noconfirm
binpkg=$(build makepkg --packagelist)
check_install() {
  pacman -U "${flags[@]}" --ask 4 "$1"
  [[ $(pacman -Q "$2") == "$2 $3" ]]
  pacman -Qk "$2"
  pacman -T fcitx5-wetypex
  test -s "/usr/share/licenses/$2/LICENSE"
  grep -Fx 'PACKAGE_UPDATES = False' /usr/bin/fcitx5-wetypex-update
}
check_install "$sourcepkg" "$name" "$2"
check_install "$binpkg" "$name-bin" "$2"
check_install "$sourcepkg" "$name" "$2"
