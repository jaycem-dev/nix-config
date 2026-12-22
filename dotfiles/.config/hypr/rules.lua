local utils = require("utils")

-- pip
do
    local pip_width = 400
    local pip_height = math.floor(pip_width * 9 / 16 + 0.5)
    local gaps = hl.get_config("general:gaps_out")
    local bar_height = 25

    hl.window_rule({
        name = "Pip",
        match = { title = "Picture in picture" },
        float = true,
        pin = true,
        keep_aspect_ratio = true,
        no_initial_focus = true,
        border_size = 0,
        size = { pip_width, pip_height },
        move = {
            "monitor_w - window_w - " .. gaps.right,
            gaps.top .. " + " .. bar_height,
        },
    })
end

hl.window_rule({
    name = "fit-gtk-portal-dialogs",
    match = { class = "xdg-desktop-portal-gtk" },
    float = true,
    size = { "monitor_w * 0.55", "monitor_h * 0.85" },
    center = true,
})

hl.window_rule({
    name = "disable-focus-on-activate",
    match = { class = "rocketleague.exe" },
    focus_on_activate = false,
})

hl.window_rule({
    name = "fullscreen-border",
    match = { fullscreen = true },
    border_color = require("noctalia").colors.error,
})

-- workspace assignment
hl.window_rule({
    match = { class = "brave-origin|org.ladybird.Ladybird" },
    workspace = 1,
})
hl.window_rule({
    match = { class = "emacs", initial_title = "main" },
    workspace = 2,
})
hl.window_rule({
    match = { class = "kitty|herdr-app" },
    workspace = 3,
})
hl.window_rule({
    match = {
        class = "zapfast" .. "|" .. utils.webapp_class("mail.proton.me"),
    },
    workspace = 4,
})
hl.window_rule({
    match = { class = "steam|heroic" },
    workspace = 5,
})

-- Example window rules that are useful
hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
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

hl.workspace_rule({ workspace = "s[true]", gaps_out = 50 })

-- scratchpads https://wiki.hypr.land/configuring/code-snippets/#launching-programs-on-workspace-creation
local workspace_programs = {
    ["special:scratch"] = [[emacsclient -c -F '((title . "scratch"))' -e '(+ghostel-spawn "*ghostel-scratch*")']],
    ["special:music"] = utils.webapp_cmd("open.spotify.com"),
}
hl.on("workspace.created", function(ws)
    local workspace = ws.addressable_name
    local cmd = workspace_programs[workspace]
    if not ws.is_empty or not cmd then
        return
    end
    hl.exec_cmd(cmd, { workspace = workspace .. " silent" })
end)

-- hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0 })
-- hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, rounding = 0 })
-- hl.window_rule({ match = { float = false, workspace = "f[1]s[false]" }, border_size = 0 })
-- hl.window_rule({ match = { float = false, workspace = "f[1]s[false]" }, rounding = 0 })
