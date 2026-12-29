#!/usr/bin/env bash
# Copy the live configs from ~/.config INTO this repo, replacing the repo versions.
# Usage: ./overwrite.sh [--dry-run]
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG="$HOME/.config"
BACKUP="$HOME/.dotfiles-backup/repo-$(date +%Y%m%d-%H%M%S)-$$"
DRY=0

case ${1:-} in
    "") ;;
    --dry-run) DRY=1 ;;
    *) echo "Usage: $0 [--dry-run]" >&2; exit 1 ;;
esac
[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }

tmp=""
trap '[[ -z $tmp ]] || rm -rf -- "$tmp"' EXIT

copy() {  # copy <path in ~/.config> <path in repo>
    local src="$CONFIG/$1" dst="$REPO/$2"

    if [[ ! -e $src ]]; then echo "skip  $src (not found)"; return; fi
    # Linked by the installer: both names are the same files already
    if [[ -e $dst && $(readlink -f -- "$src") == "$(readlink -f -- "$dst")" ]]; then
        echo "skip  $1 (already linked to the repo)"; return
    fi
    if [[ -d $src && -z $(ls -A -- "$src/") ]]; then echo "skip  $src (empty)"; return; fi
    if [[ -e $dst ]] && diff -rq -x .gitkeep -- "$src" "$dst" &>/dev/null; then
        echo "same  $1"; return
    fi
    if (( DRY )); then echo "would copy  $src -> $dst"; return; fi

    # Copy to a temp place first, so a failed copy never leaves the repo half written
    tmp="$(mktemp -d "$REPO/.overwrite.XXXXXX")"
    if [[ -d $src ]]; then
        mkdir "$tmp/new"
        cp -a -- "$src/." "$tmp/new/"
    else
        cp -L -- "$src" "$tmp/new"
    fi

    mkdir -p "$(dirname "$dst")"
    if [[ -e $dst || -L $dst ]]; then
        mkdir -p "$BACKUP/$(dirname "$2")"
        mv -- "$dst" "$BACKUP/$2"
    fi
    mv -- "$tmp/new" "$dst"
    rm -rf -- "$tmp"; tmp=""
    echo "copied  $1 -> $2"
}

copy kitty         kitty
copy fish          fish
copy hypr          hyprland
copy quickshell    quickshell
copy starship.toml starship/starship.toml

if [[ -d $BACKUP ]]; then echo "Previous repo versions saved in $BACKUP"; fi
