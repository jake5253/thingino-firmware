#!/bin/sh
# Add the Hi3861L entries to the image's inittab (argument: its path).
#  - hi3861d-run, hi3861-net: respawned by init. Without hi3861d's heartbeat
#    and poll the Hi3861L resets the T31 after about 180 s.
#  - hi3861-reboot: last shutdown action (after rcK and umount), so a reboot
#    is done by the Hi3861L. A plain T31 reboot leaves the SDIO link dead.
set -e
f="$1"
grep -q hi3861d-run "$f" && exit 0
[ -z "$(tail -c 1 "$f")" ] || echo >> "$f"
cat >> "$f" <<'END'
::respawn:/usr/sbin/hi3861d-run
::respawn:/usr/sbin/hi3861-net
::shutdown:/usr/sbin/hi3861-reboot
END
