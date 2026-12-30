#!/usr/bin/env bash
# Symlink configs into ~/.config. LINK_MODE=copy copies them instead.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CONFIG="$HOME/.config"
MODE="${LINK_MODE:-link}"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

[[ $REPO_DIR/ != "$CONFIG"/* ]] || die "Keep this repo outside ~/.config (e.g. ~/dotfiles)"

place() {  # place <source> <destination>
    local src="$1" dst="$2"
    if [[ -L $dst && $(readlink -f -- "$dst") == $(readlink -f -- "$src") ]]; then
        info "Already linked: $dst"
        return
    fi
    if [[ -e $dst || -L $dst ]]; then
        run mkdir -p "$BACKUP"
        run mv -- "$dst" "$BACKUP/"
        info "Backed up $dst -> $BACKUP/"
    fi
    if [[ $MODE == copy ]]; then
        run cp -a -- "$src" "$dst"
    else
        run ln -s -- "$src" "$dst"
    fi
    info "Installed $dst"
}

has_files() { [[ -d $1 && -n $(find "$1" -mindepth 1 ! -name .gitkeep -print -quit) ]]; }

run mkdir -p "$CONFIG"

# repo folder : folder name in ~/.config
for pair in kitty:kitty fish:fish hyprland:hypr quickshell:quickshell; do
    src="$REPO_DIR/${pair%:*}"
    # An empty folder must never replace a real config
    if has_files "$src"; then place "$src" "$CONFIG/${pair#*:}"
    else warn "Skipping ${pair%:*}: folder missing or empty"; fi
done

# starship: its files go directly into ~/.config
if has_files "$REPO_DIR/starship"; then
    shopt -s nullglob dotglob
    for f in "$REPO_DIR"/starship/*; do
        [[ ${f##*/} == .gitkeep ]] || place "$f" "$CONFIG/${f##*/}"
    done
else
    warn "Skipping starship: folder missing or empty"
fi
