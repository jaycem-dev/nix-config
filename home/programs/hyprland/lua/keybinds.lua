local utils = require("lua.utils")

local mod = "SUPER+"
local mod2 = mod .. "SHIFT+"
local mod3 = mod .. "CTRL+"

hl.bind(mod2 .. "F", hl.dsp.window.fullscreen())
hl.bind(mod .. "Q", hl.dsp.window.close())
hl.bind(mod .. "F", hl.dsp.window.fullscreen({ mode = 1 }), { desc = "Fullscreen (maximize)" })

hl.bind(mod .. "r", hl.dsp.layout("mfact +0.05"))
hl.bind(mod2 .. "r", hl.dsp.layout("mfact -0.05"))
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
hl.bind(mod3 .. "left", hl.dsp.focus({ workspace = "-1" }))
hl.bind(mod3 .. "right", hl.dsp.focus({ workspace = "+1" }))

hl.bind(mod2 .. "g", hl.dsp.window.pin())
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

hl.bind(mod .. "space", hl.dsp.exec_cmd("qs -c custom ipc call launcher toggle"))
-- Hex voice dictation (GlobalShortcuts portal)
hl.bind(mod .. "d", hl.dsp.global("anomaly.hex:dictation"), { desc = "Hex dictation" })
hl.bind(mod2 .. "q", hl.dsp.exec_cmd("hyprshutdown"))
hl.bind(
    mod2 .. "s",
    hl.dsp.exec_cmd([[sh -c 'grim -g "$(slurp)" - | wl-copy']]),
    { desc = "Screenshot region to clipboard" }
)

hl.bind(mod .. "e", utils.spawn_or_focus_tui("yazi"))
hl.bind(mod2 .. "g", utils.spawn_or_focus("steam"))
hl.bind(mod .. "b", utils.spawn_or_focus("brave-origin"))
hl.bind(mod .. "w", utils.spawn_or_focus("zapfast"))
hl.bind(mod2 .. "m", utils.spawn_or_focus_webapp("mail.proton.me"))

-- hl.bind(mod .. "t", utils.spawn_or_focus("herdr-app"))

-- hl.bind(mod .. "t", utils.spawn_or_focus({ cmd = "rex-rune", class = "dev.shuv.rex-rune" }))

hl.bind(mod .. "k", hl.dsp.exec_cmd("kitty-sessions"))
hl.bind(mod .. "t", hl.dsp.exec_cmd("kitty-sessions --app terminal"))
hl.bind(mod .. "n", hl.dsp.exec_cmd("kitty-sessions --app nvim"))
hl.bind(mod .. "a", hl.dsp.exec_cmd("kitty-sessions --app opencode"))
hl.bind(mod .. "g", hl.dsp.exec_cmd("kitty-sessions --app lazygit"))
hl.bind(mod2 .. "a", hl.dsp.exec_cmd("kitty-sessions --app codex"))

for i = 1, 9 do
    hl.bind(mod .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod2 .. i, hl.dsp.window.move({ workspace = i }))
end

-- scratchpads (auto-spawned via on_created_empty in rules.lua)
hl.bind(mod .. "s", hl.dsp.workspace.toggle_special("scratch"))
hl.bind(mod .. "m", hl.dsp.workspace.toggle_special("music"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && qs -c custom ipc call volume show"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && qs -c custom ipc call volume show"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && qs -c custom ipc call volume show"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true }
)
-- Builtin screen backlight only for now
hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -c backlight -e4 -n2 set 5%+ && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -c backlight -e4 -n2 set 5%- && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
hl.bind(
    "SHIFT + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -c backlight set 20%+ && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
hl.bind(
    "SHIFT + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -c backlight set 20%- && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -c backlight set 1%+ && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -c backlight set 1%- && qs -c custom ipc call brightness show"),
    { locked = true, repeating = true }
)
