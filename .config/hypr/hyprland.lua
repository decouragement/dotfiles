require("bind")
require("animation")
require("env")
require("input")
require("looknfeel")

-- Render

hl.config({
    render = {
        cm_auto_hdr = 0,
    },
})

-- Monitors

hl.monitor({
    output = "eDP-1",
    scale = 1,
    disabled = 1,
})

hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@180",
    position = "0x0",
    scale = 1,
    bitdepth = 8,
    cm = "srgb",
    disabled = 0,
})

-- Window rules

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name = "yazi-floating",
    match = { class = "^(kitty)$" },
    float = true,
    size = "900 600",
})

hl.window_rule({
    name = "soundcloud",
    match = { class = "^soundcloud-rpc$" },
    float = true,
    size = "1254 728",
})

hl.window_rule({
    name = "easyeffects-floating",
    match = {
        class = "^com[.]github[.]wwmm[.]easyeffects$",
    },
    float = true,
    size = "1000 700",
    center = true,
    move = "900 540",
})

hl.window_rule({
    name = "pavucontrol-floating",
    match = {
        class = "^org[.]pulseaudio[.]pavucontrol$",
    },
    float = true,
    size = "700 500",
    center = true,
    move = "1300 50",
})

hl.window_rule({
    name = "disable-window-drag",
    match = { class = ".*" },
    no_xdg_drags = true,
})

hl.window_rule({
    name = "disable-titlebar-actions",
    match = { class = ".*" },
    suppress_event = "maximize",
    no_xdg_drags = true,
})

hl.window_rule({
    name = "happ",
    match = { class = "(?i).*happ.*" },
    float = true,
    size = "900 600",
    center = true,
})

hl.window_rule({
    name = "vscode-workspace",
    match = { initial_class = "(?i).*code.*" },
    workspace = "2 silent",
})
