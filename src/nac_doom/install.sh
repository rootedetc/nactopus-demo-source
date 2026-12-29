#!/bin/sh
set -eu
umask 022
test -s payload/bin/nac-doom
chmod 755 payload/bin/nac-doom
for script in payload/system/nac-doomd.sh payload/system/overlay.sh payload/system/is-parked; do
    if [ -f "$script" ]; then chmod 755 "$script"; fi
done
test -s payload/qml/DoomApp.qml
mkdir -p state
sh ./disable.sh
