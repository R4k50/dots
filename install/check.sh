#!/usr/bin/env bash
# Read-only health check: changes nothing, needs no sudo.
# Exit code 1 if anything FAILED.
set -uo pipefail

INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$INSTALL_DIR")"
CONFIG="$HOME/.config"
PACMAN_CONF="${PACMAN_CONF:-/etc/pacman.conf}"
MKINITCPIO_CONF="${MKINITCPIO_CONF:-/etc/mkinitcpio.conf}"
GREETD_CONF="${GREETD_CONF:-/etc/greetd/config.toml}"
fails=0 warns=0

section() { printf '\n\e[1m%s\e[0m\n' "$*"; }
ok()   { printf '  \e[32m ok \e[0m %s\n' "$*"; }
bad()  { printf '  \e[31mFAIL\e[0m %s\n' "$*"; fails=$((fails + 1)); }
note() { printf '  \e[33mwarn\e[0m %s\n' "$*"; warns=$((warns + 1)); }
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$1"; }
installed() { pacman -Qq "$1" &>/dev/null; }

check_pkgs() {  # check_pkgs <label> <package...>
    local label="$1" p missing=()
    shift
    for p in "$@"; do installed "$p" || missing+=("$p"); done
    if (( ${#missing[@]} )); then bad "$label, missing: ${missing[*]}"
    else ok "$label ($# installed)"; fi
}

check_unit() {  # check_unit system|user <unit>
    local opt=()
    [[ $1 == user ]] && opt=(--user)
    if systemctl "${opt[@]}" is-enabled --quiet "$2" 2>/dev/null; then ok "$2 enabled"
    else bad "$2 not enabled ($1)"; fi
    if systemctl "${opt[@]}" is-failed --quiet "$2" 2>/dev/null; then bad "$2 is in failed state"; fi
}

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
command -v pacman >/dev/null || { echo "pacman not found: this is not Arch." >&2; exit 1; }

section "System"
if grep -qE '^[[:space:]]*\[multilib\]' "$PACMAN_CONF"; then ok "multilib enabled"
else bad "multilib disabled"; fi
if installed linux-zen; then ok "linux-zen installed"; else note "linux-zen kernel not installed"; fi

section "Packages"
check_pkgs "base tools" base-devel git
if command -v yay >/dev/null; then ok "yay available"; else bad "yay missing"; fi
for list in packages audio-packages bluetooth-packages aur-packages fonts; do
    mapfile -t pkgs < <(read_list "$INSTALL_DIR/$list.txt")
    if (( ${#pkgs[@]} )); then check_pkgs "$list.txt" "${pkgs[@]}"; fi
done
check_pkgs "login screen" greetd greetd-tuigreet
check_pkgs "chat and music" discord spotify-launcher

section "Services"
check_unit system greetd.service
check_unit system bluetooth.service
check_unit user pipewire.service
check_unit user pipewire-pulse.service
check_unit user wireplumber.service
if installed hyprpolkitagent; then
    systemctl --user is-enabled --quiet hyprpolkitagent.service 2>/dev/null &&
        ok "hyprpolkitagent.service enabled" ||
        note "hyprpolkitagent not enabled: systemctl --user enable hyprpolkitagent.service"
else
    note "hyprpolkitagent not installed: no graphical password prompts"
fi
systemctl is-enabled --quiet NetworkManager.service 2>/dev/null ||
    note "NetworkManager not enabled (fine if you use something else)"

section "Login screen"
if [[ ! -r $GREETD_CONF ]]; then bad "cannot read $GREETD_CONF"
elif grep -qE "^command *=.*tuigreet.*uwsm start hyprland\.desktop" "$GREETD_CONF"; then ok "greetd starts Hyprland via uwsm"
else bad "greetd command is not the tuigreet + uwsm one"; fi
[[ -f /usr/share/wayland-sessions/hyprland.desktop ]] && ok "hyprland.desktop present" || bad "hyprland.desktop missing"

section "Config files"
check_config() {  # check_config <repo path> <live path>
    local src="$1" dst="$2"
    if [[ ! -e $dst ]]; then bad "$dst missing or broken link"
    elif [[ $(readlink -f -- "$dst") == $(readlink -f -- "$src") ]]; then ok "$dst linked to repo"
    elif diff -rq -- "$src" "$dst" &>/dev/null; then ok "$dst is an identical copy"
    else note "$dst differs from the repo"; fi
}
has_files() { [[ -d $1 && -n $(find "$1" -mindepth 1 ! -name .gitkeep -print -quit) ]]; }
for pair in kitty:kitty fish:fish hyprland:hypr quickshell:quickshell; do
    src="$REPO_DIR/${pair%:*}"
    if has_files "$src"; then check_config "$src" "$CONFIG/${pair#*:}"
    else note "repo folder ${pair%:*}/ is empty, not checked"; fi
done
if has_files "$REPO_DIR/starship"; then
    shopt -s nullglob dotglob
    for f in "$REPO_DIR"/starship/*; do
        [[ ${f##*/} == .gitkeep ]] || check_config "$f" "$CONFIG/${f##*/}"
    done
    shopt -u nullglob dotglob
else
    note "repo folder starship/ is empty, not checked"
fi

if [[ -d $CONFIG/hypr ]]; then
    for word in cliphist hyprpaper; do
        grep -rqs -- "$word" "$CONFIG/hypr" || note "$word not mentioned in your Hyprland config (autostart?)"
    done
    if command -v Hyprland >/dev/null; then
        if Hyprland --verify-config &>/dev/null; then ok "Hyprland config verifies"
        else note "check your config: Hyprland --verify-config"; fi
    fi
fi

section "NVIDIA"
gpu=0
for dev in /sys/bus/pci/devices/*; do
    [[ -r $dev/vendor && $(<"$dev/vendor") == 0x10de && $(<"$dev/class") == 0x03* ]] && gpu=1
done
if (( gpu )); then
    # keep in sync with 35-nvidia.sh
    check_pkgs "driver packages" linux-zen-headers nvidia-open-dkms nvidia-utils lib32-nvidia-utils \
        libva-nvidia-driver libva-utils xdg-desktop-portal-hyprland hyprpolkitagent qt5-wayland qt6-wayland
    modules=" $(sed -nE 's/^MODULES=\(([^)]*)\).*/\1/p' "$MKINITCPIO_CONF") "
    for m in nvidia nvidia_modeset nvidia_uvm nvidia_drm; do
        [[ $modules == *" $m "* ]] || bad "$m missing from MODULES in mkinitcpio.conf"
    done
    if [[ -d /sys/module/nvidia_drm ]]; then ok "nvidia_drm loaded"
    else bad "nvidia_drm not loaded (rebooted? check: dkms status)"; fi
else
    ok "no NVIDIA GPU, skipped"
fi

printf '\n%d failed, %d warnings\n' "$fails" "$warns"
(( fails == 0 ))
