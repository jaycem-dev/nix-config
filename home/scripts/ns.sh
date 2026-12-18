title="NixOS system switch"

# Elevate nh itself so long builds don't depend on sudo's credential timeout.
if sudo --preserve-env=NH_OS_FLAKE,NH_FLAKE,NH_FILE,NH_ATTRP -- \
    "$(command -v nh)" os switch --bypass-root-check --accept-flake-config "$@"; then
    notify-send --app-name="NixOS" "$title" "Succeeded." || true
else
    status=$?
    notify-send --app-name="NixOS" --urgency=critical \
        "$title" "Failed (exit code $status). See the terminal for details." || true
    exit "$status"
fi
