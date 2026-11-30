#!/usr/bin/env bash

dir=$(realpath -m "${KITTY_SESSIONS_DIR:-$HOME/Projects}")
extra_dirs=("$HOME" "$HOME/Pictures" "$HOME/Documents" "$HOME/Music" "$HOME/Videos")
CACHE_DIR="${KITTY_SESSIONS_CACHE:-$HOME/.cache/kitty-sessions}"
SOCKET="${KITTY_SESSIONS_SOCKET:-unix:@sessions}"
self=$(readlink -f "$0")

mkdir -p "$CACHE_DIR"

notify_error() { notify-send -u normal "Kitty Sessionizer" "Failed to open session: $1"; }
kitten_at() { kitten @ --to "$SOCKET" "$@"; }
running() { kitten_at ls &>/dev/null; }

open_session_file() {
  local file=$1
  if running; then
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
  local name=${1##*/}
  local file="$CACHE_DIR/${name//./_}"
  local content

  mkdir -p "$1" || return 1

  # No new_os_window: every session is loaded as tabs into the single
  # sessionizer window. tab_bar_filter in kitty.conf hides tabs from other
  # sessions, so the window behaves like one session at a time.
  printf -v content 'new_tab terminal\ncd %s\nlaunch' "$1"
  # Avoid rewriting a session file that already matches.
  if [[ ! -f $file || $(<"$file") != "$content" ]]; then
    printf '%s\n' "$content" >"$file" || return 1
  fi

  open_session_file "$file"
}

open_app() {
  local app=$1
  shift

  if ! running; then
    open_session "$HOME" || return 1
    # wait for kitty to spawn before trying to use socket
    for _ in {1..50}; do
      running && break
      sleep 0.1
    done
  fi

  kitten_at focus-window --match recent:0 || true
  kitten_at launch --type=tab --cwd=current --tab-title "$app" \
    --focus-existing=@title --add-to-session=. "$app" "$@"
}

pick_and_open() {
  local selection path session label active_session
  local -a paths active_rows=() inactive_rows=() active_sessions=()
  local -A active=() known=()

  mapfile -t active_sessions < <(
    kitten_at ls --match-tab 'session:.*' 2>/dev/null |
      jq -r '.. | objects | .session_name? // empty'
  )
  for active_session in "${active_sessions[@]}"; do
    [[ -n $active_session ]] && active["$active_session"]=1
  done

  mapfile -t paths < <(
    fd -t d . "$dir" --max-depth 1 --format '{}'
    printf '%s\n' "${extra_dirs[@]}"
  )
  for path in "${paths[@]}"; do
    session=${path##*/}
    session=${session//./_}
    known["$session"]=1
    label=${path##*/}
    [[ $path == "$HOME" ]] && label='home'
    if [[ ${active[$session]+yes} ]]; then
      active_rows+=("$path"$'\t'"$label  󰧞")
    else
      inactive_rows+=("$path"$'\t'"$label")
    fi
  done
  for active_session in "${active_sessions[@]}"; do
    [[ -z $active_session || ${known[$active_session]+yes} ]] && continue
    known["$active_session"]=1
    active_rows+=("@session:$active_session"$'\t'"$active_session  󰧞")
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
    if [[ -n ${KITTY_WINDOW_ID:-} ]]; then
      pick_and_open
    elif running; then
      # Overlays do not raise a backgrounded window, so focus it first.
      kitten_at focus-window --match recent:0 || true
      # Overlay the picker on the current window. It exits after switching
      # sessions, which closes the overlay.
      kitten_at launch --type=overlay --title "kitty-sessions" "$self"
    else
      # No sessionizer yet: start one with the picker as its first window.
      kitty --detach --listen-on "$SOCKET" "$self"
    fi
    ;;
  *)
    open_session "$dir/$1" || notify_error "$1"
    ;;
esac
