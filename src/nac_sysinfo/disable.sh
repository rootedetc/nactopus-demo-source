#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
rm -f "$STATE_DIR/active" "$STATE_DIR/collect_uptime" "$STATE_DIR/detail_level" "$STATE_DIR/sample_interval"
exit 0
