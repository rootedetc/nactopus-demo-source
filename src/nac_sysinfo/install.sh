#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
mkdir -p "$STATE_DIR"
if [ -f payload/nac-sysinfo.sh ]; then
    chmod 755 payload/nac-sysinfo.sh
fi
exit 0
