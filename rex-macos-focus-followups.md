# Rex macOS focus/select — full follow-up writeups

Detailed records of the macOS reproduction runs, kept separate from the
issue description in `rex-macos-focus-comparison.md`. This file preserves
the step-by-step procedure, measurements, evidence, and cleanup logs.

## macOS reproduction — 2026-12-08

### Environment (measured)

- App client: `Rex.app` **1.0.0**, build 2275, commit `ff68aa43`, platform
  `macos`. The app reports that it speaks **API 0–24** while the server
  supports up to 31.
- Server and CLI: `rex` **1.0.1**, API revision **31**, `darwin_arm64`
  (macOS 27.0, build 26A428). Same server version as the Linux baseline.
- `client.inspect` (server API 31) has **no `focused_session_id` or
  `focused_window_id`** fields; they are not in the output schema. Focus
  was therefore verified visually from screenshots, not from inspect.

### Procedure actually run

1. Created `focus-probe-a` and `focus-probe-b` with `rex new … --json`.
2. Selected A, then B with `client.perform session.select` (session_id only).
   Both visibly focused the target; result `null`.
3. Focused A, then closed A with `rex kill` (server-side). Repeated the same
   experiment with the app's own `session.close` action on C.
4. Created `focus-probe-c` server-side while focused on B, then selected it
   remotely.
5. Created `focus-probe-d` server-side and selected it with the queued config
   action path (`rex.client.queue("session.select", …)`), i.e. the minimal
   picker repro minus the picker UI.
6. Attempted to reach the unfocused state by every close path available; it
   was not reachable (see below).

### Variables

| Variable | Focused baseline (A focused) | After closing focused A/C | Create + select while closed |
|---|---|---|---|
| App `session_ids` (attached) | `rolling-quarry, focus-probe-a, focus-probe-b` | `rolling-quarry, focus-probe-b` (closed id dropped immediately) | new id present **immediately**, before any selection (`focus-probe-c`, then `focus-probe-d`) |
| `focused_session_id` (inspect) | not exposed by this client | not exposed | not exposed |
| Visible focus | switched A → B on select | **auto-selected B within ~0.3 s**; never blank (A→B, last C→B) | perform and queued select both focused the target |
| Target in `rex ls` | yes | yes | yes |
| Target `session.view.active_window_id` | `window:01a25601-1809-7217-8561-ef9dc71593fc` | — | present |
| `client.perform session.select` | `null`, UI switched | not attempted (no unfocused state) | `null`, UI switched to C |
| Queued `client.queue("session.select")` | — | — | `null`, UI switched to never-opened D |
| Verbatim error | none | none | none |

Selection variant that focused: the **first** one tried, `session.select`
with `session_id` only (both `client.perform` and the queued path). The
`window_id`, perform-level `session_id`, and `block_id` variants were
unnecessary.

### Server log evidence

- Each `session.created` was followed within milliseconds by an app
  `session.attach` (e.g. 11:14:01 for both probes). The app also calls
  `session.attach_all` when it connects. Attachment is event-driven, not
  tied to opening a session.
- `session.close` / `session.destroy` of the focused session is followed by
  the app selecting the nearest remaining session; no log or UI moment
  shows a null focus.

### Conclusion

The official macOS client does **not** reproduce the Rune failure. The
diverging state is the app's focus/attachment bookkeeping: macOS (a) always
keeps a session selected — closing the focused one auto-selects a
neighbour, so `focused_session_id = null` is effectively unreachable — and
(b) attaches every session immediately on `session.created` (and
`attach_all` on connect), so a freshly created target is always in the
client's `session_ids` and `session.select` resolves. Either difference
alone prevents the Rune symptoms.

### Secondary findings

- The official app offers `session.refresh` and `session.expand` remotely;
  Rune does not. A plausible Rune workaround or missing resync.
- The official app's `client.inspect` never exposes focus fields, so Rune's
  `focused_session_id` is a Rune-specific extension and can't be compared
  across clients.
- The app is an API-24 client on an API-31 server; behaviour may change in
  preview/snapshot builds.

### Not tested / limits

- **A server with zero sessions.** *(Followed up from a terminal outside
  Rex on a snapshot build; see the section below. The null state is
  reachable but any new session is attached and focused immediately.)*
- App-side palette/key action context (`ctx.origin`, `ctx.client_id`, …)
  was not captured from an actual key/palette press: the app does not
  declare config actions to `client.perform` (`not_supported`), and
  synthesizing keystrokes needs Accessibility permission.

### Cleanup

All `focus-probe-*` sessions destroyed; `~/.config/rex/init.lua` restored
from backup; the user's focus restored to `rolling-quarry`; clipboard
restored. The Diagnostics panel opened by `client.diagnostics` was left for
the user to close.

---

## Zero-session follow-up — 2026-12-08 (snapshot build)

The agent was then started from a plain terminal outside Rex, so every
session could be destroyed. The app was also updated to the snapshot
channel before this run.

### Environment

- App: `Rex.app` **1.0.1-snapshot.2335**, commit `ec04e4fd`, channel
  `snapshot`, speaks **API 0–34**; it negotiated **31** with the server.
- Server/CLI: still `rex` **1.0.1**, API 31 (same instance as above).
- Bundled installation reported as `1.0.2-preview.2`, but the running server
  was not restarted and stayed 1.0.1.

### Reaching the null state

Destroying every session left the app in a genuine null state:

- UI: **"No Sessions"** with a **Create Session** button.
- App client `session_ids`: **absent/null**.
- `rex ls`: empty.

### Creating sessions while null

| Action | Attached immediately? | Focus/selection |
|---|---|---|
| `rex new … --window terminal` (session F) | yes, within the same command | **auto-focused**, terminal shown, no select needed |
| `session.create` **without** `initial_windows` (session G) | yes | appears as the selected sidebar row; no window to display |
| `rex new …` then queued `session.select` in the same command (session H) | yes | `null` result, no error |

So the null state is real but self-healing: the first session that appears
(whether or not it has windows) is attached and selected immediately. There
is no interval in which a session exists but the client lacks it in
`session_ids`, which is the condition that breaks Rune.

### Picker path

- The picker itself could not be driven remotely: the app still declares no
  config-file actions to `client.perform` (only 233 client actions), and
  `rex.ui.pick` from the CLI returns `why = "unsupported"`.
- With zero sessions, the picker's item list is empty, so there is nothing
  to choose and `rex.client.queue` is never called. It therefore cannot
  produce the Rune "could not focus" error; at worst it shows an empty
  chooser. Visual confirmation from an app-side key/palette press was not
  captured.

### Verbatim errors observed

Queued select to a nonexistent id, in either the focused or the null state:

```
Error: queue_select ran, but client action 1 of 1, session.select, failed:
The operation couldn’t be completed.
((extension in RexMacOS):RexShared.Workspace.(unknown context at $101b2fac4).SessionNotFoundOnServerError error 1.)
```

Remote `client.perform session.select` to a nonexistent id:

```
Error: "Jay’s MacBook Air" did not answer within 5s; the action may still run.
```

The app showed an "Action failed — Go to Session could not be completed"
toast but never answered the `client.perform` request (server logged a 504).
That is an app-side defect: a failed `session.select` is not replied to, so
a remote caller only sees a timeout, not the session-not-found error.

### Conclusion (zero-session run)

Same outcome as the focused run. The official client has a true
`focused_session_id = null` state, but it only exists while the server has
no sessions, and the client attaches and focuses the first session that
appears. New sessions are never missing from the client's attached set, so
neither remote nor queued `session.select` can fail the way Rune does. The
only reproducible failure on macOS is selecting an id the server does not
have, which the queued path reports correctly and the remote
`client.perform` path fails to answer at all.

### Cleanup (follow-up)

All probe sessions destroyed; config restored; the app was left in the
null ("No Sessions") state unless a session was created afterwards.

---

## Remote-host follow-up — 2026-12-08

The earlier runs had only the local host, so the app's nil state looked
reachable. With a remote host configured it is not reachable the same way,
which confirms the Rune hypothesis: the failure is about a client-wide
focus invariant, not the picker's data or `session.select` itself.

### Environment

- App: `Rex.app` **1.0.1-snapshot.2335** (channel `snapshot`), speaks
  **API 0–34**.
- Local server: now **1.0.2-preview.2**, API **37** (restarted since the
  previous section, which ran 1.0.1/31).
- Remote host: label `desktop`, endpoint `ssh://desktop`, hostname
  `192.168.1.3`; server **1.0.1**, API **31**; sessions `home` and
  `Projects/portfolio-astro`.

### Sequence and observations

1. **Baseline.** Local `hidden-terrace` was the only local session; the app
   client's `session_ids` was `[hidden-terrace]`.
2. **Close the last local session while the remote has sessions.** Killed
   `hidden-terrace`. Within about half a second the app selected the remote
   host's first session, `home`: the sidebar highlighted `desktop > home`
   and the terminal showed the remote shell. Local `session_ids` became
   null, local `rex ls` was empty, but the client was **not** unfocused.
3. **Create a local session while the remote is focused.** `rex new
   focus-probe-i --window terminal` was attached immediately (local
   `session_ids` contained it) but did **not** steal focus — the sidebar and
   terminal stayed on remote `home`.
4. **Queued select from the remote-focused state.** A config action using
   `rex.client.queue("session.select", { session_id = <local i> })` returned
   without error and the app switched to the local session (`rex: Go to
   Session` toast). No "could not focus".
5. **Close everything on both hosts.** Killed the remote `home` and
   `Projects/portfolio-astro`, then local `focus-probe-i`. With both hosts
   empty the app showed **"No Sessions" / Create Session** and local
   `session_ids` was null. This is the only nil state, and it requires every
   configured host to have zero sessions.
6. **Create while truly nil.** `focus-probe-j` (local) was attached and
   **auto-focused** immediately, even with the remote host still configured.
7. **Repeat the remote fallback.** Recreated remote `focus-probe-remote`,
   killed local `focus-probe-j`; the app again auto-selected the remote
   `focus-probe-remote`.
8. **Create local while remote is focused.** `focus-probe-k` was attached
   but focus stayed on the remote session.
9. **Remote perform from the remote-focused state.**
   `client.perform session.select { session_id = <local k> }` returned
   `null` and the app switched focus to local `focus-probe-k` (`rex: Go to
   Session` toast). No timeout, no error.

### Confirmation

Confirmed. On macOS the app keeps a **client-wide focus invariant**: if any
session exists on any configured host, exactly one session is selected;
closing the focused/last local session selects the first session of another
host. Focus is null only when every host has zero sessions, and any session
that appears while null is attached and selected immediately. New local
sessions created while a remote session is focused are attached but do not
steal focus, and both queued and remote `session.select` still switch to
them correctly.

The Rune failure therefore needs a state macOS never has: a client with
sessions attached but **no focused session** (window left open after the
last local session closes while a remote host is configured). In that state
Rune's queued `session.select` has no focused origin to resolve against and
reports "no session with that id, could not focus". The diverging variable
is the client-wide `focused_session_id` / selection invariant, not the
picker item list (that was a separate `fd`/`PATH` bug) or the
`session.select` implementation.

### Cleanup (remote-host run)

Probe sessions destroyed; temporary `queue_select` action removed from
`~/.config/rex/init.lua` and the config reloaded (generation 3). Left the
app with local `main` focused and recreated remote `home`. The remote
`Projects/portfolio-astro` session could not be restored because
`~/Projects/portfolio-astro` does not exist on `desktop` (`find` found
nothing under that home).
