local work_dir = os.getenv("HOME") .. "/Projects"

local function basename(path)
    return (path:gsub("/+$", ""):match("([^/]+)$"))
end

local function project_dirs()
    local result, err = rex.exec(
        { "find", work_dir, "-mindepth", "1", "-maxdepth", "1", "-type", "d" },
        { timeout = 10 }
    )
    if result == nil or not result.ok then
        error(err or (result and result.stderr) or "find failed", 0)
    end

    local dirs = {}
    for line in (result.stdout or ""):gmatch("[^\n]+") do
        dirs[#dirs + 1] = line
    end
    table.sort(dirs, function(a, b)
        return a:lower() < b:lower()
    end)
    return dirs
end

local function session_info(current_id)
    local list, err = rex.call("session.list")
    if list == nil then
        error(err, 0)
    end

    local by_label = {}
    local current_label
    for _, session in ipairs(list.sessions or {}) do
        if session.label then
            by_label[session.label] = session.session_id
        end
        if session.session_id == current_id then
            current_label = session.label
        end
    end
    return by_label, current_label
end

local function show_session(ctx, session_id)
    if ctx.origin == "key" or ctx.origin == "palette" then
        rex.client.queue("session.select", { session_id = session_id })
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
        host = r and r.ok and (r.stdout or ""):gsub("%s+$", "") or nil
    end
    if host and host ~= "" then
        local local_clients = {}
        for _, client in ipairs(clients) do
            if client.info and client.info.label == host then
                local_clients[#local_clients + 1] = client
            end
        end
        if #local_clients > 0 then
            clients = local_clients
        end
    end

    local last_err
    local shown = false
    for _, client in ipairs(clients) do
        local _, err = rex.call("client.perform", {
            client_id = client.client_id,
            action = "session.select",
            args = { session_id = session_id },
            origin = ctx.origin,
        })
        if err == nil then
            shown = true
        else
            last_err = err
        end
    end
    if not shown then
        error(last_err or "no Rex app could show the session", 0)
    end
end

rex.action({
    name = "sessionizer",
    title = "Project Sessionizer",
    description = "Pick a ~/Projects directory and switch to its Rex session.",
    category = "Session",
    run = function(ctx)
        local by_label, current = session_info(ctx.session_id)
        local items = {}

        for _, path in ipairs(project_dirs()) do
            local name = basename(path)
            items[#items + 1] = {
                id = path,
                title = name,
                icon = "folder",
                detail = (name == current and "current") or (by_label[name] and "open") or nil,
            }
        end

        local rank = { current = 1, open = 2 }
        table.sort(items, function(a, b)
            local a_rank = rank[a.detail] or 3
            local b_rank = rank[b.detail] or 3
            if a_rank ~= b_rank then
                return a_rank < b_rank
            end
            return a.title:lower() < b.title:lower()
        end)

        local answer, why, detail = rex.ui.pick({
            title = "Project",
            placeholder = #items > 0 and "Pick a project" or "No projects in ~/Projects",
            items = items,
        })
        if answer == nil then
            if why == "cancelled" or why == "timeout" then
                return { cancelled = true }
            end
            error(detail or why or "pick failed", 0)
        end

        local name = basename(answer)
        local session_id = by_label[name]
        if not session_id then
            local created, err = rex.call("session.create", {
                label = name,
                initial_windows = {
                    {
                        window_label = "terminal",
                        layout = rex.layout.block({
                            flavor = "com.superlogical.terminal.shell",
                            options = { cwd = answer },
                        }),
                    },
                },
            })
            if created == nil then
                error(err, 0)
            end
            session_id = created.session_id
        end

        show_session(ctx, session_id)
        return { session_id = session_id, path = answer }
    end,
})
