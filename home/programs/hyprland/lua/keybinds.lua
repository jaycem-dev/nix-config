local utils = require("lua.utils")

local mod = "SUPER+"
local mod2 = mod .. "SHIFT+"
local mod3 = mod .. "CTRL+"

hl.bind(mod2 .. "F", hl.dsp.window.fullscreen())
hl.bind(mod .. "Q", hl.dsp.window.close())
hl.bind(mod .. "F", hl.dsp.window.fullscreen({ mode = 1 }), { desc = "Fullscreen (maximize)" })

hl.bind(mod .. "r", hl.dsp.layout("mfact +0.05"), { desc = "Grow master area" })
hl.bind(mod2 .. "r", hl.dsp.layout("mfact -0.05"), { desc = "Shrink master area" })
hl.bind(mod .. "c", hl.dsp.layout("orientationnext"), { desc = "Cycle layout next" })
hl.bind(mod2 .. "c", hl.dsp.layout("orientationprev"), { desc = "Cycle layout prev" })
hl.bind(mod .. "comma", hl.dsp.layout("addmaster"), { desc = "Add master" })
hl.bind(mod .. "period", hl.dsp.layout("removemaster"), { desc = "Remove master" })

hl.bind(mod .. "left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. "right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. "up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. "down", hl.dsp.focus({ direction = "down" }))
hl.bind(mod2 .. "left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod2 .. "right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod2 .. "up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mod2 .. "down", hl.dsp.window.move({ direction = "down" }))
hl.bind(mod3 .. "left", hl.dsp.focus({ workspace = "-1" }), { desc = "Previous workspace" })
hl.bind(mod3 .. "right", hl.dsp.focus({ workspace = "+1" }), { desc = "Next workspace" })

hl.bind(mod3 .. "g", hl.dsp.window.pin())
hl.bind(mod2 .. "v", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. "v", function()
    local window = hl.get_active_window()
    if not window then
        return
    end
    hl.dispatch(hl.dsp.window.cycle_next({
        floating = not window.floating,
        tiled = window.floating,
    }))
end, { desc = "Switch focus between tiled and floating windows" })

hl.bind(mod .. "space", hl.dsp.exec_cmd("fuzzel"), { desc = "Open app launcher" })
hl.bind(mod .. "p", hl.dsp.exec_cmd("dmenu-power"), { desc = "Power menu" })
hl.bind(mod2 .. "b", hl.dsp.exec_cmd("pkill -SIGUSR1 -x waybar"), { desc = "Toggle Waybar" })
hl.bind(mod .. "d", hl.dsp.exec_cmd("makoctl dismiss"), { desc = "Dismiss last notification" })
hl.bind(mod .. "i", hl.dsp.exec_cmd("makoctl invoke && makoctl dismiss"), { desc = "Activate last notification" })
-- Hex voice dictation (GlobalShortcuts portal)
hl.bind(mod2 .. "d", hl.dsp.global("anomaly.hex:dictation"), { desc = "Hex dictation" })
hl.bind(mod2 .. "q", hl.dsp.exec_cmd("hyprshutdown"), { desc = "Open shutdown menu" })
hl.bind(mod3 .. "r", hl.dsp.reload_config(), { desc = "Reload Hyprland config" })
hl.bind(
    mod2 .. "s",
    hl.dsp.exec_cmd([[sh -c 'grim -g "$(slurp)" - | wl-copy']]),
    { desc = "Screenshot region to clipboard" }
)

hl.bind(mod2 .. "g", utils.spawn_or_focus("steam"), { desc = "Open or focus Steam" })
hl.bind(mod .. "b", utils.spawn_or_focus("brave-origin"), { desc = "Open or focus Brave" })
hl.bind(mod .. "w", utils.spawn_or_focus("zapfast"), { desc = "Open or focus Zapfast" })
hl.bind(mod2 .. "m", utils.spawn_or_focus_webapp("mail.proton.me"), { desc = "Open or focus Proton Mail" })

hl.bind(
    mod .. "e",
    utils.spawn_or_focus({
        cmd = [[emacsclient -c -n -F '((title . "main"))']],
        class = "emacs",
        initial_title = "main",
    }),
    { desc = "Open or focus Emacs" }
)
hl.bind(
    mod2 .. "e",
    hl.dsp.exec_cmd([[emacsclient -c -n -F '((title . "file-manager"))' -e '(dired "~/")']]),
    { desc = "Open Dired in a new Emacs window" }
)
hl.bind(
    mod .. "t",
    utils.spawn_or_focus({
        cmd = [[emacsclient -c -n -F '((title . "terminal"))' -e '(+ghostel-spawn "*ghostel-terminal*")']],
        class = "emacs",
        initial_title = "terminal",
    }),
    { desc = "Open or focus Ghostel" }
)

for i = 1, 9 do
    hl.bind(mod .. i, hl.dsp.focus({ workspace = i }), { desc = "Go to workspace " .. i })
    hl.bind(mod2 .. i, hl.dsp.window.move({ workspace = i }), { desc = "Move window to workspace " .. i })
end

-- scratchpads (auto-spawned by rules.lua)
hl.bind(mod .. "s", hl.dsp.workspace.toggle_special("scratch"), { desc = "Toggle scratchpad" })
hl.bind(mod .. "m", hl.dsp.workspace.toggle_special("music"), { desc = "Toggle music scratchpad" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("volume-osd up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("volume-osd down"), { locked = true, repeating = true })
hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && volume-osd"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightness-osd up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightness-osd down"), { locked = true, repeating = true })
