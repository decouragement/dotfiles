

local mainMod = "SUPER"
local terminal = "kitty"
local browser = "zen-browser"
local notes = "obsidian"
local wallpaper = "awww-daemon"
local cursor = "hyprctl setcursor Moga-Black 24"

hl.on("hyprland.start", function()
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; waybar")
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; kitty")
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; " .. cursor)
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; " .. wallpaper)
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; mako")
    hl.exec_cmd("easyeffects --gapplication-service")
    hl.exec_cmd("l1p0-menus --daemon")
end)

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(terminal .. " -e yazi"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("/usr/bin/Telegram"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("/usr/sbin/wofi"))
hl.bind(mainMod .. " + O", hl.dsp.window.float())
hl.bind(mainMod .. " + P", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(notes))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("/usr/bin/soundcloud-rpc"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("/usr/bin/vesktop"))
hl.bind("SUPER + CONTROL + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim - | wl-copy'"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy'"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("/usr/bin/tg-ws-proxy-tray-linux"))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.exec_cmd("obs"))
hl.bind(mainMod .. " +  K", hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("/usr/bin/code"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("steam"))

hl.bind(mainMod .. " + 1", function() hl.dispatch(hl.dsp.focus({ workspace = 1 })) end)
hl.bind(mainMod .. " + 2", function() hl.dispatch(hl.dsp.focus({ workspace = 2 })) end)
hl.bind(mainMod .. " + 3", function() hl.dispatch(hl.dsp.focus({ workspace = 3 })) end)
hl.bind(mainMod .. " + 4", function() hl.dispatch(hl.dsp.focus({ workspace = 4 })) end)
hl.bind(mainMod .. " + 5", function() hl.dispatch(hl.dsp.focus({ workspace = 5 })) end)
hl.bind(mainMod .. " + 6", function() hl.dispatch(hl.dsp.focus({ workspace = 6 })) end)
hl.bind(mainMod .. " + 7", function() hl.dispatch(hl.dsp.focus({ workspace = 7 })) end)
hl.bind(mainMod .. " + 8", function() hl.dispatch(hl.dsp.focus({ workspace = 8 })) end)
hl.bind(mainMod .. " + 9", function() hl.dispatch(hl.dsp.focus({ workspace = 9 })) end)
hl.bind(mainMod .. " + 0", function() hl.dispatch(hl.dsp.focus({ workspace = 10 })) end)

hl.bind(mainMod .. " + SHIFT + 1", function() hl.dispatch(hl.dsp.window.move({ workspace = 1 })) end)
hl.bind(mainMod .. " + SHIFT + 2", function() hl.dispatch(hl.dsp.window.move({ workspace = 2 })) end)
hl.bind(mainMod .. " + SHIFT + 3", function() hl.dispatch(hl.dsp.window.move({ workspace = 3 })) end)
hl.bind(mainMod .. " + SHIFT + 4", function() hl.dispatch(hl.dsp.window.move({ workspace = 4 })) end)
hl.bind(mainMod .. " + SHIFT + 5", function() hl.dispatch(hl.dsp.window.move({ workspace = 5 })) end)
hl.bind(mainMod .. " + SHIFT + 6", function() hl.dispatch(hl.dsp.window.move({ workspace = 6 })) end)
hl.bind(mainMod .. " + SHIFT + 7", function() hl.dispatch(hl.dsp.window.move({ workspace = 7 })) end)
hl.bind(mainMod .. " + SHIFT + 8", function() hl.dispatch(hl.dsp.window.move({ workspace = 8 })) end)
hl.bind(mainMod .. " + SHIFT + 9", function() hl.dispatch(hl.dsp.window.move({ workspace = 9 })) end)
hl.bind(mainMod .. " + SHIFT + 0", function() hl.dispatch(hl.dsp.window.move({ workspace = 10 })) end)

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })