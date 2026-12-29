#!/usr/bin/env bash
# Install everything listed in packages.txt
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mapfile -t pkgs < <(read_list "$INSTALL_DIR/packages.txt")
(( ${#pkgs[@]} )) || die "packages.txt is empty"

if command -v pacman >/dev/null && ! pacman -Qq linux-zen &>/dev/null; then
    warn "linux-zen kernel is not installed; linux-zen-headers alone is not a bootable kernel."
fi

pac_install "${pkgs[@]}"
