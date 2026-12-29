#!/bin/sh
# Optional audio: a future PCM backend can feed aplay/paplay on a verified
# media route. Never change the system default or interrupt warning audio.
set -eu
umask 022
base=/opt/nac-doom
run=/tmp/nac-doom
export NAC_DOOM_RUN_DIR=$run
parked_only=true
parked_hook=$base/system/is-parked
if [ -f "$base/nac-doom.conf" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ''|'#'*) ;;
            parked_only=true|parked_only=false) parked_only=${line#*=} ;;
            parked_hook=/*) parked_hook=${line#*=} ;;
            *) echo "Invalid nac-doom.conf" >&2; exit 1 ;;
        esac
    done < "$base/nac-doom.conf"
fi
parked() {
    [ "$parked_only" = false ] || {
        [ -x "$parked_hook" ] && "$parked_hook"
    }
}
# Require a fresh directory. Never follow pre-existing paths in shared /tmp.
mkdir -m 755 "$run"
pid=
stop_game() {
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || :
        n=0
        while kill -0 "$pid" 2>/dev/null && [ "$n" -lt 10 ]; do
            usleep 100000
            n=$((n+1))
        done
        kill -KILL "$pid" 2>/dev/null || :
        wait "$pid" 2>/dev/null || :
        pid=
    fi
    rm -f "$run"/state.json* "$run"/frame_[01].bmp
}
cleanup() {
    trap '' HUP INT TERM
    stop_game
    rm -rf "$run"
}
trap cleanup EXIT
trap 'exit 0' HUP INT TERM
for f in req keys cmd; do
    : > "$run/$f"
    chown stdOVIPuser:stdOVIP "$run/$f"
    chmod 600 "$run/$f"
done
start_game() {
    [ -z "$pid" ] || return 0
    if ! parked; then echo 'Parking unconfirmed' >&2; return 0; fi
    for wad in "$base/wad/doom1.wad" "$base/wad/freedoom1.wad"; do
        if [ -s "$wad" ]; then
            (cd "$run" && HOME=$run exec "$base/bin/nac-doom" -iwad "$wad") &
            pid=$!
            return 0
        fi
    done
    echo 'Missing IWAD' >&2
}
while :; do
    if [ -n "$pid" ] && { ! kill -0 "$pid" 2>/dev/null || ! parked; }; then
        stop_game
    fi
    if [ -s "$run/req" ]; then
        action=
        IFS= read -r action < "$run/req" || :
        if [ -n "$action" ]; then
            : > "$run/req"
            case "$action" in
                START) start_game ;;
                STOP) stop_game ;;
            esac
        fi
    fi
    usleep 100000
done
