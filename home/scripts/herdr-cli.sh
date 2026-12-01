#!/usr/bin/env bash

usage() {
    cat <<'EOF'
Usage: herdr-cli <command>

Commands:
  picker    Toggle the picker mod (starts Herdr if needed)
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

main() {
    # One herdr-cli at a time, so rapid presses cannot launch Herdr twice.
    exec 9>"${XDG_RUNTIME_DIR:-/tmp}/herdr-cli.lock"
    flock -n 9 || exit 0

    if [[ ${1:-} == picker ]]; then
        ensure_herdr || exit 1
        herdr-app 'do' "mod.open:picker"
    else
        usage >&2
        exit 1
    fi
}

main "$@"
