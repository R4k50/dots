#!/usr/bin/env bash
# NVIDIA open (DKMS) driver, early KMS modules, initramfs rebuild
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CONF="${MKINITCPIO_CONF:-/etc/mkinitcpio.conf}"
PACMAN_CONF="${PACMAN_CONF:-/etc/pacman.conf}"

found=0
for dev in /sys/bus/pci/devices/*; do
    [[ -r $dev/vendor && $(<"$dev/vendor") == 0x10de && $(<"$dev/class") == 0x03* ]] && found=1
done
if (( ! found )); then
    warn "No NVIDIA GPU detected."
    confirm "Install the NVIDIA driver anyway?" || exit 0
fi
warn "nvidia-open supports RTX / GTX 16xx and newer only (not GTX 10xx or older)."
confirm "Is your GPU supported?" || die "Cancelled"

if ! grep -qE '^[[:space:]]*\[multilib\]' "$PACMAN_CONF"; then
    [[ $DRY_RUN == 1 ]] || die "multilib is disabled: run the pacman step first"
fi
# DKMS needs headers for every installed kernel
if command -v pacman >/dev/null; then
    for k in linux linux-lts linux-hardened; do
        if pacman -Qq "$k" &>/dev/null && ! pacman -Qq "$k-headers" &>/dev/null; then
            warn "$k is installed without $k-headers: no NVIDIA module will be built for it."
        fi
    done
fi

# Check the config BEFORE installing anything, so we fail early
[[ $(grep -cE '^MODULES=\(.*\)[[:space:]]*(#.*)?$' "$CONF") == 1 ]] ||
    die "Expected one single-line MODULES=(...) in $CONF. Edit it by hand."

pac_install linux-zen-headers nvidia-open-dkms nvidia-utils lib32-nvidia-utils \
    libva-nvidia-driver libva-utils xdg-desktop-portal-hyprland hyprpolkitagent \
    qt5-wayland qt6-wayland

# Append only the missing modules; keep everything already there
line="$(grep -E '^MODULES=\(' "$CONF")"
inner="${line#*(}"; inner="${inner%%)*}"
read -ra mods <<< "$inner"
changed=0
for m in nvidia nvidia_modeset nvidia_uvm nvidia_drm; do
    if [[ " ${mods[*]} " != *" $m "* ]]; then mods+=("$m"); changed=1; fi
done

if (( changed )); then
    backup_system_file "$CONF"
    run sudo sed -i -E "s|^MODULES=\([^)]*\)|MODULES=(${mods[*]})|" "$CONF"
    info "MODULES=(${mods[*]})"
else
    info "NVIDIA modules already present"
fi

run sudo mkinitcpio -P
info "Reboot to load the new driver"
