#!/bin/sh
set -eu
rm -f state/enabled state/requested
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

owned() {
    [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]
}
root_ro() {
    awk '$2=="/" {o=$4} END {exit o !~ /(^|,)ro(,|$)/}' "$proc_dir/mounts" 2>/dev/null
}

need_units=0
for unit in nac-doomd.service nac-doom-overlay.service; do
    if owned "$target/system/$unit" "$units/$unit"; then
        need_units=1
    fi
done

orig_ro=0
restore_root() {
    [ "$orig_ro" = 1 ] || return 0
    root_ro && return 0
    sync
    mount -o remount,ro / >/dev/null 2>&1 || echo "nac-doom: warning: could not restore read-only /" >&2
}
trap restore_root EXIT
trap 'exit 1' HUP INT TERM

if [ "$need_units" = 1 ]; then
    if [ "$real_sys" = 1 ] && command -v systemctl >/dev/null 2>&1; then
        for unit in nac-doomd.service nac-doom-overlay.service; do
            if owned "$target/system/$unit" "$units/$unit"; then
                if systemctl is-active --quiet "$unit" 2>/dev/null; then
                    systemctl stop "$unit" >/dev/null 2>&1 || :
                fi
            fi
        done
    fi
    if [ "$real_sys" = 1 ] && [ "$units" = /etc/systemd/system ] && root_ro; then
        orig_ro=1
        mount -o remount,rw /
    fi
    for unit in nac-doomd.service nac-doom-overlay.service; do
        if owned "$target/system/$unit" "$units/$unit"; then
            if owned "$units/$unit" "$wants/$unit"; then
                rm -f "$wants/$unit"
            fi
            rm -f "$units/$unit"
        fi
    done
    if [ "$orig_ro" = 1 ]; then
        sync
        restore_root
    fi
    if [ "$real_sys" = 1 ] && command -v systemctl >/dev/null 2>&1; then
        systemctl daemon-reload >/dev/null 2>&1 || :
    fi
fi

if owned "$target" "$app"; then
    rm -f "$app"
fi
