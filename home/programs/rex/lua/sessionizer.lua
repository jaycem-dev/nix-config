local home = os.getenv("HOME")
local home_prefix = home .. "/"
local session_title_dir_length = 2
local search_dirs = {
    home .. "/Projects",
    home .. "/Documents",
}

local function session_label(path)
    local components = {}
    for component in path:gmatch("[^/]+") do
        components[#components + 1] = component
    end
    local first = math.max(1, #components - session_title_dir_length + 1)
    return table.concat(components, "/", first)
end

local rank = { current = 1, open = 2 }

local function project_items(by_label, current)
    local items = {}
    for _, root in ipairs(search_dirs) do
        local result = rex.exec({ "fd", "--type", "d", "--max-depth", "1", "--follow", ".", root }, { timeout = 5 })
        local paths = (result and result.ok and result.stdout) or ""
        for path in paths:gmatch("[^\n]+") do
            local label = session_label(path)
            items[#items + 1] = {
                id = path,
                title = path:match("([^/]+)/*$"),
                subtitle = path:sub(1, #home_prefix) == home_prefix and "~" .. path:sub(#home_prefix) or path,
                icon = "folder",
                detail = (label == current and "current") or (by_label[label] and "open"),
            }
        end
    end

    table.sort(items, function(a, b)
        local a_rank = rank[a.detail] or 3
        local b_rank = rank[b.detail] or 3
        if a_rank ~= b_rank then
            return a_rank < b_rank
        end
        return a.title:lower() < b.title:lower()
    end)
    return items
end

local function session_info(current_id)
    local list, err = rex.call("session.list")
    if list == nil then
        error(err, 0)
    end

    local by_label = {}
    local current_label
    local origin_exists = false
    for _, session in ipairs(list.sessions or {}) do
        if session.label then
            by_label[session.label] = session.session_id
        end
        if current_id ~= nil and session.session_id == current_id then
            current_label = session.label
            origin_exists = true
        end
    end
    return by_label, current_label, origin_exists
end

-- The picker does not need a focused session. When there is no origin,
-- select through whichever app clients this server has, preferring the one
-- that still hosts the origin session if there is one.
local function app_clients(origin_session_id)
    local listed, err = rex.call("client.list", { kinds = { "app" } })
    if listed == nil then
        return nil, err
    end

    local preferred, others = {}, {}
    for _, client in ipairs(listed.clients or {}) do
        if client.connection_state == "connected" then
            local attached = false
            if origin_session_id ~= nil then
                for _, id in ipairs(client.session_ids or {}) do
                    if id == origin_session_id then
                        attached = true
                        break
                    end
                end
            end
            if attached then
                preferred[#preferred + 1] = client
            else
                others[#others + 1] = client
            end
        end
    end
    for _, client in ipairs(others) do
        preferred[#preferred + 1] = client
    end
    return preferred
end

local function show_session(ctx, session_id, has_origin_session)
    local args = { session_id = session_id }

    -- A queued select resolves against the focused origin session, so it
    -- only works when that session still exists. Otherwise select through
    -- the app client directly, which also works with no session focused.
    if (ctx.origin == "key" or ctx.origin == "palette") and has_origin_session then
        rex.client.queue("session.select", args)
        return true
    end

    local clients, err = app_clients(ctx.session_id)
    if clients == nil then
        error(err, 0)
    end

    for _, client in ipairs(clients) do
        local _, perr = rex.call("client.perform", {
            client_id = client.client_id,
            session_id = session_id,
            action = "session.select",
            args = args,
            origin = ctx.origin,
        })
        if perr == nil then
            return true
        end
    end

    return false
end

local function create_session(name, path)
    local created, err = rex.call("session.create", {
        label = name,
        initial_windows = {
            {
                window_label = SESSIONIZER_TERMINAL_WINDOW,
                layout = rex.layout.block({
                    flavor = "com.superlogical.terminal.shell",
                    label = path,
                    options = { cwd = path },
                }),
            },
        },
    })
    if created == nil then
        error(err, 0)
    end
    return created.session_id
end

rex.action({
    name = "sessionizer",
    title = "Project Sessionizer",
    description = "Pick a project directory and switch to its Rex session.",
    category = "Session",
    run = function(ctx)
        local by_label, current, has_origin_session = session_info(ctx.session_id)
        local items = project_items(by_label, current)

        local answer, why, detail = rex.ui.pick({
            title = "Project",
            placeholder = #items > 0 and "Pick a project" or "No projects found",
            items = items,
        })
        if answer ~= nil then
            local label = session_label(answer)
            local session_id = by_label[label] or create_session(label, answer)
            show_session(ctx, session_id, has_origin_session)
            return { session_id = session_id, path = answer }
        end

        if why == "cancelled" or why == "timeout" then
            return { cancelled = true }
        end
        error(detail or why or "pick failed", 0)
    end,
})
