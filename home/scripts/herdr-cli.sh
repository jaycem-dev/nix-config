#!/usr/bin/env bash

usage() {
    cat <<'EOF'
Usage: herdr-cli <command>

Commands:
  picker    Toggle the picker mod (starts Herdr if needed)
  app <pkg>  Open <pkg> in a tab, or focus its existing tab in the current space
  shell     Open/focus a tab running Herdr's default shell
EOF
}

herdr_running() {
    herdr-app status >/dev/null 2>&1
}

# Start Herdr if needed, then bring it to the front.
ensure_herdr() {
    if ! herdr_running; then
        # Keep the lock owned by herdr-cli; the app must not inherit it.
        setsid herdr-app >/dev/null 2>&1 </dev/null 9>&- &

        for _ in {1..100}; do
            herdr_running && break
            sleep 0.1
        done

        if ! herdr_running; then
            echo "herdr-cli: herdr-app did not start" >&2
            return 1
        fi
    fi

    local desktop="${XDG_CURRENT_DESKTOP:-}"
    case "${desktop,,}" in
        *hyprland*)
            hyprctl dispatch 'hl.dsp.focus({window="class:herdr-app"})' >/dev/null 2>&1 || true
            ;;
    esac
}

open_tab() {
    local title="$1"
    local app="${2:-}"
    local spaces space_id tab_id argv
    local -a tab_args=()

    ensure_herdr || return 1

    if ! spaces=$(herdr-app ls); then
        echo "herdr-cli: could not list Herdr spaces" >&2
        return 1
    fi
    if ! spaces=$(jq -ce '
        if type == "array" then .
        elif (.spaces | type) == "array" then .spaces
        else error("unexpected Herdr space list")
        end
    ' <<<"$spaces"); then
        echo "herdr-cli: could not parse Herdr spaces" >&2
        return 1
    fi

    # Only look for a matching tab in the currently shown space.
    space_id=$(jq -r '[.[] | select(.active == true)] | .[0].id // empty' <<<"$spaces")

    if [[ -n $space_id ]]; then
        tab_id=$(jq -r --arg space "$space_id" --arg name "$title" '
            .[]
            | select(.id == $space)
            | .tabs[]
            | select(.name == $name)
            | .id
        ' <<<"$spaces" | head -n 1)

        if [[ -n $tab_id ]]; then
            herdr-app 'do' tab.select --id "$tab_id"
            return
        fi
    fi

    if [[ -n $app ]]; then
        argv=$(jq -cn --arg app "$app" '[$app]')
        tab_args+=(--argv "$argv")
    fi

    if [[ -n $space_id ]]; then
        herdr-app 'do' tab.new --name "$title" --space "$space_id" "${tab_args[@]}"
    else
        herdr-app 'do' tab.new --name "$title" "${tab_args[@]}"
    fi
}

main() {
    # One herdr-cli at a time, so rapid presses cannot launch Herdr twice.
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/herdr-cli.lock"
    flock -n 9 || exit 0

    if [[ ${1:-} == picker ]]; then
        if [[ $# -ne 1 ]]; then
            usage >&2
            exit 1
        fi
        ensure_herdr || exit 1
        herdr-app 'do' "mod.open:picker"
        return
    fi

    if [[ ${1:-} == app ]]; then
        if [[ $# -ne 2 || -z ${2:-} ]]; then
            usage >&2
            exit 1
        fi
        open_tab "$2" "$2"
        return
    fi

    if [[ ${1:-} == shell ]]; then
        if [[ $# -ne 1 ]]; then
            usage >&2
            exit 1
        fi
        open_tab terminal
        return
    fi

    usage >&2
    exit 1
}

main "$@"
