# Instructions: compare official Rex macOS focus/select behavior vs Rex Rune (Linux)

## Goal

Determine exactly which session-state variable differs between the official
Rex macOS client and Rex Rune (Linux) when `session.select` fails or no-ops
because no session is focused.

## Safety

- Do all destructive steps (closing sessions) only on throwaway sessions
  created for this test, labelled e.g. `focus-probe-*`. Never close the
  user's real sessions without explicit approval.
- Record the session/window the user is focused in before testing, and
  restore it afterwards if you changed focus.
- Back up any config file you modify, and remove temporary debug actions
  and reload the config when done.
- If a `rex` skill is available in your environment, load it first and
  follow its guidance for inspecting sessions/clients.

## Linux baseline (already gathered from Rex Rune 0.16.5, Rex server 1.0.1, API 31)

- Unfocused state is reachable: close the focused session and Rune does
  **not** auto-focus another; `client.inspect` reports
  `focused_session_id = null`, `focused_window_id = null`.
- Server `session.list` contains the target session (creation succeeds).
- The target id is **missing** from the app client's attached
  `session_ids` (from `client.list`) when it was just created server-side
  in the unfocused state; it appears later, after being opened manually.
- Queued `session.select` from a config action fails client-side with
  approximately: `no session with that id, could not focus`.
- Remote `client.perform session.select` is acknowledged with `err = nil`
  but does not visibly focus the session and `focused_session_id` remains
  null afterwards. Variants already tried on Rune: `window_id` added,
  perform-level `session_id` added/removed, `block_id` context, origins
  `key`/`cli`/`palette` — all ack, none focus. `session.refresh` and
  `session.expand` are not offered remotely by Rune.

## Variables to collect at every stage

Record these **before** and **after** each selection attempt:

1. Versions/connectivity:
   - `rex whoami --json` — `rex_version`, `api_revision`, session/window/block ids.
   - App client entry from `rex client ls --json` — `info.label`, `info.name`,
     `info.version`, `info.platform`, `session_ids` (attached set).
2. Client focus (`client.inspect` for the app client):
   - `focused_session_id`, `focused_window_id` (and any `session_id`/`window_id` fields).
3. Server truth:
   - `rex ls --json` — target id present?
   - Target `session.view` — `active_window_id`.
4. Selection attempt result:
   - Exact error string returned/raised, or `nil`.
   - Actual visible focus in the UI afterwards (ask the user/screenshot —
     do not rely only on inspect fields, which may lag local interaction).
5. Action context, only obtainable by invoking a config action from the
   palette/keybind in the unfocused state (see debug action below):
   - `ctx.origin`, `ctx.session_id`, `ctx.block_id`, `ctx.client_id`.

## Procedure

### 0. Record versions and initial state

Run the gathers above and note the starting focused session.

### 1. Focused baseline

1. Create two throwaway sessions or use two existing sacrificial ones.
2. Focus session A in the UI. Record variables.
3. Perform `session.select` for session B (see variants below). Record
   variables and ask/confirm the UI actually switched to B.

### 2. Enter the unfocused state

1. Focus session A again, then close session A (UI close or
   `rex kill <session_id>` from a terminal — note which you used).
2. **Immediately**, before clicking anything, record all variables.
   Key questions: Is `focused_session_id` null, or auto-set to the first
   remaining session? Is the surviving session in the client's
   `session_ids`?

### 3. Create/select a target while unfocused

1. Create a new throwaway session server-side (e.g.
   `rex new focus-probe --window terminal --json` from a terminal, or the
   equivalent API call). Record its id and whether it appears in the
   client's `session_ids` *before* any selection attempt.
2. Try selection variants in order, recording result + focus vars after
   each. Stop when one focuses:
   - `client.perform` action `session.select`, args `{session_id}` only.
   - Plus perform-level `session_id`.
   - Plus `window_id` (target view's `active_window_id`).
   - Plus target `block_id` context.
   - Try origins `cli`, `key`, `palette` for the perform.
3. Try the queued path: invoke a minimal picker config action from the
   palette (below) and record the **verbatim** error text/toast and any
   matching line in the server log
   (`~/.local/state/rex/servers/*/*.log`).

### 4. Capture palette action context while unfocused

Temporarily append this debug action to the user's Rex config
(`init.lua` or a file it requires; back up first, `rex config reload`
after, remove afterwards):

```lua
rex.action({
    name = "focus_debug",
    title = "Focus debug",
    run = function(ctx)
        local clients = rex.call("client.list", { kinds = { "app" } })
        local c = clients.clients[1]
        local ins = c and rex.call("client.inspect", { client_id = c.client_id })
        rex.log("warn", rex.json.encode({
            origin = ctx.origin,
            ctx_session_id = ctx.session_id,
            ctx_block_id = ctx.block_id,
            ctx_client_id = ctx.client_id,
            focused_session_id = ins and ins.client.focused_session_id,
            focused_window_id = ins and ins.client.focused_window_id,
            attached_session_ids = c and c.session_ids,
        }))
    end,
})
```

While still unfocused, invoke "Focus debug" from the command palette,
then read the `focus_debug`/`ctx_session_id` line from the server log.

## Minimal picker (queued select repro)

```lua
rex.action({
    name = "pick_session",
    title = "Pick session",
    run = function()
        local list = rex.call("session.list")
        local items = {}
        for _, s in ipairs(list.sessions or {}) do
            items[#items + 1] = { id = s.session_id, title = s.label }
        end
        local answer = rex.ui.pick({ title = "Session", items = items })
        if answer then
            rex.client.queue("session.select", { session_id = answer })
        end
    end,
})
```

## How to interpret the comparison

- **Mac auto-focuses first session on close** (`focused_session_id`
  never null while sessions exist): the divergence is close behavior;
  the Rune fix proposal is auto-focus first remaining session on close.
- **Mac unfocused but select works, and new sessions appear in
  `session_ids` immediately**: the divergence is attach-on-create/list
  sync; Rune only attaches sessions after they're opened.
- **Mac perform acks but inspect stays null, yet UI visibly focused**:
  inspect focus fields are laggy/local-interaction-only on both
  clients; trust the visual result, not the fields.
- **Mac fails the same way**: it's shared client/protocol design, not
  a Rune bug — report upstream with both datasets.

## Report back

A table: variables × (focused baseline, unfocused-before-select,
unfocused-after-select) for macOS, next to the Linux baseline above,
plus client/server versions, verbatim error strings, which variant (if
any) focused the target, and a one-line conclusion naming the diverging
variable. Clean up throwaway sessions and the debug action, and restore
the user's original focus if you changed it.
