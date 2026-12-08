# Sessionizer: picker now works with no session focused

## TL;DR

The custom project picker (`sessionizer`) assumed a session was always
focused. When nothing was selected — e.g. on Rex Rune after closing the last
local session while a remote host is configured, or on macOS when every host
has zero sessions — picking a project could not switch to it
(`no session with that id, could not focus`).

The picker does not actually need a focused session. It only needs one to:

- mark the currently open project as `current` in the list, and
- resolve a *queued* `session.select` against the focused origin session.

Both are now optional. With nothing focused, no item is marked `current`,
and the target session is selected through the app client directly
(`client.perform`) instead of the queued path.

## Symptoms

Picking a project with nothing focused fails with
`no session with that id, could not focus` — there is no focused origin
session for the queued select to resolve against.

## The issue: no focused session (select fails)

### What the old code did

`show_session()` had two paths, and both assumed a focused/existing origin
session:

```lua
-- before (simplified)
if (ctx.origin == "key" or ctx.origin == "palette") and has_origin_session then
    rex.client.queue("session.select", args)   -- needs a focused origin
    return
end

-- fallback: list clients attached to the origin session,
-- then filter by matching HOSTNAME against the client label
local apps = rex.call("client.list", { kinds = { "app" }, session_id = ctx.session_id })
...
```

With no origin session:

- `session_id = ctx.session_id` matches no client, so the first query is
  always empty;
- the hostname-label filter is fragile and unrelated to picking a project;
- the queued path itself fails client-side because there is no focused
  session to resolve against.

### Rule after the fix

> A session is only needed for the `current` tag and for the queued select.
> Everything else — listing projects, creating a session, performing a
> select — works server-side or through any connected app client.

## The fix

### 1. `current` is nil when nothing is open

```lua
local function session_info(current_id)
    ...
    for _, session in ipairs(list.sessions or {}) do
        if session.label then
            by_label[session.label] = session.session_id
        end
        -- guard: with no origin session, nothing is "current"
        if current_id ~= nil and session.session_id == current_id then
            current_label = session.label
            origin_exists = true
        end
    end
    return by_label, current_label, origin_exists
end
```

Downstream, in `project_items()`:

```lua
detail = (label == current and "current") or (by_label[label] and "open"),
```

When `current` is `nil`, no item gets the `current` detail or the top rank —
which is correct: nothing is open, so nothing is "active".

### 2. Find app clients without needing an origin session

```lua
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
```

### 3. Queued select only with an origin; otherwise perform

```lua
local function show_session(ctx, session_id, has_origin_session)
    local args = { session_id = session_id }

    -- Queued select resolves against the focused origin session, so it
    -- only works when that session still exists.
    if (ctx.origin == "key" or ctx.origin == "palette") and has_origin_session then
        rex.client.queue("session.select", args)
        return true
    end

    -- No origin (or not key/palette): select through the app client
    -- directly. This also works with no session focused.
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
```

### Flow, with and without a focused session

```text
Focused (normal case)
  ctx.session_id = <open session>
  → session_info: current = <its label>, has_origin_session = true
  → picker: that project is tagged "current" and sorted first
  → pick another project → queued session.select → workspace switches

Nothing focused (null case)
  ctx.session_id = nil
  → session_info: current = nil, has_origin_session = false
  → picker: plain list, no "current" tag on anything
  → pick a project → session created if needed
  → client.perform session.select to the connected app client → switches
```

## Verification

Tested on the official macOS client (Rex.app 1.0.1-snapshot.2335) in the
true null state — every session on every host destroyed:

```text
local sessions:   []
desktop sessions: []
app session_ids:  null
UI:               "No Sessions" / Create Session
```

Results:

1. **Picker opens with items.** Invoking `sessionizer` showed
   `Default Project`, `dotfiles`, `nix-config` over the “No Sessions” UI —
   no `current` tag on anything.
2. **Create + select from null works.** A probe driving the same
   create/show path (minus the UI pick) returned:

   ```json
   {
     "answer": "/Users/jay/Documents/Default Project/",
     "count": 3,
     "has_origin": false,
     "label": "Documents/Default Project",
     "origin": "palette",
     "selected": true,
     "session_id": "session:01a25649-3f5c-75d2-9c05-9155699cbdc5"
   }
   ```

   The app then attached that session and focused it (`rex: Go to Session`
   toast, terminal open at the project path).

### Caveat

On macOS, the first session created while nothing is selected is
auto-focused by the app anyway, so the perform fallback was not strictly
load-bearing there — but the probe proves the lua fallback path executes
(`has_origin = false`, `selected = true`). On Rex Rune the fallback is the
important path; it still needs a quick check on Linux, because the Rune
baseline showed `client.perform session.select` acking without focusing.

## How to reproduce / test manually

1. Close every session on every configured host until the UI shows
   “No Sessions” (or, on Rune, close the last local session while a remote
   host is configured).
2. Invoke the picker (`ctrl+shift+k`, or **Project Sessionizer** from the
   command palette).
3. Pick a project. Expected: its session is created (if needed) and
   focused, with no `could not focus` error.

## Files

- `home/programs/rex/lua/sessionizer.lua` — the fix (source).
- `~/.config/rex/sessionizer.lua` — live copy, kept identical.
- Related investigation: `rex-macos-focus-comparison.md` (issue summary)
  and `rex-macos-focus-followups.md` (full step-by-step records).

Cleanup after testing: temporary probe actions removed, config reloaded
(generation 6), local `main` and remote `home` recreated.
