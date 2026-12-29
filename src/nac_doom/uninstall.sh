#!/bin/sh
set -eu
sh ./disable.sh
rm -f state/settings.json state/settings.tmp
if [ -d state ]; then rmdir state; fi
