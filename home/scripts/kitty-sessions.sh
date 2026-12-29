#!/usr/bin/env bash

dir=$(realpath -m "${KITTY_SESSIONS_DIR:-$HOME/Projects}")
extra_dirs=("$dir" "$HOME" "$HOME/Documents")
CACHE_DIR="${KITTY_SESSIONS_CACHE:-$HOME/.cache/kitty-sessions}"
SOCKET="${KITTY_SESSIONS_SOCKET:-unix:@sessions}"

mkdir -p "$CACHE_DIR"

notify_error() { notify-send -u normal "Kitty Sessionizer" "Failed to open session: $1"; }
kitten_at() { kitten @ --to "$SOCKET" "$@"; }
running() { kitten_at ls &>/dev/null; }

session_key() {
  local path=$1 parent name
  name=${path##*/}
  parent=${path%/*}
  parent=${parent##*/}
  printf -v "$2" '%s_%s' "$parent" "$name"
}

open_session_file() {
  local file=$1
  local mode=${2:-auto}
  if [[ $mode == auto ]] && running; then
    # goto_session focuses the session's tabs if it is already open,
    # otherwise loads them into the existing window.
    kitten_at action goto_session "$file"
  else
    kitty --session "$file" --detach --listen-on "$SOCKET"
  fi
}

# Write the session file for the directory at $1 and open it: switch to its
# tabs if the sessionizer is already running, otherwise start one with it.
open_session() {
  local session file content
  session_key "$1" session
  file="$CACHE_DIR/$session"

  mkdir -p "$1" || return 1

  # No new_os_window: every session is loaded as tabs into the single
  # sessionizer window. tab_bar_filter in kitty.conf hides tabs from other
  # sessions, so the window behaves like one session at a time.
  printf -v content 'new_tab terminal\ncd %s\nlaunch' "$1"
  # Avoid rewriting a session file that already matches.
  if [[ ! -f $file || $(<"$file") != "$content" ]]; then
    printf '%s\n' "$content" >"$file" || return 1
  fi

  open_session_file "$file" "${2:-auto}"
}

open_app() {
    local app=$1 cwd git_root
    shift

    if ! running; then
        open_session "$HOME" start || return 1
        # wait for kitty to spawn before trying to use socket
        for _ in {1..50}; do
            running && break
            sleep 0.1
        done
    fi

    kitten_at focus-window --match recent:0 || true
    cwd=$(kitten_at ls --match recent:0 |
        jq -r 'first(.[].tabs[].windows[].cwd // empty)') || cwd=
    git_root=$([[ -n $cwd ]] && git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || git_root=
    kitten_at launch --type=tab --cwd="${git_root:-current}" --tab-title "$app" \
        --focus-existing=@title --add-to-session=. "$app" "$@"
}

pick_and_open() {
  local selection path session label display_path active_session path_fd
  local -a active_rows=() inactive_rows=() active_sessions=()
  local -A active=() known=() seen_paths=()

  # Start directory discovery while Kitty reports its active sessions.
  exec {path_fd}< <(
    fd -t d --max-depth 1 --format '{}' . "${extra_dirs[@]}"
  ) || return 1
  mapfile -t active_sessions < <(
    kitten_at ls --match-tab 'session:.*' 2>/dev/null |
      jq -r '.[].tabs[].windows[].session_name | strings | select(length > 0)'
  )
  for active_session in "${active_sessions[@]}"; do
    active["$active_session"]=1
  done

  while IFS= read -r -u "$path_fd" path || [[ -n $path ]]; do
    [[ -z $path || ${seen_paths[$path]+yes} ]] && continue
    seen_paths["$path"]=1
    label=${path##*/}
    session_key "$path" session
    known["$session"]=1
    display_path=$path
    if [[ $path == "$HOME/"* ]]; then
      display_path=\~${path#"$HOME"}
    fi
    label="$label ($display_path)"
    if [[ ${active[$session]+yes} ]]; then
      active_rows+=("$path"$'\t'"󰧞 $label")
    else
      inactive_rows+=("$path"$'\t'"$label")
    fi
  done
  exec {path_fd}<&-
  for active_session in "${active_sessions[@]}"; do
    [[ ${known[$active_session]+yes} ]] && continue
    known["$active_session"]=1
    active_rows+=("@session:$active_session"$'\t'"󰧞 $active_session")
  done

  selection=$(printf '%s\n' "${active_rows[@]}" "${inactive_rows[@]}" |
    fzf --reverse --no-sort --delimiter=$'\t' --with-nth=2 --accept-nth=1 --prompt="session> " \
      --bind 'enter:accept-or-print-query')
  [[ -z $selection ]] && exit 0
  if [[ $selection == @session:* ]]; then
    selection=${selection#@session:}
    open_session_file "$CACHE_DIR/$selection" || notify_error "$selection"
    return
  fi
  [[ $selection != /* ]] && selection="$dir/$selection"
  open_session "$selection" || notify_error "${selection##*/}"
}

open_picker() {
  if [[ -n ${KITTY_WINDOW_ID:-} ]]; then
    pick_and_open
    return
  fi

  local self
  self=$(readlink -f "$0") || return 1
  if running; then
    # Overlays do not raise a backgrounded window, so focus it first.
    kitten_at focus-window --match recent:0 || true
    kitten_at launch --type=overlay --title "kitty-sessions" "$self"
  else
    kitty --detach --listen-on "$SOCKET" "$self"
  fi
}

case "${1:-}" in
  --home)
    open_session "$HOME" || notify_error "home"
    ;;
  --app)
    shift
    if [[ -z ${1:-} ]]; then
      notify_error "missing app"
      exit 1
    fi
    open_app "$@" || notify_error "$1"
    ;;
  '')
    open_picker
    ;;
  *)
    open_session "$dir/$1" || notify_error "$1"
    ;;
esac
