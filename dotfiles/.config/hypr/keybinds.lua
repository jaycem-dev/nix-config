local utils = require("utils")

local mod = "SUPER+"
local mod2 = mod .. "ALT+"
local mod3 = mod .. "CTRL+"

hl.bind(mod .. "F", hl.dsp.window.fullscreen())
hl.bind(mod .. "Q", hl.dsp.window.close())

hl.bind(mod .. "r", hl.dsp.submap("resize"), { desc = "Enter resize mode" })
hl.define_submap("resize", function()
    hl.bind("left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
    hl.bind("right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
    hl.bind("up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
    hl.bind("down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })
    hl.bind("Escape", hl.dsp.submap("reset"), { desc = "Exit resize mode" })
end)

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
hl.bind(mod2 .. "b", hl.dsp.exec_cmd("pkill -SIGUSR1 -x waybar"), { desc = "Toggle Waybar" })
hl.bind(mod .. "d", hl.dsp.exec_cmd("makoctl dismiss"), { desc = "Dismiss last notification" })
hl.bind(mod .. "i", hl.dsp.exec_cmd("makoctl invoke && makoctl dismiss"), { desc = "Activate last notification" })
-- Hex voice dictation (GlobalShortcuts portal)
hl.bind(mod2 .. "d", hl.dsp.global("anomaly.hex:dictation"), { desc = "Hex dictation" })
hl.bind(mod2 .. "q", hl.dsp.exec_cmd("hyprshutdown"))
hl.bind(
    mod2 .. "s",
    hl.dsp.exec_cmd([[sh -c 'region=$(slurp) && grim -g "$region" - | wl-copy --type image/png']]),
    { desc = "Screenshot region to clipboard" }
)

hl.bind(mod2 .. "g", utils.spawn_or_focus("steam"))
hl.bind(mod .. "b", utils.spawn_or_focus("brave-origin"))
hl.bind(mod .. "w", utils.spawn_or_focus("zapfast"))
hl.bind(mod2 .. "m", utils.spawn_or_focus_webapp("mail.proton.me"))

hl.bind(
    mod .. "e",
    utils.spawn_or_focus({
        cmd = [[emacsclient -c -n -F '((title . "main"))']],
        title = "main",
    })
)
hl.bind(
    mod .. "t",
    utils.spawn_or_focus({
        cmd = [[emacsclient -c -n -F '((title . "emacs-terminal"))' --eval '(ghostel)']],
        title = "emacs-terminal",
    }),
    { desc = "Open or focus Ghostel" }
)

for i = 1, 9 do
    hl.bind(mod .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod2 .. i, hl.dsp.window.move({ workspace = i }))
end

-- Music scratchpad (auto-spawned by rules.lua)
hl.bind(mod .. "m", hl.dsp.workspace.toggle_special("M"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and brightness
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 5%+"),
    { locked = true, repeating = true }
)
hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 5%-"),
    { locked = true, repeating = true }
)
hl.bind(
    "SHIFT + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 20%+"),
    { locked = true, repeating = true }
)
hl.bind(
    "SHIFT + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 20%-"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 1%+"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl --class=backlight --exponent=4 --min-value=2 set 1%-"),
    { locked = true, repeating = true }
)

hl.bind(
    mod .. "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -d kbd_backlight set +25%"),
    { desc = "Increase keyboard backlight", locked = true, repeating = true }
)
hl.bind(
    mod .. "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -d kbd_backlight set 25%-"),
    { desc = "Decrease keyboard backlight", locked = true, repeating = true }
)
