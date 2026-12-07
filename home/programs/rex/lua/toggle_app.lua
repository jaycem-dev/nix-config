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

    local window = checked(rex.session.new_window({
        session_id = session_id,
        window_label = app,
        layout = rex.layout.block({
            flavor = "com.superlogical.terminal.shell",
            options = { command = { app }, cwd = terminal_cwd(active_window, ctx.block_id) },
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
