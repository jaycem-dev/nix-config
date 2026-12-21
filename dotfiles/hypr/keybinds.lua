local utils = require("utils")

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

hl.bind(mod .. "space", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind(mod .. "p", hl.dsp.exec_cmd("noctalia msg panel-toggle session"))
hl.bind(mod2 .. "b", hl.dsp.exec_cmd("noctalia msg bar-toggle"))
hl.bind(mod .. "i", hl.dsp.exec_cmd("noctalia msg notification-invoke-latest"))
hl.bind(mod2 .. "s", hl.dsp.exec_cmd("noctalia msg screenshot-annotate"))

-- Nix alternatives for the Noctalia launcher, notification, and screenshot keys.
-- hl.bind(mod .. "space", hl.dsp.exec_cmd("qs -c custom ipc call launcher toggle"))
-- hl.bind(
--     mod .. "i",
--     hl.dsp.exec_cmd("qs -c custom ipc call notifications activate"),
--     { desc = "Activate last notification" }
-- )
-- hl.bind(
--     mod2 .. "s",
--     hl.dsp.exec_cmd([[sh -c 'grim -g "$(slurp)" - | wl-copy']]),
--     { desc = "Screenshot region to clipboard" }
-- )
hl.bind(
    mod .. "d",
    hl.dsp.exec_cmd("qs -c custom ipc call notifications dismiss"),
    { desc = "Dismiss last notification" }
)
-- Hex voice dictation (GlobalShortcuts portal)
hl.bind(mod2 .. "d", hl.dsp.global("anomaly.hex:dictation"), { desc = "Hex dictation" })
hl.bind(mod2 .. "q", hl.dsp.exec_cmd("hyprshutdown"))

hl.bind(mod2 .. "g", utils.spawn_or_focus("steam"))
hl.bind(mod .. "b", utils.spawn_or_focus("brave-origin"))
hl.bind(mod .. "w", utils.spawn_or_focus("zapfast"))
hl.bind(mod2 .. "m", utils.spawn_or_focus_webapp("mail.proton.me"))

-- hl.bind(mod .. "t", utils.spawn_or_focus("herdr-app"))

hl.bind(
    mod .. "e",
    utils.spawn_or_focus({
        cmd = [[emacsclient -c -n -F '((title . "main"))']],
        class = "emacs",
        initial_title = "main",
    })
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
    hl.bind(mod .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod2 .. i, hl.dsp.window.move({ workspace = i }))
end

-- scratchpads (auto-spawned by rules.lua)
hl.bind(mod .. "s", hl.dsp.workspace.toggle_special("scratch"))
hl.bind(mod .. "m", hl.dsp.workspace.toggle_special("music"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("noctalia msg media next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("noctalia msg media previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("noctalia msg media toggle"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("noctalia msg mic-mute"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), { locked = true, repeating = true })
hl.bind(
    "SHIFT + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("noctalia msg brightness-up 20"),
    { locked = true, repeating = true }
)
hl.bind(
    "SHIFT + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("noctalia msg brightness-down 20"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessUp",
    hl.dsp.exec_cmd("noctalia msg brightness-up 1"),
    { locked = true, repeating = true }
)
hl.bind(
    "CTRL + XF86MonBrightnessDown",
    hl.dsp.exec_cmd("noctalia msg brightness-down 1"),
    { locked = true, repeating = true }
)

-- Nix alternatives for the Noctalia multimedia keys.
-- hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
-- hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
-- hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("volume-osd up"), { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("volume-osd down"), { locked = true, repeating = true })
-- hl.bind(
--     "XF86AudioMute",
--     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && volume-osd"),
--     { locked = true, repeating = true }
-- )
-- hl.bind(
--     "XF86AudioMicMute",
--     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
--     { locked = true, repeating = true }
-- )
-- hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightness-osd up"), { locked = true, repeating = true })
-- hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightness-osd down"), { locked = true, repeating = true })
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
