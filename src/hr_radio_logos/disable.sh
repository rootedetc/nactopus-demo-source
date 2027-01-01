#!/bin/sh
# Nactopus package hook: remove only files created by apply.sh.
set -eu

PKG=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$PKG"

LOGOS=${NACTOPUS_STATION_LOGOS:-}
if [ -z "$LOGOS" ]; then
    if [ -d /media/datastore/radio/stationLogos ]; then
        LOGOS=/media/datastore/radio/stationLogos
    elif [ -d /mnt/mmc_ovip/media/datastore/radio/stationLogos ]; then
        LOGOS=/mnt/mmc_ovip/media/datastore/radio/stationLogos
    else
        echo 'stationLogos directory not found' >&2
        exit 1
    fi
fi

REMOUNT=${NACTOPUS_HR_REMOUNT:-/usr/bin/ovip-ssw-remount-eMMC.sh}
SKIP_REMOUNT=${NACTOPUS_HR_SKIP_REMOUNT:-0}
STATE="$PKG/.state"
CREATED="$STATE/created.list"

if [ ! -f "$CREATED" ]; then
    echo 'nothing to remove'
    exit 0
fi

remount_rw() {
    [ "$SKIP_REMOUNT" = 1 ] && return 0
    if [ -x "$REMOUNT" ]; then
        "$REMOUNT" RORW >/dev/null 2>&1 || return 1
    else
        mount -o remount,rw /mnt/mmc_ovip >/dev/null 2>&1 || true
        mount -o remount,bind,rw /media/datastore >/dev/null 2>&1 || true
    fi
}
remount_ro() {
    [ "$SKIP_REMOUNT" = 1 ] && return 0
    if [ -x "$REMOUNT" ]; then
        "$REMOUNT" RWRO >/dev/null 2>&1 || true
    else
        mount -o remount,bind,ro /media/datastore >/dev/null 2>&1 || true
        mount -o remount,ro /mnt/mmc_ovip >/dev/null 2>&1 || true
    fi
}
if [ "$SKIP_REMOUNT" != 1 ] && [ "$(id -u)" != 0 ]; then
    echo 'disable.sh must run as root' >&2
    exit 1
fi

cleanup() {
    rc=$?
    remount_ro || true
    exit "$rc"
}
trap cleanup EXIT HUP INT TERM

remount_rw || { echo 'failed to remount eMMC read-write' >&2; exit 1; }
removed=0
while IFS= read -r name; do
    case $name in ''|*/*|*..*) continue ;; esac
    dest="$LOGOS/HRV/$name"
    if [ -f "$dest" ]; then
        rm -f "$dest" || { echo "failed to remove $name" >&2; exit 1; }
        removed=$((removed + 1))
    fi
done < "$CREATED"
rmdir "$LOGOS/HRV" 2>/dev/null || true
sync || true
rm -f "$CREATED"
echo "HRV radio logos: removed $removed"
exit 0
