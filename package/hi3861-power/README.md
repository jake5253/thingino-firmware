# hi3861-power: battery power manager (battery build only)

## What

On a battery camera the T31 should be off most of the time. The Hi3861L stays on Wi-Fi and powers the T31 on for a wake event: PIR, the button, the tamper switch, a wake packet from the keepalive server, or a timer. This package does what stock ppsapp does around that:

- `hi3861-power` (respawned by init):
  1. At start it gives the chip its wake sources: PIR on/off and sensitivity, the alarm interval, tamper, and the keepalive server if one is set.
  2. It stays up `stay_wake` seconds after each wake event, and `stay_boot` seconds after a power-on boot.
  3. It stays up while there is an SSH, RTSP or web client, while `sysupgrade` runs, or while `/run/hi3861-power.hold` exists.
  4. When idle it syncs, unmounts the SD card, pushes the wake sources again, and sends standby (`hi3861ctl standby <plan_diff>`).
- `hi3861-event`: hi3861d runs it as `hi3861-event <event>` for key, pir, tamper, keepalive and reset-key events. It logs the event, marks activity, and runs any executable in `/etc/hi3861-event.d/` with the event name.
- `/etc/hi3861-power.conf`: all settings, documented in the file.

## How

It is only in the battery config (`anran_c2_t31zl_mis2008_hi3861_battery`). Selecting `BR2_PACKAGE_HI3861_POWER` also builds hi3861d with `STANDBY=1`; the direct-powered build has no standby command at all.

It is installed **off**: `enabled=0`, `dry_run=1`. To try it:

```sh
sed -i 's/^enabled=.*/enabled=1/' /etc/hi3861-power.conf   # dry run: logs only
killall hi3861-power                                        # init restarts it
logread -f | grep hi3861-
```

With `dry_run=1` it logs `dry run: would go to standby now` where it would sleep. Set `dry_run=0` only for a standby test the owner has approved, with a wake source known to work.

`touch /run/hi3861-power.hold` keeps the camera up whatever the config says.

## Why

The owner keeps cameras on direct power; battery support must not change that build. So standby lives only in this package and in a hi3861d built for it. The values match stock: PIR on, sens 20, pulse 1, alarm interval 60 s, tamper off (CONFIRMED from a stock trace and ppsapp). The stay times are this package's own choice, because stock's `pir_stay_time` default is UNKNOWN. What `plan_diff` 0 means (no timer, or wake at once) is UNKNOWN; test it before relying on it.

If the T31 is still running 30 s after standby, the command did not take: it logs that and stays up.
