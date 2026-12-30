#!/usr/bin/env bash
# Enable the multilib repository in pacman.conf
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
CONF="${PACMAN_CONF:-/etc/pacman.conf}"

if grep -qE '^[[:space:]]*\[multilib\]' "$CONF"; then
    info "multilib already enabled"
else
    backup_system_file "$CONF"
    if grep -qE '^#[[:space:]]*\[multilib\]' "$CONF"; then
        # Uncomment the header and the Include line that belongs to it
        run sudo sed -i '/^#[[:space:]]*\[multilib\]/,/^#[[:space:]]*Include/ s/^#[[:space:]]*//' "$CONF"
    else
        info "Appending [multilib] section"
        if [[ $DRY_RUN != 1 ]]; then
            printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a "$CONF" >/dev/null
        fi
    fi
    info "multilib enabled"
fi
run sudo pacman -Syu
