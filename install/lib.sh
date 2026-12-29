#!/usr/bin/env bash
# Shared helpers. Sourced by every step script.
set -Eeuo pipefail

INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$INSTALL_DIR")"
DRY_RUN="${DRY_RUN:-0}"

info() { printf '\e[1;34m::\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m!!\e[0m %s\n' "$*" >&2; }
die()  { printf '\e[1;31mxx\e[0m %s\n' "$*" >&2; exit 1; }

trap 'warn "Failed at ${BASH_SOURCE[0]##*/}:$LINENO: $BASH_COMMAND"' ERR

[[ $EUID -ne 0 ]] || die "Run as your normal user, not root. sudo is used where needed."

# Every command that changes the system goes through this, so --dry-run works.
run() {
    if [[ $DRY_RUN == 1 ]]; then printf '   [dry-run] %s\n' "$*"; else "$@"; fi
}

confirm() {  # default answer is No
    [[ $DRY_RUN == 1 ]] && return 0
    local reply
    read -rp "$1 [y/N] " reply
    [[ $reply == [yY] ]]
}

backup_system_file() {
    [[ -f $1 ]] || return 0
    run sudo cp -a -- "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"
}

# Print package names from a list file, skipping comments and blank lines
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$1"; }

# Full upgrade + install. Arch does not support partial upgrades.
pac_install() { run sudo pacman -Syu --needed "$@"; }
