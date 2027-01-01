#!/bin/sh
# Nactopus package hook: add Croatian (HRV) station logos to the NAC.
#
# Contract: POSIX shell, offline, idempotent, no reboot. Existing files are
# never overwritten (factory-safe); only new files are added and recorded so
# disable.sh can remove exactly those files later.
set -eu

PKG=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$PKG"
[ -d payload/HRV ] || { echo 'payload/HRV missing' >&2; exit 1; }

# Optional overrides are for host/CI testing only.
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
mkdir -p "$STATE"
CREATED="$STATE/created.list"
: >> "$CREATED"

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
    echo 'apply.sh must run as root' >&2
    exit 1
fi

cleanup() {
    rc=$?
    remount_ro || true
    exit "$rc"
}
trap cleanup EXIT HUP INT TERM

remount_rw || { echo 'failed to remount eMMC read-write' >&2; exit 1; }
mkdir -p "$LOGOS/HRV"

copied=0
skipped=0
for src in payload/HRV/*.png payload/HRV/*.tga; do
    [ -f "$src" ] || continue
    name=${src##*/}
    dest="$LOGOS/HRV/$name"
    if [ -e "$dest" ]; then
        skipped=$((skipped + 1))
        continue
    fi
    if ! grep -qxF "$name" "$CREATED" 2>/dev/null; then
        printf '%s\n' "$name" >> "$CREATED"
    fi
    cp -p "$src" "$dest" || { echo "failed to copy $name" >&2; exit 1; }
    copied=$((copied + 1))
done
sync || true
echo "HRV radio logos: copied $copied, skipped existing $skipped"
exit 0
