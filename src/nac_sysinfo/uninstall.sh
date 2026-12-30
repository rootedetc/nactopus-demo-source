#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
rm -rf "$STATE_DIR"
exit 0
