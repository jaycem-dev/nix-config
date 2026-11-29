rex.action{
    name = "toggle_app",
    title = "Toggle App",
    description = "Focus a tab titled after the app, or open it in a new tab at the current directory.",
    args = { app = "string" },
    run = function(ctx, args)
        local session_id = ctx.session_id
        if not session_id then
            local result, clients_err = rex.call("client.list", { kinds = { "app" } })
            if clients_err then error(clients_err, 0) end

            local app_client
            for _, client in ipairs(result.clients or {}) do
                if client.connection_state == "connected" then
                    if app_client then return true end
                    app_client = client
                end
            end

            local attached_sessions = app_client and app_client.session_ids or {}
            if #attached_sessions ~= 1 then return true end
            session_id = attached_sessions[1]

            local _, attach_err = rex.call("session.attach", { session_id = session_id })
            if attach_err then error(attach_err, 0) end
        end

        local view, err = rex.session.view{ session_id = session_id }
        if err then error(err, 0) end

        local app_name = args.app:match("([^/\\]+)$")
        for _, window in ipairs(view.windows or {}) do
            if window.label == app_name then
                local _, focus_err = rex.session.focus_window{
                    session_id = session_id,
                    window_id = window.window_id,
                }
                if focus_err then error(focus_err, 0) end
                return true
            end
        end

        local active_window
        for _, window in ipairs(view.windows or {}) do
            if window.window_id == view.active_window_id then
                active_window = window
                break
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
            local focused_processes, process_err = rex.block.call(
                "com.superlogical.terminal",
                "process",
                { session_id = session_id, block_id = focused_terminal.block_id }
            )
            if not process_err then
                cwd = focused_processes.foreground and focused_processes.foreground.cwd
                    or (focused_processes.child and focused_processes.child.cwd)
            end
        end

        local terminal_options = { command = { args.app } }
        if cwd then terminal_options.cwd = cwd end

        local window, window_err = rex.session.new_window{
            session_id = session_id,
            window_label = app_name,
            layout = rex.layout.block{
                flavor = "com.superlogical.terminal.shell",
                options = terminal_options,
            },
        }
        if window_err then error(window_err, 0) end
        return { window_id = window.window_id }
    end,
}
