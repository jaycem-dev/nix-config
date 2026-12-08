# Rex Rune: session select fails when no session is focused (remote host configured)

## Summary

On Rex Rune (Linux), closing the last local session while a remote host is
configured can leave the client with **no focused session**. Creating a
session and selecting it from the project picker then fails with
`no session with that id, could not focus`.

The official Rex client for macOS does not reproduce this. It maintains a
client-wide selection across hosts: closing the last local session selects
the first session on another host, and any session created while nothing is
selected is attached and selected immediately. The failing state therefore
only exists on Rune.

## Environment

| | Official macOS client | Rex Rune (Linux) |
|---|---|---|
| Client | `Rex.app` 1.0.1-snapshot.2335, speaks API 0–34 | Rex Rune 0.16.5 |
| Local server | 1.0.2-preview.2, API 37 | 1.0.1, API 31 |
| Remote host | `desktop` (`ssh://desktop`), server 1.0.1, API 31 | configured remote host |

## Actual results

| Variable | Official macOS (final run) | Rex Rune baseline |
|---|---|---|
| Focus after closing the last local session, remote host has sessions | First remote session becomes focused (non-null) | No session selected; `focused_session_id = null` |
| Focus when every configured host has zero sessions | null; UI shows “No Sessions” | — |
| First session created while nothing is focused | Attached and **auto-focused** immediately | Not auto-focused; `focused_session_id` stays null |
| New session in the client’s `session_ids` after a server-side create | Present immediately | Missing until the session is opened manually |
| Queued `session.select` while a remote session is focused | Succeeds; switches to the local session | — |
| Queued `session.select` with no focused session | Unreachable while any session exists | Fails: `no session with that id, could not focus` |
| Remote `client.perform session.select` | Valid id: succeeds. Nonexistent id: shows a failure toast but never replies (caller gets a 504) | Acks with `err = nil` but does not focus; focus fields stay null |

## Expected behavior

Selecting a session should focus it regardless of the client’s prior focus,
or closing the last local session should select a remaining session on
another configured host.

## Root cause / diverging variable

**The diverging variable is the client-wide focused-session / selection
invariant, not attach-on-create timing and not the picker’s item list.**

- macOS keeps exactly one session selected whenever any session exists on
  any configured host. Focus becomes null only when every host has zero
  sessions, and then the first session that appears is selected at once.
- Rune can keep a window open with sessions attached but no focused session
  after the last local session closes. A newly created local session is not
  selected automatically, so the picker’s queued `session.select` has no
  focused origin to resolve against and fails with the error above.

Attach-on-create is a secondary difference (macOS attaches new sessions
immediately; Rune attaches them after they are opened), but it is not
sufficient by itself: if a session were focused, the queued select would
resolve even with a delayed attach.

## Additional findings

- macOS `client.inspect` exposes no `focused_session_id` or
  `focused_window_id` fields at all; those fields in Rune are a Rune-specific
  extension, so cross-client comparison of that variable is not possible.
- The macOS client offers `session.refresh` and `session.expand` remotely;
  Rune does not.
- On macOS, `client.perform session.select` with a nonexistent id shows an
  “Action failed” toast but never sends `client.reply`, so the caller sees a
  504 timeout instead of the session-not-found error. The queued path reports
  `SessionNotFoundOnServerError` correctly.
- The app spans API 0–34 while the local server is API 37; the remote host is
  API 31. The invariant was the same on the earlier 1.0.0/API 24 app, so this
  is not an API-version artifact.
- The empty project picker was a separate bug: the app starts the server with
  a minimal `PATH`, so `rex.exec({ "fd", … })` could not find `fd`. Fixed by
  passing an explicit `PATH`; it is unrelated to the focus failure.

## Evidence

The full step-by-step writeups, measurements, and cleanup logs are in
`rex-macos-focus-followups.md`.
