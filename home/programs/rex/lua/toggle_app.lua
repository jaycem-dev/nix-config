local function terminal_cwd(window, block_id)
    if not window then
        return
    end

    block_id = block_id or window.focused_block_id
    for _, layer in ipairs(window.layers or {}) do
        for _, block in ipairs(layer.blocks or {}) do
            if block.block_id == block_id and block.creator_name == "com.superlogical.terminal" then
                local proc = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id }) or {}
                return (proc.foreground and proc.foreground.cwd) or (proc.child and proc.child.cwd)
            end
        end
    end
end

-- Full project path stored as the label of the first block in the
-- sessionizer terminal window (SESSIONIZER_TERMINAL_WINDOW, set in
-- init.lua). If that window/block or its path label is not found
-- (sessions sessionizer did not create), fall back to cwd.
local function root_candidate(view, cwd)
    local wanted = SESSIONIZER_TERMINAL_WINDOW
    for _, window in ipairs(view.windows or {}) do
        if wanted and window.label == wanted then
            local layer = window.layers and window.layers[1]
            local block = layer and layer.blocks and layer.blocks[1]
            local label = block and block.label
            if label and label:sub(1, 1) == "/" then
                return label
            end
            return cwd
        end
    end
    return cwd
end

-- Devenv project root for candidate (marker label, or cwd when
-- no marker was found), or nil if it has no devenv.nix.
local function devenv_root(candidate)
    if not candidate or candidate == "" then
        return nil
    end

    local file = io.open(candidate .. "/devenv.nix", "r")
    if not file then
        return nil
    end
    file:close()
    return candidate
end

local function checked(result, err)
    if err then
        error(err, 0)
    end
    return result
end

local function toggle_app(ctx, args)
    local session_id = ctx.session_id
    local app = args.app
    if not session_id then
        error("toggle_app requires a session context", 0)
    end

    local view = checked(rex.session.view({ session_id = session_id }))
    local active_window
    for _, window in ipairs(view.windows or {}) do
        if window.label == app then
            checked(rex.session.focus_window({ session_id = session_id, window_id = window.window_id }))
            return true
        end
        if window.window_id == view.active_window_id then
            active_window = window
        end
    end

    local cwd = terminal_cwd(active_window, ctx.block_id)
    local candidate = root_candidate(view, cwd)
    local devenv_project_root = devenv_root(candidate)
    local command = { app }
    if devenv_project_root then
        command = { "devenv", "shell", "--no-tui", "--", app }
    end

    local window = checked(rex.session.new_window({
        session_id = session_id,
        window_label = app,
        layout = rex.layout.block({
            flavor = "com.superlogical.terminal.shell",
            options = { command = command, cwd = candidate },
        }),
    }))
    return { window_id = window.window_id }
end

rex.action({
    name = "toggle_app",
    title = "Toggle App",
    description = "Focus a tab titled after the app, or open it in a new tab at the current directory.",
    args = { app = "string" },
    run = toggle_app,
})
