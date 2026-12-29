#!/usr/bin/env bash
# Font packages from fonts.txt + font files from ../fonts, then rebuild the cache
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mapfile -t pkgs < <(read_list "$INSTALL_DIR/fonts.txt")
if (( ${#pkgs[@]} )); then pac_install "${pkgs[@]}"; fi

dest="$HOME/.local/share/fonts/dotfiles"
count=0
if [[ -d $REPO_DIR/fonts ]]; then
    while IFS= read -r -d '' font; do
        run mkdir -p "$dest"
        run cp -- "$font" "$dest/"
        count=$((count + 1))
    done < <(find "$REPO_DIR/fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' \) -print0)
fi
info "Font files copied: $count"
if (( ${#pkgs[@]} == 0 && count == 0 )); then
    warn "No fonts configured: add names to install/fonts.txt or files to fonts/"
fi

if [[ $DRY_RUN == 1 ]] || command -v fc-cache >/dev/null; then
    run fc-cache -fv
else
    warn "fc-cache not found (install the packages step first)"
fi
