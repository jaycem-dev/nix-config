#!/usr/bin/env bash

case "$#:${1:-}" in
    1:up) direction=+ ;;
    1:down) direction=- ;;
    *) printf 'Usage: brightness-osd {up|down}\n' >&2; exit 2 ;;
esac

brightnessctl --class=backlight --quiet --exponent=4 --min-value=2 set "5%$direction"

status=$(brightnessctl --class=backlight --machine-readable info)
IFS=, read -r _ _ level percentage _ <<< "$status"
percentage=${percentage%\%}

if [[ $percentage =~ ^[0-9]+$ && $level =~ ^[0-9]+$ ]]; then
    qs -c custom ipc call brightness present "$percentage" "$level" >/dev/null || true
fi
