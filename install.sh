#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<EOF
Usage: ${0##*/} <host>

Switch to the NixOS configuration and activate its standalone Home Manager profile.
EOF
}

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [[ ${1:-} == -h || ${1:-} == --help ]]; then
    usage
    exit 0
fi

if (($# != 1)); then
    usage >&2
    exit 2
fi

host=$1
if [[ ! -d $repo/hosts/$host ]]; then
    echo "error: unknown host '$host'" >&2
    printf 'Available hosts:' >&2
    for path in "$repo"/hosts/*/; do
        path=${path%/}
        printf ' %s' "${path##*/}"
    done
    printf '\n' >&2
    exit 2
fi

if ((EUID == 0)); then
    echo "error: run as your user, not root; nh will request sudo" >&2
    exit 1
fi

# NixOS installation media does not enable flakes by default.
if [[ -n ${NIX_CONFIG:-} ]]; then
    NIX_CONFIG+=$'\n'
fi
NIX_CONFIG+="extra-experimental-features = nix-command flakes"
export NIX_CONFIG

cd "$repo"
nix run nixpkgs#nh -- os switch --accept-flake-config ".#$host"

nix run nixpkgs#nh -- home switch --accept-flake-config --backup-extension backup ".#jay@$host"
