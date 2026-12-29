#!/bin/sh
set -eu
pages=/opt/nac-doom/pages
name=INTERNET_0006SkinLogic.qml
place=Conn/Internet/qml/InternetHMILib/$name
target=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/$place
source=$pages/$name
stock=0a06510926c00a3d4c36e57f58a03e47
digest() {
    result=$(md5sum "$1") || return 1
    printf '%s\n' "${result%% *}"
}
mounted() { grep -Fq " $target " /proc/mounts; }
detach() {
    mounted || return 0
    if [ ! -f "$source" ] || ! [ "$source" -ef "$target" ]; then
        return 0
    fi
    umount "$target" || umount -l "$target"
}
case ${1:-} in
    stop) detach; exit 0 ;;
    start|check) ;;
    *) exit 2 ;;
esac
if [ ! -s "$source" ] || [ ! -s "$pages/pages.txt" ]; then
    echo "nac-doom overlay: no pages/ overlay present; skipping" >&2
    exit 0
fi
if [ -s /opt/nactopus/pages/pages.txt ] || [ -s /run/nactopus/mounts ]; then
    echo "nac-doom overlay: Nactopus overlay is active; skipping to avoid conflict" >&2
    exit 0
fi
i=0
while [ ! -f "$target" ] && [ "$i" -lt 10 ]; do
    sleep 1
    i=$((i+1))
done
changed=$(digest "$source")
[ "$(cat "$pages/pages.txt")" = "$stock $changed $place $name InternetApplication ovip-sys-conn-internet-app" ]
[ "$changed" != "$stock" ]
if mounted; then
    if ! [ "$source" -ef "$target" ]; then
        echo "nac-doom overlay: another overlay is already mounted at $target; skipping" >&2
        exit 0
    fi
    [ "$(digest "$target")" = "$changed" ] || exit 1
    exit 0
fi
[ "$(digest "$target")" = "$stock" ]
[ "$1" = start ] || exit 0
trap 'detach' EXIT
trap 'exit 1' HUP INT TERM
mount -o bind "$source" "$target"
mounted && [ "$source" -ef "$target" ] && [ "$(digest "$target")" = "$changed" ] || exit 1
trap - EXIT HUP INT TERM
