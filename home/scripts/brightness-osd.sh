#!/usr/bin/env bash

export LC_ALL=C

case "$#:${1:-}" in
    1:up) direction=+ ;;
    1:down) direction=- ;;
    *) printf 'Usage: brightness-osd {up|down}\n' >&2; exit 2 ;;
esac

present_brightness() {
    qs -c custom ipc call brightness present "$percentage" "$level" >/dev/null || true
}

osd_shown=false
if status=$(brightnessctl --class=backlight --machine-readable --exponent=4 --min-value=2 set "5%$direction" 2>/dev/null); then
    IFS=, read -r _ _ level percentage _ <<< "$status"
    percentage=${percentage%\%}

    if [[ $percentage =~ ^[0-9]+$ && $level =~ ^[0-9]+$ ]]; then
        present_brightness
        osd_shown=true
    fi
fi

# TODO: Detect and adjust each DDC/CI display if multiple monitors are connected.
ddcutil --sleep-multiplier 0.1 setvcp 10 "$direction" 10 >/dev/null 2>&1 || exit 0
[[ $osd_shown == false ]] || exit 0

status=$(ddcutil --sleep-multiplier 0.1 --terse getvcp 10 2>/dev/null) || exit 0
[[ $status =~ ^VCP[[:blank:]]+10[[:blank:]]+C[[:blank:]]+([0-9]+)[[:blank:]]+([0-9]+)$ ]] || exit 0

level=$((10#${BASH_REMATCH[1]}))
maximum=$((10#${BASH_REMATCH[2]}))
(( maximum > 0 && level <= maximum )) || exit 0
percentage=$((level * 100 / maximum))
present_brightness
