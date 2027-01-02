#!/usr/bin/env bash
# Recursively find MP4/MKV files whose first H.264 sample is Annex-B framed,
# which breaks Plex's HLS remux (ffmpeg fails to insert h264_mp4toannexb
# and emits segments without SPS/PPS). Fix each affected file with a
# lossless remux that rewrites the samples in length-prefixed form.

tmp=
self=$(readlink -f -- "$0")
keepalive_pid=
dir=
checked=0
fixed=0
failed=0

cleanup() {
    if [[ -n $keepalive_pid ]]; then
        kill "$keepalive_pid" 2>/dev/null || true
        wait "$keepalive_pid" 2>/dev/null || true
    fi
    if [[ -n $tmp ]]; then
        rm -f -- "$tmp"
    fi
}
trap cleanup EXIT

# True when ffmpeg's MPEG-TS muxer rejects the first video packets, which
# happens when an Annex-B start code in the first sample suppresses the
# automatic h264_mp4toannexb bitstream filter.
is_affected() {
    local file=$1
    local output

    output=$(ffmpeg -nostdin -v warning -i "$file" -map 0:v:0 -c copy \
        -frames:v 48 -f mpegts - 2>&1 >/dev/null || true)
    [[ $output == *"startcode missing"* ]]
}

fix_file() {
    local file=$1
    local dir ext
    local -a args

    dir=$(dirname "$file")
    ext=${file##*.}
    ext=${ext,,}

    tmp=$(mktemp --tmpdir="$dir" --suffix=".$ext" .plex-video-fix.XXXXXX) || {
        echo "error: cannot create temp file in $dir" >&2
        return 1
    }

    args=(-nostdin -v error -y -i "$file" -map 0 -c copy
        -bsf:v h264_mp4toannexb)
    if [[ $ext != mkv ]]; then
        args+=(-movflags +faststart)
    fi
    args+=("$tmp")

    if ! ffmpeg "${args[@]}"; then
        rm -f -- "$tmp"
        tmp=
        echo "error: failed to remux: $file" >&2
        return 1
    fi

    if is_affected "$tmp"; then
        rm -f -- "$tmp"
        tmp=
        echo "error: remuxed file still fails check: $file" >&2
        return 1
    fi

    chmod --reference="$file" "$tmp"
    chown --reference="$file" "$tmp" 2>/dev/null || true
    mv -f -- "$tmp" "$file"
    tmp=
}

usage() {
    cat <<EOF
Usage: ${0##*/} <dir>

Recursively scan <dir> for MP4/MKV videos that Plex cannot stream properly
and repair only the ones that need it.

Some videos are packaged in a way that works when played directly (for
example in Jellyfin), but breaks when Plex converts them for streaming, so
players like Roku hang while buffering. The repair is a fast, lossless
repackaging of the file: video, audio and subtitle tracks are copied as-is
with no quality loss and no re-encoding.

Reading and checking is done as your user; sudo is only used to replace
affected files, and its timestamp is refreshed so the password is requested
at most once.

Options:
  -h, --help  Show this help and exit.
EOF
}

usage_error() {
    echo "error: $1" >&2
    echo >&2
    usage >&2
    exit 2
}

start_sudo_keepalive() {
    if [[ -n $keepalive_pid ]]; then
        return 0
    fi

    if ! sudo -v; then
        echo "error: sudo is required to replace files, but authentication failed" >&2
        exit 1
    fi

    (
        trap - EXIT
        while sudo -n true 2>/dev/null; do
            sleep 50
        done
    ) &
    keepalive_pid=$!
}

# Fix a file directly when possible; otherwise run just the fix in a root
# subprocess so the scan stays unprivileged. The keepalive above means sudo
# prompts at most once for the whole run.
fix_path() {
    local file=$1 dir

    dir=$(dirname "$file")
    if ((EUID == 0)) || [[ -w $dir && -O $file ]]; then
        fix_file "$file"
        return
    fi

    start_sudo_keepalive
    sudo -- "$self" --fix-file "$file"
}

# Internal entry point used by fix_path to run a single fix under sudo.
if [[ ${1:-} == --fix-file ]]; then
    if (($# != 2)); then
        echo "error: --fix-file requires exactly one path" >&2
        exit 2
    fi
    if ((EUID != 0)); then
        echo "error: --fix-file must run as root" >&2
        exit 1
    fi
    fix_file "$2"
    exit
fi

case ${1:-} in
    -h | --help)
        usage
        exit 0
        ;;
esac

if (($# != 1)) || [[ ! -d ${1:-} ]]; then
    usage_error "expected exactly one existing directory"
fi

dir=$1

while IFS= read -r -d '' file; do
    checked=$((checked + 1))
    if ! is_affected "$file"; then
        continue
    fi

    echo "fixing: $file"
    if fix_path "$file"; then
        fixed=$((fixed + 1))
        echo "fixed: $file"
    else
        failed=$((failed + 1))
    fi
done < <(fd --type f --extension mp4 --extension m4v --extension mkv --print0 . "$dir")

printf 'Scanned %d file(s): fixed %d, failed %d\n' "$checked" "$fixed" "$failed"
((failed == 0))
