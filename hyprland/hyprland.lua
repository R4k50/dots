hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 5,
    bezier = "default",
    style = "slidefadevert 100%",
})

hl.bind("SUPER + SUPER_L",
    hl.dsp.exec_cmd("pkill -x fuzzel || fuzzel"),
    { release = true }
)

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))

hl.bind("SUPER + Q", hl.dsp.window.close())

hl.bind("SUPER + D", hl.dsp.workspace.toggle_special("discord"))

hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("spotify"))

hl.config({
	general = {
		layout = "dwindle",
	},
	dwindle = {
		force_split = 0,
		smart_split = true,
		use_active_for_splits = false,
	},
	input = {
		kb_layout = "pl",
		follow_mouse = 0,
	},
    decoration = {
        rounding = 12,
        rounding_power = 2.0,
        blur = {
            enabled = true,
            special = true,
            size = 8,
            passes = 2,
        },
    },
})

hl.bind("SUPER + W", hl.dsp.exec_cmd(
    "for b in zen-browser google-chrome-stable; do command -v $b >/dev/null && exec $b; done"
))

hl.window_rule({
    match = {
        class = "^(discord|Discord)$",
    },
    workspace = "special:discord",
})

hl.window_rule({
    match = {
        class = "^(spotify|Spotify)$",
    },
    workspace = "special:spotify",
})

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.bind("SUPER + F", hl.dsp.window.fullscreen({
    mode = "fullscreen",
    action = "toggle",
}))

hl.workspace_rule({
    workspace = "1",
    monitor = "DP-1",
    default = true,
})

hl.workspace_rule({
    workspace = "s[true]",
    gaps_out = 60,
})

hl.monitor({
    output = "DP-1",
    mode = "preferred",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = "HDMI-A-1",
    mode = "preferred",
    position = "auto-left",
    scale = 1,
})

hl.on("hyprland.start", function()
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    hl.exec_cmd("qs")
    hl.exec_cmd("discord")
    hl.exec_cmd("spotify-launcher")
end)

-- Full-screen screenshot to clipboard
hl.bind("Ctrl+Print", hl.dsp.exec_cmd(
    "grim - | wl-copy"
))

-- Region screenshot to clipboard
hl.bind("Super+Shift+S", hl.dsp.exec_cmd(
    'grim -g "$(slurp)" - | wl-copy'
))

-- hl.on("hyprland.start", function()
--     hl.exec_cmd("hyprpaper")
-- end)

-- Packages:
-- sudo pacman -S adw-gtk-theme qt5ct qt6ct kvantum breeze-icons

hl.on("hyprland.start", function()
    -- GTK4 / libadwaita apps
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    -- GTK3 apps
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'")
end)

-- Qt apps (set the dark theme itself in qt5ct / qt6ct)
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")