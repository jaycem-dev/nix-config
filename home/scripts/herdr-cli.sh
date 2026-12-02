#!/usr/bin/env bash

usage() {
    cat <<'EOF'
Usage: herdr-cli <command>

Commands:
  picker    Toggle the picker mod (starts Herdr if needed)
  app <pkg>  Open <pkg> as its own tab, or focus it if already open in this space
             (the tab closes when <pkg> exits, as no shell is started first)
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

    if [[ ${XDG_CURRENT_DESKTOP:-} == *[Hh]yprland* ]]; then
        hyprctl dispatch 'hl.dsp.focus({window="class:herdr-app"})' >/dev/null 2>&1 || true
    fi
}

# Name and show a tab Herdr has adopted from a labelled terminal. It picks
# the terminal up a moment after it starts, so wait briefly for the tab;
# renaming it is also how we know it exists.
show_tab() {
    local tab_ref="$1" title="$2"

    for _ in {1..40}; do
        if herdr-app 'do' tab.rename --id "$tab_ref" --name "$title" >/dev/null 2>&1; then
            # tab.select also shows the tab's space.
            herdr-app 'do' tab.select --id "$tab_ref" >/dev/null 2>&1
            return
        fi
        sleep 0.05
    done
}

# Start <app> (or a shell when empty) as the tab's own terminal, with no shell
# around it, so the tab closes when the program exits. Herdr adopts a
# terminal labelled with a space and tab, creating either when the id is new.
start_tab() {
    local space_id="$1" cwd="$2" tab_id="$3" app="$4"
    local machine="" space_label output
    local -a run_args=(--bg --no-parent)

    space_label="${space_id##*/}"
    [[ $space_id == */* ]] && machine="${space_id%%/*}"

    [[ -n $machine ]] && run_args+=(--on "$machine")
    [[ -n $cwd ]] && run_args+=(--cwd "$cwd")
    run_args+=(
        --label "herdr.space=$space_label"
        --label "herdr.tab=$tab_id"
    )
    [[ -n $app ]] && run_args+=(-- "$app")

    if ! output=$(hc run "${run_args[@]}" 2>&1); then
        echo "herdr-cli: could not start ${app:-a shell}" >&2
        [[ -n $output ]] && printf '%s\n' "$output" >&2
        return 1
    fi
}

open_tab() {
    local title="$1" app="${2:-}"
    local status spaces_json space_id tab_label focused_pane cwd terminal label existing_tab tab_id tab_ref

    if ! status=$(herdr-app status); then
        echo "herdr-cli: could not read Herdr's state" >&2
        return 1
    fi
    space_id=$(jq -r '.space // empty' <<<"$status")
    tab_label=$(jq -r '.tab // empty' <<<"$status")
    focused_pane=$(jq -r '.focused_pane // empty' <<<"$status")
    spaces_json=$(herdr-app ls 2>/dev/null || printf '{"spaces":[]}')

    if [[ -n $space_id ]]; then
        terminal=$(jq -r --arg space "$space_id" --arg tab "$tab_label" --arg pane "$focused_pane" '
            .spaces[]? | select(.id == $space)
            | .tabs[]? | select(.id == $tab)
            | .terminals[]? | select(.pane == $pane)
            | .terminal // empty
        ' <<<"$spaces_json" | head -n 1)
        if [[ -n $terminal ]]; then
            cwd=$(hc get "$terminal" --json 2>/dev/null | jq -r '.cwd // empty')
        fi
        if [[ -z ${cwd:-} ]]; then
            for label in "herdr.tab=${tab_label##*/}" "herdr.space=${space_id##*/}"; do
                cwd=$(hc ls --json --label "$label" 2>/dev/null \
                    | jq -r '.terminals[0].cwd // empty')
                [[ -n $cwd ]] && break
            done
        fi
    else
        # No space open: the labelled terminal makes one, named like Herdr's.
        space_id="sp$(tr -d '-' </proc/sys/kernel/random/uuid)"
        cwd="$HOME"
    fi

    existing_tab=$(jq -r --arg space "$space_id" --arg name "$title" '
        .spaces[]? | select(.id == $space)
        | .tabs[]? | select(.name == $name)
        | .id // empty
    ' <<<"$spaces_json" | head -n 1)

    if [[ -n $existing_tab ]]; then
        tab_ref="$existing_tab"
        [[ $space_id == */* ]] && tab_ref="${space_id%%/*}/$existing_tab"
        herdr-app 'do' tab.select --id "$tab_ref" >/dev/null 2>&1
        return
    fi

    tab_id="t$(printf '%s\n%s\n' "$space_id" "$title" | sha256sum | cut -c1-32)"
    tab_ref="$tab_id"
    [[ $space_id == */* ]] && tab_ref="${space_id%%/*}/$tab_id"

    start_tab "$space_id" "$cwd" "$tab_id" "$app" || return
    show_tab "$tab_ref" "$title"
}

main() {
    # One herdr-cli at a time, so rapid presses cannot launch Herdr twice.
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/herdr-cli.lock"
    flock -n 9 || exit 0

    case ${1:-} in
        picker)
            [[ $# -eq 1 ]] || { usage >&2; exit 1; }
            ensure_herdr || exit 1
            herdr-app 'do' mod.open:picker
            ;;
        app)
            [[ $# -eq 2 && -n ${2:-} ]] || { usage >&2; exit 1; }
            ensure_herdr || exit 1
            open_tab "$2" "$2"
            ;;
        shell)
            [[ $# -eq 1 ]] || { usage >&2; exit 1; }
            ensure_herdr || exit 1
            open_tab terminal
            ;;
        *)
            usage >&2
            exit 1
            ;;
    esac
}

main "$@"
