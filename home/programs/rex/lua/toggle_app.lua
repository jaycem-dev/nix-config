rex.action({
    name = "toggle_app",
    title = "Toggle App",
    description = "Focus a tab titled after the app, or open it in a new tab at the current directory.",
    args = { app = "string" },
    run = function(ctx, args)
        local session_id = ctx.session_id
        if not session_id then
            error("toggle_app requires a session context", 0)
        end

        local view, err = rex.session.view({ session_id = session_id })
        if err then
            error(err, 0)
        end

        local active_window
        for _, window in ipairs(view.windows or {}) do
            if window.window_id == view.active_window_id then
                active_window = window
            end
            if window.label == args.app then
                local _, focus_err = rex.session.focus_window({
                    session_id = session_id,
                    window_id = window.window_id,
                })
                if focus_err then
                    error(focus_err, 0)
                end
                return true
            end
        end

        local focused_block_id = ctx.block_id or (active_window and active_window.focused_block_id)
        local focused_terminal
        for _, layer in ipairs(active_window and active_window.layers or {}) do
            for _, block in ipairs(layer.blocks or {}) do
                if block.block_id == focused_block_id and block.creator_name == "com.superlogical.terminal" then
                    focused_terminal = block
                end
            end
        end

        local cwd
        if focused_terminal then
            local proc = rex.block.call("com.superlogical.terminal", "process", {
                block_id = focused_terminal.block_id,
            })
            if proc then
                cwd = (proc.foreground and proc.foreground.cwd) or (proc.child and proc.child.cwd)
            end
        end

        local window, window_err = rex.session.new_window({
            session_id = session_id,
            window_label = args.app,
            layout = rex.layout.block({
                flavor = "com.superlogical.terminal.shell",
                options = { command = { args.app }, cwd = cwd },
            }),
        })
        if window_err then
            error(window_err, 0)
        end
        return { window_id = window.window_id }
    end,
})
