#!/usr/bin/env bash
set -euo pipefail

CACHE=~/.local/share/wallhue
SOCK=/tmp/mpv-socket
mkdir -p "$CACHE"

log() { echo "$(date +%T) $*" >> "$CACHE/log"; }

# usage: mpv_cmd '["set_property","speed",3]'
mpv_cmd() { echo "{\"command\":$1}" | socat -t0.2 - "$SOCK"; }

get_res() {
    hyprctl monitors -j | jq -r '.[0] | "\(.width):\(.height)"'
}

render() {
    local img=$1 out=$2 dur=$3 sat=$4 res=$5
    local tmp="$out.part.mp4"

    ffmpeg -v error -y -framerate 24 -loop 1 -i "$img" -t "$dur" \
        -vf "scale=$res:force_original_aspect_ratio=increase,crop=$res,hue=h=360*t/$dur:s=$sat,format=yuv420p" \
        -c:v libx264 -crf 20 -preset veryfast "$tmp"

    mv "$tmp" "$out"
}

start_player() {
    local video=$1 speed=$2

    pkill -x mpvpaper || true
    rm -f "$SOCK"

    nohup mpvpaper -p \
        -o "no-audio loop hwdec=auto speed=$speed input-ipc-server=$SOCK" \
        ALL "$video" >/dev/null 2>&1 &
    disown
}

cmd_set() {
    local img name sat=1.2 dur=60 speed=1 res key base video conf

    log "set $1"
    img=$(realpath "$1")
    res=$(get_res)

    name=$(basename "$img")
    name=${name%.*}
    name=${name//[^A-Za-z0-9._-]/_}

    key=$(printf '%s|%s|%s|%s' "$img" "$sat" "$dur" "$res" | sha256sum | cut -c1-16)

    base="$CACHE/${name}-${key:0:8}"
    video="$base.mp4"
    conf="$base.conf"

    if [[ -f $conf ]]; then
        source "$conf"
    fi

    if [[ ! -f $video ]]; then
        notify-send "wallhue" "Rendering $name..."
        log "rendering $video"
        render "$img" "$video" "$dur" "$sat" "$res"
        notify-send "wallhue" "Video ready: $name"
    fi

    ln -sf "$video" "$CACHE/current.mp4"
    echo "$base" > "$CACHE/current"

    log "playing $video at speed $speed"
    start_player "$video" "$speed"
}

cmd_speed() {
    local speed=$1 base conf

    if [[ ! $speed =~ ^[0-9]*\.?[0-9]+$ ]]; then
        echo "speed must be a positive number, got: $speed" >&2
        exit 1
    fi

    if [[ ! -f $CACHE/current ]]; then
        echo "no wallpaper set yet, run: wallhue set <img>" >&2
        exit 1
    fi

    base=$(<"$CACHE/current")
    conf="$base.conf"

    echo "speed=$speed" > "$conf"
    log "speed $speed saved to $conf"

    if ! mpv_cmd "[\"set_property\",\"speed\",$speed]" >/dev/null; then
        echo "saved, but mpvpaper isn't running; it applies on next set" >&2
    fi
}

case "${1:-}" in
    set)   cmd_set "${2:?need image path}" ;;
    speed) cmd_speed "${2:?need a number}" ;;
    pause) mpv_cmd '["cycle","pause"]' >/dev/null ;;
    *)     echo "usage: wallhue {set <img>|speed <n>|pause}" >&2; exit 1 ;;
esac
