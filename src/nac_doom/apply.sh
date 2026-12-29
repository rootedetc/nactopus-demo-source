#!/bin/sh
set -eu
test -f state/requested || exit 0
case ${NACTOPUS_CONFIG:-} in /*) ;; *) exit 1 ;; esac
test -s "$NACTOPUS_CONFIG"
umask 022
root_dir=${NACTOPUS_ROOT:-/opt/nactopus}
proc_dir=${NACTOPUS_PROC:-/proc}
if [ "$root_dir" = /opt/nactopus ]; then
    real_sys=1
    app=${NAC_DOOM_APP_LINK:-/opt/nac-doom}
    units=${NAC_DOOM_SYSTEMD_DIR:-/etc/systemd/system}
else
    real_sys=0
    app=${NAC_DOOM_APP_LINK:-$root_dir/opt/nac-doom}
    units=${NAC_DOOM_SYSTEMD_DIR:-$root_dir/etc/systemd/system}
fi
wants=$units/oip-cpi-mandatory.target.wants
target=$(pwd -P)/payload
unit=nac-doomd.service

root_ro() {
    awk '$2=="/" {o=$4} END {exit o !~ /(^|,)ro(,|$)/}' "$proc_dir/mounts" 2>/dev/null
}
orig_ro=0
if [ "$real_sys" = 1 ] && [ "$units" = /etc/systemd/system ] && root_ro; then
    orig_ro=1
fi
restore_root() {
    [ "$orig_ro" = 1 ] || return 0
    root_ro && return 0
    sync
    mount -o remount,ro / >/dev/null 2>&1 || echo "nac-doom: warning: could not restore read-only /" >&2
}
cleanup() {
    rm -f state/settings.tmp
    restore_root
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

cat "$NACTOPUS_CONFIG" > state/settings.tmp
mv -f state/settings.tmp state/settings.json

ensure_link() {
    if [ -L "$2" ]; then
        test "$(readlink "$2")" = "$1"
    else
        test ! -e "$2"
        ln -s "$1" "$2"
    fi
}

mkdir -p "$(dirname "$app")"
ensure_link "$target" "$app"

test -s "$target/system/$unit"
if [ "$orig_ro" = 1 ] && root_ro; then
    mount -o remount,rw /
fi
mkdir -p "$wants"
ensure_link "$target/system/$unit" "$units/$unit"
ensure_link "$units/$unit" "$wants/$unit"
if [ "$orig_ro" = 1 ]; then
    sync
    restore_root
fi
if [ "$real_sys" = 1 ] && command -v systemctl >/dev/null 2>&1; then
    systemctl daemon-reload >/dev/null 2>&1 || :
fi
touch state/enabled
