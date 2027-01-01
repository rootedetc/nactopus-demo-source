#!/bin/sh
# Nactopus package hook: clean up package-owned recovery state.
set -eu
cd "$(dirname -- "$0")"
rm -rf .state
exit 0
