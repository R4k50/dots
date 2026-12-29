hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

hl.bind("SUPER + SUPER_L",
    hl.dsp.exec_cmd("pkill -x fuzzel || fuzzel"),
    { release = true }
)

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))

hl.bind("SUPER + Q", hl.dsp.window.close())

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
})

hl.bind("SUPER + W", hl.dsp.exec_cmd(
    "for b in zen-browser google-chrome-stable; do command -v $b >/dev/null && exec $b; done"
))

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