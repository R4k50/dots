#!/usr/bin/env bash
# Menu / orchestrator. Usage: ./install.sh [--dry-run] [--copy] [--help]
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
    cat <<USAGE
Usage: install.sh [--dry-run] [--copy]
  --dry-run  show what would be done, change nothing
  --copy     copy configs into ~/.config instead of symlinking
USAGE
}
for arg in "$@"; do
    case $arg in
        --dry-run) export DRY_RUN=1; DRY_RUN=1 ;;
        --copy)    export LINK_MODE=copy ;;
        -h|--help) usage; exit 0 ;;
        *) usage; die "Unknown option: $arg" ;;
    esac
done
[[ -t 0 && -t 1 ]] || die "Run this in an interactive terminal"

# "label|script|argument" -- listed in the order they run
STEPS=(
    "pacman: enable multilib|00-pacman.sh|"
    "base-devel, git, yay|01-prereqs.sh|"
    "packages (hyprland, kitty, fish...)|10-packages.sh|"
    "audio (PipeWire)|15-audio.sh|"
    "bluetooth|16-bluetooth.sh|"
    "zen-browser|20-aur-packages.sh|zen-browser-bin"
    "google-chrome|20-aur-packages.sh|google-chrome"
    "vscodium|20-aur-packages.sh|vscodium-bin"
    "discord|21-discord.sh|"
    "spotify (spotify-launcher)|22-spotify.sh|"
    "fonts + fc-cache|25-fonts.sh|"
    "config files into ~/.config|30-dotfiles.sh|"
    "NVIDIA driver + mkinitcpio|35-nvidia.sh|"
    "login screen (greetd + tuigreet)|40-services.sh|"
)
n=${#STEPS[@]}
cur=0
sel=()
for ((i = 0; i < n; i++)); do sel[i]=0; done

restore() { printf '\e[?25h\e[?1049l'; }

draw() {
    printf '\e[H\e[2J'
    printf 'Hyprland installer%s\n\n' "$([[ $DRY_RUN == 1 ]] && echo ' (dry run)')"
    local i mark pointer
    for ((i = 0; i < n; i++)); do
        mark=' '; (( sel[i] )) && mark='x'
        pointer=' '; (( i == cur )) && pointer='>'
        printf '%s [%s] %s\n' "$pointer" "$mark" "${STEPS[i]%%|*}"
    done
    printf '\n↑/↓ move  space select  a all/none  enter run  q quit\n'
}

trap restore EXIT
trap 'exit 130' INT TERM
printf '\e[?1049h\e[?25l'

while true; do
    draw
    IFS= read -rsn1 key || exit 1
    if [[ $key == $'\e' ]]; then
        rest=''
        IFS= read -rsn2 -t 0.1 rest || true
        key+=$rest
    fi
    case $key in
        $'\e[A'|$'\eOA'|k) cur=$(( (cur - 1 + n) % n )) ;;
        $'\e[B'|$'\eOB'|j) cur=$(( (cur + 1) % n )) ;;
        ' ') sel[cur]=$(( 1 - sel[cur] )) ;;
        a)  all=0
            for v in "${sel[@]}"; do (( v )) || all=1; done
            for ((i = 0; i < n; i++)); do sel[i]=$all; done ;;
        q) exit 0 ;;
        '') break ;;
    esac
done
restore
trap - EXIT INT TERM

results=()
for ((i = 0; i < n; i++)); do
    (( sel[i] )) || continue
    IFS='|' read -r label script arg <<< "${STEPS[i]}"
    printf '\n'; info "=== $label ==="
    if bash "$INSTALL_DIR/$script" ${arg:+"$arg"}; then
        results+=("ok      $label")
    else
        results+=("FAILED  $label")
        warn "Step failed: $label"
        confirm "Continue with the remaining steps?" || break
    fi
done

(( ${#results[@]} )) || { info "Nothing selected"; exit 0; }
printf '\n'; info "Summary"
printf '   %s\n' "${results[@]}"
[[ "${results[*]}" != *FAILED* ]]
