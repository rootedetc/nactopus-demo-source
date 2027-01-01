#!/bin/sh
# Nactopus package hook: no system changes at install time.
set -eu
cd "$(dirname -- "$0")"
[ -d payload/HRV ] || { echo 'payload/HRV missing' >&2; exit 1; }
exit 0
