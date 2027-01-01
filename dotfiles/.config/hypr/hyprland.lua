hl.on("hyprland.start", function()
    hl.exec_cmd("udiskie -t")
    hl.exec_cmd("hex start")
    hl.exec_cmd("emacs --daemon")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(
        "systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE"
            .. " && systemctl --user start hypridle.service hyprpolkitagent.service"
    )
end)

hl.on("hyprland.shutdown", function()
    os.execute("systemctl --user stop hypridle.service")
end)

-- Speed up global and workspace animations
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "default" })

hl.monitor({ output = "eDP-1", mode = "preferred", scale = "1.67" })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@72" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Auto scroll on middle mouse button
hl.device({
    name = "my-mouse",
    scroll_method = "on_button_down",
    scroll_button = 274,
})

hl.config({
    animations = { enabled = false },
    ecosystem = { no_donation_nag = true },
    cursor = { inactive_timeout = 0.5, hide_on_key_press = true },

    input = {
        kb_layout = "us",
        kb_variant = "colemak_dh_iso",
        kb_options = "caps:escape",
        repeat_rate = 50,
        repeat_delay = 300,
        follow_mouse = 1,
        touchpad = {
            tap_to_click = false,
            natural_scroll = true,
            clickfinger_behavior = true,
        },
    },

    general = {
        gaps_out = 0,
        gaps_in = 0,
        border_size = 2,
        allow_tearing = false,
        layout = "master",
        no_focus_fallback = true,
        snap = { enabled = true, respect_gaps = true },
    },

    decoration = {
        inactive_opacity = 0.9,
        shadow = { enabled = false },
        blur = {
            enabled = true,
            xray = true,
            size = 10,
            passes = 1,
        },
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        focus_on_activate = true,
    },

    master = {
        -- new_status = "master",
        mfact = 0.5,
    },
})

hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

-- Some files read config values, so load them after the base config.
require("rules")
require("keybinds")
