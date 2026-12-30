#!/usr/bin/env bash
# base-devel, git and the yay AUR helper
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

pac_install base-devel git

if command -v yay >/dev/null; then
    info "yay already installed"
    exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

run git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
if [[ $DRY_RUN != 1 ]]; then
    # The AUR is user-submitted: look before you build
    cat "$tmp/yay-bin/PKGBUILD"
    confirm "Build and install this PKGBUILD?" || die "yay installation cancelled"
    # -s deps, -i install, -r remove build deps, -c clean work files
    (cd "$tmp/yay-bin" && makepkg -sirc)
else
    run makepkg -sirc
fi
