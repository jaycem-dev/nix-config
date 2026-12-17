#!/usr/bin/env bash

export LC_ALL=C

case "$#:${1:-}" in
    1:up) direction=+ ;;
    1:down) direction=- ;;
    *) printf 'Usage: brightness-osd {up|down}\n' >&2; exit 2 ;;
esac

present_brightness() {
    local percentage=$1
    if [[ $percentage =~ ^[0-9]+$ ]]; then
        notify-send --app-name="Desktop OSD" --category=osd \
            --hint=string:x-canonical-private-synchronous:osd \
            --hint="int:value:$percentage" "󰃠 $percentage%" || true
    fi
    exit 0
}

adjust_backlight() {
    local status percentage
    status=$(brightnessctl --class=backlight --machine-readable --exponent=4 --min-value=2 set "5%$direction" 2>/dev/null) || return 1
    IFS=, read -r _ _ _ percentage _ <<< "$status"
    present_brightness "${percentage%\%}"
}

adjust_external() {
    local status level maximum
    # TODO: Detect and adjust each DDC/CI display if multiple monitors are connected.
    ddcutil --sleep-multiplier 0.1 setvcp 10 "$direction" 10 >/dev/null 2>&1 || return 1
    status=$(ddcutil --sleep-multiplier 0.1 --terse getvcp 10 2>/dev/null) || exit 0
    [[ $status =~ ^VCP[[:blank:]]+10[[:blank:]]+C[[:blank:]]+([0-9]+)[[:blank:]]+([0-9]+)$ ]] || exit 0

    level=$((10#${BASH_REMATCH[1]}))
    maximum=$((10#${BASH_REMATCH[2]}))
    (( maximum > 0 && level <= maximum )) || exit 0
    present_brightness "$((level * 100 / maximum))"
}

adjust_backlight || adjust_external || {
    notify-send --urgency=critical 'Brightness adjustment failed' 'Could not adjust the built-in backlight or external monitor.'
    exit 1
}
