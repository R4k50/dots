#!/usr/bin/env bash
# Bluetooth: packages + system service
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mapfile -t pkgs < <(read_list "$INSTALL_DIR/bluetooth-packages.txt")
pac_install "${pkgs[@]}"

run sudo systemctl enable --now bluetooth.service
info "Bluetooth enabled"
