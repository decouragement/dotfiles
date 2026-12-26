local mainMod = "SUPER"
local terminal = "kitty"
local browser = "/opt/zen-browser-bin/zen-bin"
local notes = "obsidian"
local wallpaper = "awww-daemon"
local messanger = "/usr/bin/Telegram"
local de = "/usr/bin/code"
local gamelauncher = "steam"
local vpn = "happ"
local cursor = "hyprctl setcursor Moga-Black 24"
local timer = "python3 ~/.config/waybar/scripts/timer.py"

-- Autostart

hl.on("hyprland.start", function()
    -- System
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; waybar")
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; " .. cursor)
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; " .. wallpaper)
    hl.exec_cmd("unset HL_INITIAL_WORKSPACE_TOKEN; mako")
    hl.exec_cmd("l1p0-menus --daemon")
    hl.exec_cmd("easyeffects --gapplication-service")

    -- Wait for system tray
    local waitTray = "for i in $(seq 1 30); do " ..
        "busctl --user get-property org.kde.StatusNotifierWatcher " ..
        "/StatusNotifierWatcher org.kde.StatusNotifierWatcher " ..
        "IsStatusNotifierHostRegistered 2>/dev/null | " ..
        "grep -q true && break; sleep 1; done; "

    -- Background services
    hl.exec_cmd(waitTray .. "/usr/bin/tg-ws-proxy-tray-linux")

    -- Workspace 1
    hl.exec_cmd(browser, { workspace = "1 silent" })

    -- Workspace 2
    hl.exec_cmd(de .. " --new-window")
    hl.exec_cmd(notes, { workspace = "2 silent" })

    -- Workspace 3
    hl.exec_cmd(waitTray .. "~/.local/bin/soundcloud-rpc", {
        workspace = "3 silent"
    })

    -- Workspace 4
    hl.exec_cmd("sleep 5; " .. messanger, {
        workspace = "4 silent"
    })

    -- Workspace 5
    hl.exec_cmd(vpn, {
        workspace = "5 silent"
    })
end)

-- Applications

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(terminal .. " -e yazi"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(messanger))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("/usr/sbin/wofi"))
hl.bind(mainMod .. " + O", hl.dsp.window.float())
hl.bind(mainMod .. " + P", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("~/.local/bin/soundcloud-toggle"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("/usr/bin/vesktop"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("/usr/bin/tg-ws-proxy-tray-linux"))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.exec_cmd("obs"))
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd(notes))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(de))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(gamelauncher))
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd(vpn))

-- Screenshots

hl.bind(mainMod .. " + CONTROL + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim - | wl-copy'"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy'"))

-- Workspaces

for workspace = 1, 10 do
    local key = tostring(workspace % 10)

    hl.bind(mainMod .. " + " .. key, function()
        hl.dispatch(hl.dsp.focus({
            workspace = workspace
        }))
    end)

    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({
            workspace = workspace
        }))
    end)
end

-- Mouse

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true
})

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    mouse = true
})

-- Timer

hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd(timer .. " start 10"))
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd(timer .. " toggle"))
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd(timer .. " reset"))
