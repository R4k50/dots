#!/usr/bin/env bash
# Usage: 20-aur-packages.sh [package...]   (no arguments = all of aur-packages.txt)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

pkgs=("$@")
(( ${#pkgs[@]} )) || mapfile -t pkgs < <(read_list "$INSTALL_DIR/aur-packages.txt")

if [[ $DRY_RUN != 1 ]]; then
    command -v yay >/dev/null || die "yay is missing: run the 'base-devel, git, yay' step first"
fi

run yay -S --needed "${pkgs[@]}"
