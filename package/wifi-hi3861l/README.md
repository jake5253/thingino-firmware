# wifi-hi3861l

The Hi3861L (Wi-Fi/power MCU on SDIO) for the ANRAN C2: the `hichannel` driver from
[thingino-hi3861](https://github.com/jake5253/thingino-hi3861) and the helper scripts in `files/`.
The chip runs the Wi-Fi stack and DHCP itself. `hi3861d` (its own package) talks to it over
netlink and writes `/tmp/hi3861_status`.

| Script | What it does |
|---|---|
| `hi3861d-run` | Runs `hi3861d` under init's respawn, with the stored credentials. `/run/hi3861d.hold` pauses it. |
| `hi3861-net` | Applies the chip's lease (MAC, address, route, DNS) to `wlan0`, and removes it when the link drops. Idle while `MODE=AP`. |
| `hi3861-portal` | Thingino's setup portal on the chip's softAP (below). |
| `hi3861-pb10` | Experiments with the PB10 (MSC1 D0) pull. |

## hi3861-portal

**What:** with no stored Wi-Fi credentials, the camera opens the open AP `THINGINO-<last 4 hex of the MAC>`
and serves Thingino's normal setup portal (`/var/www-portal`, the same page as on other cameras).

**How:**
- `S38wpa_supplicant` records the portal as pending. When `S40wired-gateway` confirms it, S38 runs `hi3861-portal start` in the background, because init starts `hi3861d` only after the boot scripts.
- The script waits for `hi3861d`, then runs `hi3861ctl ap-start`.
- It gives `wlan0` the AP MAC and address the chip reports (`192.168.0.1/24`), plus the portal address from `/etc/default/uhttpd` (`172.16.0.1`).
- It starts `dnsd` on both addresses (every name resolves to the portal), sets `/run/portal_mode`, and restarts the web server, which then binds the portal address.
- Before starting the AP it runs `hi3861ctl scan` into `/tmp/wifi_prescan`, the cache the portal's network list reads. The page's search button rescans through `hi3861ctl scan` too (the Hi3861L branch in `api.cgi`); scanning works with the AP up.
- Saving in the portal writes `/etc/wpa_supplicant.conf` and reboots after 2 s. In AP mode, `wlan configure` hands the new config to `hi3861d` one second later, after the page has its reply: loading it switches the chip out of AP mode, which would cut the reply off ("Failed to fetch"). `hi3861-reboot` (the last shutdown action) sends the disconnect, then the reboot request.

**Why:**
- The chip, not `wpa_supplicant`, runs the AP and its DHCP. Clients get `192.168.0.x` with gateway `192.168.0.1`, which is the AP MAC on the T31.
- So traffic to `172.16.0.1` goes to the gateway and reaches `wlan0`. Thingino's portal and web-server settings stay unchanged.
- The chip ignores the reboot request while the AP runs; the disconnect (`0x09`) stops it first.

**Open:**
- Captive-portal pop-up: the chip's DHCP hands clients the DNS servers of its last station lease, not ours, and the kernel has no netfilter to redirect port 53. So `hi3861-portal` adds those servers (from the AP-mode lease report) and 8.8.8.8, 8.8.4.4 and 1.1.1.1 as /32 addresses on `wlan0`, with a `dnsd` on each; Linux accepts packets for any local address, and clients send them to their gateway, the AP MAC. Tested on the camera: all the `dnsd`s bind and answer 172.16.0.1, and `/generate_204` and `/hotspot-detect.html` get a 302 to the portal. On an Android phone (image 9, 2026-12-25) the portal still did not pop up, even with "Stay connected"; the cause is UNKNOWN and was not pursued. Open http://172.16.0.1/ by hand. A fresh camera with no lease may hand out no DNS at all (UNKNOWN).
- The AP has no password; stock has no field for one.
