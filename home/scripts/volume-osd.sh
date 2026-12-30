#!/usr/bin/env bash

export LC_ALL=C

case "$#:${1:-}" in
    1:up) wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ || exit 1 ;;
    1:down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- || exit 1 ;;
    1:mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle || exit 1 ;;
    0:) ;; # Show the current level after an external change, such as mute.
    *) printf 'Usage: volume-osd [up|down|mute]\n' >&2; exit 2 ;;
esac

volume=$(pactl get-sink-volume @DEFAULT_SINK@) || exit 1
mute=$(pactl get-sink-mute @DEFAULT_SINK@) || exit 1
[[ $volume =~ ([0-9]+)% ]] || exit 0
percentage=${BASH_REMATCH[1]}
icon="󰕾"
progress=$percentage
if [[ $mute == "Mute: yes" ]]; then
    icon="󰝟"
    progress=0
fi

notify-send --app-name="Desktop OSD" --category=osd \
    --hint=string:x-canonical-private-synchronous:osd \
    --hint="int:value:$progress" "$icon  $percentage%" || true
