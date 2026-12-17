#!/usr/bin/env bash
declare -A items=(
    [lock]=" Lock"
    [suspend]=" Suspend"
    [reboot]=" Reboot"
    [shutdown]=" Shutdown"
)

selected=$(printf '%s\n' "${items[@]}" | fuzzel --dmenu) || exit 0

if [[ -n "$selected" ]]; then
    for key in "${!items[@]}"; do
        if [[ "${items[$key]}" == "$selected" ]]; then
            case $key in
            lock)
                hyprlock
                ;;
            suspend)
                systemctl suspend
                ;;
            reboot)
                shutdown -r now
                ;;
            shutdown)
                shutdown now
                ;;
            esac
            break
        fi
    done
fi
