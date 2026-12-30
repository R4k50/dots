#!/usr/bin/env bash
# PipeWire audio: packages + user services
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mapfile -t pkgs < <(read_list "$INSTALL_DIR/audio-packages.txt")
pac_install "${pkgs[@]}"

# These are per-user services: --user and no sudo
run systemctl --user enable pipewire.service pipewire-pulse.service wireplumber.service
info "Audio services start on next login"
