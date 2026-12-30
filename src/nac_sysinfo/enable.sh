#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
mkdir -p "$STATE_DIR"
printf '%s\n' "1" > "$STATE_DIR/active"
exit 0
