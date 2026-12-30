#!/bin/sh
set -eu
STATE_DIR="${NACTOPUS_ROOT:-/opt/nactopus}/state/nac_sysinfo"
mkdir -p "$STATE_DIR"
JQ="${NACTOPUS_JQ:-/opt/nactopus/bin/jq}"
if [ ! -x "$JQ" ]; then
    JQ=jq
fi
collect_uptime="true"
detail_level="basic"
sample_interval="30"
if [ -n "${NACTOPUS_CONFIG:-}" ] && [ -r "$NACTOPUS_CONFIG" ]; then
    collect_uptime=$("$JQ" -r 'if .collect_uptime == false then "false" else "true" end' "$NACTOPUS_CONFIG")
    detail_level=$("$JQ" -r '.detail_level // "basic"' "$NACTOPUS_CONFIG")
    sample_interval=$("$JQ" -r '.sample_interval // 30' "$NACTOPUS_CONFIG")
fi
printf '%s\n' "$collect_uptime" > "$STATE_DIR/collect_uptime"
printf '%s\n' "$detail_level" > "$STATE_DIR/detail_level"
printf '%s\n' "$sample_interval" > "$STATE_DIR/sample_interval"
exit 0
