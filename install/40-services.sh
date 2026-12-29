#!/usr/bin/env bash
# greetd + tuigreet login screen
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CONF="${GREETD_CONF:-/etc/greetd/config.toml}"

# hyprland and uwsm are needed, otherwise the login screen starts nothing
pac_install greetd greetd-tuigreet
if [[ $DRY_RUN != 1 ]]; then
    command -v uwsm >/dev/null && [[ -f /usr/share/wayland-sessions/hyprland.desktop || -n ${GREETD_CONF:-} ]] ||
        die "uwsm/hyprland missing: run the packages step first. greetd was not enabled."
fi

tmp="$(mktemp)"
trap 'rm -f -- "$tmp"' EXIT
cat > "$tmp" <<'TOML'
[terminal]
# The VT to run the greeter on.
vt = 1

[default_session]
command = "tuigreet --time --remember --cmd 'uwsm start hyprland.desktop'"
user = "greeter"
TOML

if [[ -f $CONF ]] && cmp -s "$tmp" "$CONF"; then
    info "greetd config already up to date"
else
    backup_system_file "$CONF"
    run sudo install -Dm644 "$tmp" "$CONF"
fi

dm=/etc/systemd/system/display-manager.service
if [[ -L $dm ]]; then
    current="$(basename "$(readlink "$dm")")"
    if [[ $current != greetd.service ]]; then
        confirm "Disable current login manager $current?" || die "greetd not enabled"
        run sudo systemctl disable "$current"
    fi
fi
# Enable only; starting it now would kill the running session
run sudo systemctl enable greetd.service
info "greetd starts on next boot"
