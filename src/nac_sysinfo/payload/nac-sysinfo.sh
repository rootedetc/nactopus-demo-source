#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
collect_uptime="true"
detail_level="basic"
sample_interval="30"
if [ -r "$STATE_DIR/collect_uptime" ]; then
    collect_uptime=$(cat "$STATE_DIR/collect_uptime")
fi
if [ -r "$STATE_DIR/detail_level" ]; then
    detail_level=$(cat "$STATE_DIR/detail_level")
fi
if [ -r "$STATE_DIR/sample_interval" ]; then
    sample_interval=$(cat "$STATE_DIR/sample_interval")
fi
printf 'collect_uptime=%s\n' "$collect_uptime"
printf 'detail_level=%s\n' "$detail_level"
printf 'sample_interval=%s\n' "$sample_interval"
if [ "$collect_uptime" = "true" ] && [ -r /proc/uptime ]; then
    printf 'uptime=%s\n' "$(cat /proc/uptime)"
fi
if [ "$detail_level" = "full" ]; then
    printf 'uname=%s\n' "$(uname -a)"
fi
exit 0
