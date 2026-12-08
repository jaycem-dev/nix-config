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
        if session.session_id == current_id then
            current_label = session.label
            origin_exists = true
        end
    end
    return by_label, current_label, origin_exists
end

local function show_session(ctx, session_id, has_origin_session)
    local args = { session_id = session_id }

    -- Locally queued select is what actually switches the client's
    -- workspace, but it needs a focused, still-existing origin
    -- session to resolve against. Without one it fails lookup
    -- client-side; perform below is then a silent no-op at worst.
    if (ctx.origin == "key" or ctx.origin == "palette") and has_origin_session then
        rex.client.queue("session.select", args)
        return
    end

    local apps = rex.call("client.list", { kinds = { "app" }, session_id = ctx.session_id })
    if apps == nil or #(apps.clients or {}) == 0 then
        apps = rex.call("client.list", { kinds = { "app" } })
    end

    local clients = apps and apps.clients or {}
    local host = os.getenv("HOSTNAME")
    if not host or host == "" then
        local r = rex.exec({ "hostname" })
        host = r and r.ok and r.stdout:gsub("%s+$", "")
    end
    if host and host ~= "" then
        local local_clients = {}
        for _, client in ipairs(clients) do
            if client.info and client.info.label == host then
                local_clients[#local_clients + 1] = client
            end
        end
        clients = (#local_clients > 0 and local_clients) or clients
    end

    for _, client in ipairs(clients) do
        local _, err = rex.call("client.perform", {
            client_id = client.client_id,
            session_id = session_id,
            action = "session.select",
            args = args,
            origin = ctx.origin,
        })
        if err == nil then
            return
        end
    end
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
