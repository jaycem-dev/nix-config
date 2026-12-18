#!/usr/bin/env bash

export LC_ALL=C

case "$#:${1:-}" in
    1:up) direction=+ ;;
    1:down) direction=- ;;
    *) printf 'Usage: brightness-osd {up|down}\n' >&2; exit 2 ;;
esac

present_brightness() {
    [[ $1 =~ ^[0-9]+$ && $2 =~ ^[0-9]+$ ]] || return 0
    local level=$((10#$1)) maximum=$((10#$2)) percentage
    (( maximum > 0 && level <= maximum )) || return 0

    percentage=$(((level * 100 + maximum / 2) / maximum))
    notify-send --app-name="Desktop OSD" --category=osd \
        --hint=string:x-canonical-private-synchronous:osd \
        --hint="int:value:$percentage" "󰃠  $percentage%" || true
}

adjust_backlight() {
    local status level maximum
    status=$(brightnessctl --class=backlight --machine-readable --exponent=4 --min-value=2 set "5%$direction" 2>/dev/null) || return 1
    # The reported percentage uses the adjustment curve; display the raw level instead.
    IFS=, read -r _ _ level _ maximum <<< "$status"
    present_brightness "$level" "$maximum"
}

adjust_external() {
    local status
    # TODO: Detect and adjust each DDC/CI display if multiple monitors are connected.
    ddcutil --sleep-multiplier 0.1 setvcp 10 "$direction" 10 >/dev/null 2>&1 || return 1
    status=$(ddcutil --sleep-multiplier 0.1 --terse getvcp 10 2>/dev/null) || return 0
    [[ $status =~ ^VCP[[:blank:]]+10[[:blank:]]+C[[:blank:]]+([0-9]+)[[:blank:]]+([0-9]+)$ ]] || return 0
    present_brightness "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
}

adjust_backlight || adjust_external || {
    notify-send --urgency=critical 'Brightness adjustment failed' 'Could not adjust the built-in backlight or external monitor.'
    exit 1
}
