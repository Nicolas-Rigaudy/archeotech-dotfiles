# Troubleshooting Guide

This document contains all known issues, their symptoms, causes, and solutions. Update this whenever you encounter and solve a problem.

---

## Table of Contents

- [Boot & System Issues](#boot--system-issues)
- [Audio Problems](#audio-problems)
- [Display & Monitor Issues](#display--monitor-issues)
- [Keyboard & Input Issues](#keyboard--input-issues)
- [MangoWC Issues](#mangowc-issues)
- [Quickshell / QML Issues](#quickshell--qml-issues)
- [Hyprland Issues](#hyprland-issues)
- [Waybar Issues](#waybar-issues)
- [wlogout Issues](#wlogout-issues)
- [Network Issues](#network-issues)
- [Package Management Issues](#package-management-issues)
- [General Troubleshooting Steps](#general-troubleshooting-steps)

---

## Boot & System Issues

### Freeze on resume — swaylock segfaults (lock screen / gray screen with cursor) — RESOLVED 2026-07-08 (migrated to hyprlock)

**Symptoms:** Reopening the laptop after lunch (resume from suspend) intermittently freezes on the swaylock lock page or a gray screen with only a mouse cursor; no input works, only a hard power-cycle recovers.

**Root cause:** `swaylock` **segfaults on resume**, not a GPU/kernel fault. Journal (boot −1) shows a clean resume (`PM: suspend exit`, lid opened, tasks thawed) then, ~2 s later:
```
swaylock[…]: segfault at 117 … in swaylock
systemd-coredump: Process … (swaylock) … signal 11/SEGV … dumped core.
```
The compositor stays alive showing the last locked frame (→ gray/wallpaper + cursor), but with the locker process dead there's no way to authenticate → hard reset. Intermittent: crashed on boots −1 and −5, not −2/−3/−4. It is the **only** userspace coredump on the system (rest of health is clean: no failed units, no OOM, disk 66%).

**Contributing factor:** the installed locker is **`swaylock-effects` 1.7.0.0** (the less-maintained fork), launched with `--image <wallpaper>` from `scripts/swaylock-launch.sh`. swaylock-effects has known segfaults around image handling + output re-initialisation during suspend/resume (esp. when outputs change, e.g. lid close/open or docking).

**Fix options (pick one — all need `sudo`, run them yourself):**
1. **Recommended — switch to upstream `swaylock`** (maintained; drop-in for our `--image`-only usage):
   `paru -S swaylock` then `sudo pacman -Rns swaylock-effects` (or let paru replace it). No script change needed — `swaylock-launch.sh` only uses `--image`.
2. **Cheap confirm first** — test whether the image path is the trigger: temporarily launch the locker with no image (solid color). If resume stops crashing, the image decode is implicated.
3. **Exact backtrace** (if wanted before swapping): `coredumpctl debug swaylock` with `debuginfod` enabled, or install swaylock debug symbols — the stock trace is stripped (`n/a` frames).

**Diagnostics already in place:** `swaylock-launch.sh` logs every lock to `~/.cache/swaylock-trigger.log` (trigger + caller chain + battery/lid/suspend), and swayidle writes `~/.cache/swayidle-canary.log`. Check these after a freeze.

**Why it can't just be "fixed" on swaylock-effects (verified 2026-07-03):** `swaylock-effects` is **unmaintained** — the fork in use (jirutka's) says "(unmaintained)" in its own repo title and the whole chain (mortie → jirutka → …) is dead, so there's no upstream fix. The crash is a **known, longstanding sway-ecosystem bug**: a locker active across suspend segfaults on resume when an output changes (lid close→open removes+re-adds the internal panel → stale-output deref during Wayland event dispatch — matches our coredump stack in `wl_display_dispatch_queue`). Reported for years (swaylock #90, sway #6395/#2626, wlroots #2145) and it affects even plain swaylock/sway, not just the fork — so it's ecosystem fragility, not a config error. Patching it ourselves = maintaining a custom build of dead C code (rejected — bad for distribution).

**Interim mitigation applied (2026-07-03):** switched to upstream `swaylock` 1.8.5 (`paru -S swaylock` auto-removed `swaylock-effects`) — maintained, and normal `Super+L` locking verified working under MangoWC. Upstream errors on unknown options, so the config **and its generator template** (`scripts/themes/templates/swaylock.config.tmpl`) were de-effected: removed `clock`/`timestr`/`datestr`, `effect-blur`/`effect-vignette`, `grace*`, `fade-in`; replaced the fork's bare `indicator` with `indicator-idle-visible`. **Trade-offs:** lost blur/vignette/clock/fade-in, and a brief grey flash (swaylock's solid `color=`) before the `--image` wallpaper paints. Being upstream/maintained it's *less* likely to hit the resume segfault, but the ecosystem fragility means it's not guaranteed either.

**RESOLVED 2026-07-08 — migrated to hyprlock.** hyprlock replaced swaylock on every trigger (`Super+L`, swayidle idle + before-sleep, wlogout). It's a separate, actively-maintained codebase (not the sway/swaylock lineage), so it doesn't inherit the segfault, and it restores blur + clock. Verified across suspend/resume + dock/undock in initial testing (laptop-only + 3-monitor); still monitoring day-to-day since the crash was *intermittent*. Pieces: `config/.config/hypr/hyprlock.conf` (blur/vignette + dynamic wallpaper via a `~/.cache/wallpaper/current` symlink maintained by `wallpaper-set.sh` + theme colors), `scripts/themes/templates/hyprlock.conf.tmpl` + `apply_hyprlock` in `theme-switch.py`, `scripts/hyprlock-launch.sh` (guard + trigger diagnostics → `~/.cache/hyprlock-trigger.log`) and `scripts/hyprlock-info.sh` (status/phrase labels). Design + rationale in `DECISIONS.md [2026-07-08]`.

**swaylock kept as a documented fallback** — package + `swaylock-launch.sh` + its theme template retained (not removed), to de-risk the intermittent resume case until hyprlock has many cycles of daily use. If hyprlock ever misbehaves, repoint the triggers back to `swaylock-launch.sh`.

**No longer blocks distribution.** Diagnostics on recurrence: `coredumpctl list`, `~/.cache/hyprlock-trigger.log` (hyprlock) or `~/.cache/swaylock-trigger.log` (fallback).

Sources: [jirutka/swaylock-effects (unmaintained)](https://github.com/jirutka/swaylock-effects) · [swaylock #90](https://github.com/swaywm/swaylock/issues/90) · [sway #6395](https://github.com/swaywm/sway/issues/6395) · [wlroots #2145](https://github.com/swaywm/wlroots/issues/2145)

---

> **Note:** Fedora entries below are archived. System is Arch-only since ~2026-04-20 (Fedora partition removed). Kept for historical reference only.

### [ARCHIVED] Fedora Won't Boot After Arch Install

**Symptoms:**
- GRUB doesn't show Fedora option
- Only Arch and "Advanced options for Arch" appear
- Fedora partition exists but isn't detected

**Cause:**
- btrfs filesystem size mismatch after partition resize
- The filesystem thinks it's larger than the actual partition
- Error: "device total_bytes should be at most X but found Y"

**Solution:**
```bash
# From Arch (live USB or installed)
sudo mount /dev/nvme0n1p7 /mnt/fedora  # Will fail with error

# Fix the device size
sudo btrfs rescue fix-device-size /dev/nvme0n1p7

# Now mount should work
sudo mount /dev/nvme0n1p7 /mnt/fedora

# Regenerate GRUB
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

**Prevention:**
- Always resize btrfs filesystem BEFORE resizing partition
- Or resize filesystem immediately after resizing partition

---

### [ARCHIVED] Fedora Boots to Wrong Environment from GRUB (Known Partial Issue)

**Symptoms:**
- Fedora kernel loads from GRUB successfully
- Login screen appears, password accepted
- Shows Arch's SDDM instead of Fedora's KDE — desktop environment fails to start, returns to login screen

**Cause:**
- Arch's SDDM is used instead of Fedora's display manager (systemd service init ordering issue)

**Current Status:** Moot — Fedora partition removed 2026-04-20 (system is Arch-only). The dual-boot diagnosis/fix scripts (`scripts/fedora-boot-fix/`, `fix-grub-and-sddm.sh`) were deleted 2026-07-09 as part of the repo hygiene pass; recoverable from git history if ever needed.

---

### [ARCHIVED] GRUB Shows Only Arch, Not Fedora

**Symptoms:**
- GRUB menu only shows Arch entries
- Fedora is bootable via F9 EFI menu but not in GRUB

**Cause:**
- os-prober didn't detect Fedora
- GRUB_DISABLE_OS_PROBER might be true
- Fedora partition might not be mounted when generating GRUB config

**Solution:**
```bash
# Ensure os-prober is installed
sudo pacman -S os-prober

# Enable os-prober in GRUB config
sudo nano /etc/default/grub
# Uncomment or add: GRUB_DISABLE_OS_PROBER=false

# Mount Fedora partition (important!)
sudo mount /dev/nvme0n1p7 /mnt/fedora

# Regenerate GRUB config
sudo grub-mkconfig -o /boot/grub/grub.cfg

# Verify Fedora was detected (should see "Found Fedora" in output)
```

**Manual Fallback:**
If os-prober still doesn't detect Fedora, add manually to `/etc/grub.d/40_custom`:

```bash
menuentry "Fedora Linux" {
    insmod part_gpt
    insmod btrfs
    search --no-floppy --fs-uuid --set=root d7796a39-d288-45e1-beca-144156304cb8
    linux /vmlinuz-6.17.8-300.fc43.x86_64 root=UUID=d7796a39-d288-45e1-beca-144156304cb8 ro rootflags=subvol=root
    initrd /initramfs-6.17.8-300.fc43.x86_64.img
}
```

Then regenerate GRUB config.

---

## Audio Problems

### Total audio loss after a while — no devices, volume stuck at 0, mute LED stuck, no mute icon — RESOLVED 2026-09-11 (`pactl subscribe` client leak)

**Symptoms:** All audio dies at once — `pactl info`/`wpctl status` from the shell fail with `Connection failure: Connection terminated`; outputs/inputs empty; the OSD and bar volume widget stay at 0 and don't respond; the keyboard mute LED stays lit; the mute icon disappears from OSD/bar. Often triggered by an unrelated event (bluetooth connect, a screen lock) that just happens to be the moment it tips over.

**Root cause:** the shell's audio service (`archeotech-shell/Services/Media/Audio.qml`) used to watch for changes with a **long-lived `pactl subscribe` subprocess**. On a crash or hard-kill of Quickshell (a broken hot-reload during shell dev, a session crash, `pkill -9`) that child reparented to init instead of being torn down, and **held a PipeWire-Pulse client slot forever**. They accumulate across shell-dev sessions (found **63 orphans**, some ~3 days old) until PipeWire-Pulse hits its client limit and logs `mod.protocol-pulse: too many client application connections: Connection refused` — then it refuses *every* new client, so the OSD, bar widget and device enumeration all go dark. A secondary bug amplified it: `subscribe.onExited: running = true` (no backoff) busy-looped reconnecting once the server started refusing, flooding the journal and saturating the last slots.

**Immediate recovery (no reboot needed):**
```bash
# 1. Reap the orphaned watchers (they're owned by init; the live shell's own is spared)
for p in $(pgrep -x pactl); do
  [ "$(ps -o ppid= -p "$p" | tr -d ' ')" = "1" ] && kill "$p"
done
# 2. Unmute + sane volume on the (now reachable) default sink
pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ 60%
```

**Mute LED tracks the internal codec, not the active sink:** the EliteBook mute-key LED is GPIO-driven by the **internal codec's ALSA `Master` mute** (card 0 `sofhdadsp`), *not* the PipeWire default sink. So with a bluetooth headset as the default sink, muting it never touched `Master` → the LED never lit when muted, and a stale `Master` mute (from a past mute-on-internal) left the LED stuck lit while playing. Manual reset:
```bash
amixer -c 0 sset 'Master' unmute; amixer -c 0 sset 'Headphone' unmute
# (built-in mic: amixer -c 0 sset 'Capture' unmute)
```
This is now handled automatically — `Audio.qml` mirrors the default-sink mute onto `Master` on every change (see permanent fixes), so the LED means "muted" regardless of output device.

**Permanent fixes (shipped 2026-09-11):**
- `Audio.qml` migrated off pactl entirely to **native `Quickshell.Services.Pipewire`** (default sink/source via a `PwObjectTracker`, volume/mute as property writes, device lists from `Pipewire.nodes`). No subprocess is spawned per change, so nothing can orphan or exhaust connections — and it's instant/event-driven instead of polled. (This closed a real gap: `task_019` had *claimed* volume was already event-driven; it wasn't.)
- `scripts/mango-reload.sh` now runs `pkill -f 'pactl subscribe'` after killing the shell and before relaunch, reaping any legacy/crash orphan on every `SUPER+SHIFT+R`.
- `Audio.qml` mirrors the default-sink mute onto the internal codec's ALSA `Master` (one-shot `amixer -c 0`) whenever `muted` changes, so the mute-key LED lights when muted and clears when unmuted — for both the `XF86AudioMute` keybind and the bar widget — no matter which output device is default.

### No Audio / No Soundcards Found

**Symptoms:**
- `aplay -l` shows "no soundcards found"
- `pactl list sinks` only shows `auto_null`
- PipeWire is running but no audio devices detected

**Cause:**
- Missing Intel SOF (Sound Open Firmware) firmware
- Common on modern Intel laptops (11th gen+)

**Solution:**
```bash
# Install SOF firmware
sudo pacman -S sof-firmware

# Reboot (important - firmware loads at boot)
reboot

# After reboot, verify
aplay -l
pactl list sinks short
```

**Verification:**
Should see output like:
```
card 0: sofhdadsp [sof-hda-dsp], device 0: HDA Analog (*)
```

---

### Microphone Not Working

**Symptoms:**
- Speakers work but mic doesn't
- Teams/video calls can't detect microphone
- `arecord -l` shows no capture devices

**Cause:**
- Usually same as above (missing SOF firmware)
- Or mic not set as default input device

**Solution:**
```bash
# Install SOF firmware (if not already done)
sudo pacman -S sof-firmware
reboot

# Check if mic is detected
arecord -l

# Test microphone
arecord -d 5 test.wav
aplay test.wav

# Set default input in pavucontrol
pavucontrol  # Go to Input Devices tab
```

---

### PipeWire Services Not Running

**Symptoms:**
- No audio at all
- systemctl shows pipewire as inactive

**Cause:**
- PipeWire services not enabled for user session

**Solution:**
```bash
# Enable PipeWire services
systemctl --user enable --now pipewire pipewire-pulse wireplumber

# Verify they're running
systemctl --user status pipewire pipewire-pulse wireplumber
```

---

### pipewire-pulse "too many client application connections" → shell shows 0% volume, scroll/click dead, OSD 0% while audio still plays

**Symptoms:**
- Volume widget + OSD read 0% and don't respond to scroll/click, but audio is audible.
- Journal spams `pipewire-pulse: too many client application connections: Connection refused`; `pactl info` fails.

**Root cause:**
Something opened many pulse client connections in a short time (in this project: repeated full-shell headless renders via `scripts/shot.sh` running `qs -c archeotech`, each of which connects to pipewire-pulse; rapid connect/disconnect exhausted `pulse.max-clients`, default 64, leaving stale slots). pipewire CORE is fine (playback works); only the PulseAudio compat layer — which pactl and the shell's Audio service use — refuses new clients.

**Fix:**
```bash
systemctl --user restart pipewire pipewire-pulse wireplumber
```
A `pipewire-pulse` restart alone may not clear it.

**Prevention:**
Don't spam full-shell headless renders; prefer `qs -p <component>` harnesses (no Audio service, no pulse connection).

---

### Bluetooth headphones buzz / go mono after a pipewire restart

**Symptoms:**
- After restarting the pipewire stack, BT audio is buzzy/low quality.
- `pactl list sinks short` shows the bluez sink as `1ch 16000Hz` (mono); `pactl list cards` Active Profile is `headset-head-unit` with no `a2dp-sink` available.

**Root cause:**
BlueZ reconnected the device in the HFP/HSP headset profile instead of high-fidelity A2DP.

**Fix:**
Reconnect the device to renegotiate A2DP — via BlueZ D-Bus:
```bash
busctl --system call org.bluez /org/bluez/hci0/dev_XX_XX_XX_XX_XX_XX org.bluez.Device1 Disconnect
busctl --system call org.bluez /org/bluez/hci0/dev_XX_XX_XX_XX_XX_XX org.bluez.Device1 Connect
```
(or bluetoothctl) — then it comes back as `2ch 48000Hz`, Active Profile `a2dp-sink`. If needed, force it:
```bash
pactl set-card-profile bluez_card.XX... a2dp-sink
```

---

## Display & Monitor Issues

### External Monitor Not Detected

**Symptoms:**
- Monitor is connected but not showing up

**Cause:**
- Cable not fully connected
- Monitor not powered on
- Compositor needs reload

**Solution (MangoWC — primary):**
```bash
# Check what kernel sees
ls /sys/class/drm/

# MangoWC: reload config (monitor rules may not apply — log out/in if needed)
mmsg reload

# Or log out and log back in via SDDM for monitor rules to take effect
```

**Solution (Hyprland — fallback):**
```bash
hyprctl reload
```

---

### Portrait Monitor Shows Upside Down

**Symptoms:**
- Portrait monitor displays inverted

**Cause:**
- Wrong transform value in compositor config

**Solution (MangoWC — primary):**
Edit `~/.config/mango/config.conf`:
```conf
# MangoWC uses monitorrule with transform
monitorrule=DP-3,1920x1080@60,3840x0,1,transform,3
```
Then log out/in (mmsg reload doesn't reliably reapply monitor rules).

**Solution (Hyprland — fallback):**
Edit `~/.config/hypr/hyprland.conf`:
```conf
# 0=normal 1=90°CW 2=180° 3=270°CW
monitor=DP-3,1920x1080@60,3840x0,1,transform,3
```
Then: `hyprctl reload`

---

### Portrait monitor flips to landscape / mirrors another screen when focused (MangoWC)

**Symptoms:**
- DP-3 (portrait) is correct at boot, then reverts to landscape and lands at the
  same position as HDMI-A-1 (mirror) — often the instant you focus that monitor.
- `mmsg get all-monitors` shows the portrait output at `x:1920,y:60,1920x1080`
  (HDMI's slot) instead of `x:3840,y:0,1080x1920`.

**Cause:**
- `monitor-apply.sh` / `monitor-hotplug.sh` detected outputs with
  `mmsg get all-monitors | jq 'select(.active)'`. In MangoWC **`active` means the
  *focused* monitor, not connected** — only one monitor is `active:true` at a time.
- Focusing the portrait screen flips its `active` to true and HDMI's to false, so
  the hotplug daemon sees the "active set" change (looks like a topology change)
  and re-runs the layout; `monitor-apply.sh` then sees `HAS_HDMI=no, HAS_DP3=yes`
  and takes the single-external **landscape** branch → DP-3 to `1920,60` landscape.

**Fix (shell 36d9f66):**
Detect **connected** outputs with `wlr-randr` (focus-independent, drops unplugged
outputs) instead of `mmsg select(.active)`, in both scripts:
```bash
# monitor-apply.sh — connected set, not focused
CONNECTED=$(wlr-randr 2>/dev/null | awk '/^[^[:space:]]/{print $1}')
# monitor-hotplug.sh — change-guard on the connected set
active_set() { wlr-randr 2>/dev/null | awk '/^[^[:space:]]/{print $1}' | sort | paste -sd, -; }
```
Restart the daemon so it picks up the new logic (it caches the script at exec):
`pkill -f monitor-hotplug.sh; ~/.local/bin/monitor-apply.sh; ~/.local/bin/monitor-hotplug.sh &`

**Generalised lesson:** MangoWC's `all-monitors` `.active` field is *focus*, not
*connection*. For "what is plugged in" always use `wlr-randr` (or output presence),
never `.active`. This was a latent gap in the item_026 multi-monitor work.

---

### Workspaces Not Staying on Assigned Monitors

**Symptoms:**
- Workspaces jump between monitors
- Workspace 1-3 appear on wrong monitor

**Cause:**
- Workspace assignments in config might be incorrect
- Or monitors not properly named

**Solution:**
```bash
# Check actual monitor names
hyprctl monitors

# Update workspace assignments in hyprland.conf
workspace=1,monitor:eDP-1,default:true  # Use correct monitor name
```

---

## Keyboard & Input Issues

### logiops Not Detecting MX Master 3S on Boot (Bolt Dongle)

**Symptoms:**
- `journalctl -u logid` shows "Config file does not exist" or device times out
- Gestures and button remaps don't work after reboot

**Cause:**
- The MX Master 3S Bolt dongle requires mouse movement to initialize HID++ communication
- logiops starts before the mouse sends its first event, causing a timeout

**Solution:**
After restarting the service, wiggle the mouse immediately:
```bash
sudo systemctl restart logid
# wiggle mouse right after
```

For suspend/wake issues, a systemd-sleep hook can auto-restart logid:
```bash
sudo nano /lib/systemd/system-sleep/logid
# paste: #!/bin/sh / case "$1" in / post) systemctl restart logid ;; / esac
sudo chmod +x /lib/systemd/system-sleep/logid
```

**Other gotchas:**
- Config file must be `/etc/logid.cfg` (not `.conf`)
- Device name must be exactly `"MX Master 3S For Business"` (not `"MX Master 3S"`)
- `pointer_speed` is not a valid MangoWC config key — use logiops `dpi` instead

---

### Keybindings Don't Follow Keyboard Layout

**Symptoms:**
- On AZERTY keyboard, Super+Q opens terminal when pressing 'A' key
- Keybinds follow physical position, not letter

> **Note:** This section applies to Hyprland (fallback). MangoWC uses `keybindsym` in `mango/config.conf` for layout-aware binds.

**Cause (Hyprland):**
- Hyprland uses keycodes by default, not keysyms

**Solution (Hyprland — fallback):**
Add to `~/.config/hypr/hyprland.conf`:

```conf
input {
    kb_layout = us,fr
    kb_options = grp:alt_shift_toggle
    resolve_binds_by_sym = true  # This fixes it
}
```

Then: `hyprctl reload`

---

### SDDM Login Shows Wrong Keyboard Layout

**Symptoms:**
- SDDM defaults to US layout
- Can't type password correctly on AZERTY keyboard

**Cause:**
- Xsetup script not configuring keyboard layout

**Solution:**
```bash
# Edit Xsetup script
sudo nano /usr/share/sddm/scripts/Xsetup

# Set to:
#!/bin/sh
setxkbmap fr,us -option grp:alt_shift_toggle

# Make executable
sudo chmod +x /usr/share/sddm/scripts/Xsetup

# Update SDDM config
sudo nano /etc/sddm.conf

# Ensure it has:
[X11]
DisplayCommand=/usr/share/sddm/scripts/Xsetup
```

---

### Keyboard Layout Not Switching with Alt+Shift

**Symptoms:**
- Alt+Shift doesn't toggle between US and FR
- Stuck on one layout

> **Note:** Hyprland-specific config below. MangoWC uses `kb_options` in its own input block in `mango/config.conf`.

**Cause:**
- Keyboard options not configured in compositor

**Solution (Hyprland — fallback):**
Check `~/.config/hypr/hyprland.conf`:

```conf
input {
    kb_layout = us,fr  # Both layouts
    kb_options = grp:alt_shift_toggle  # Toggle keybind
}
```

Then: `hyprctl reload`

---

## MangoWC Issues

### Undock/unplug freezes the compositor (output-hotplug teardown) — RESOLVED in mango 0.16.0 (hardware-confirmed 2026-09-07)

**RESOLVED 2026-09-07 (item_005 closed).** Hardware repro finally run on the current stack — **mango 0.16.2 + wlroots 0.20.2 + kernel 7.2.2**, dual external (HDMI-A-1 + DP-3) + eDP-1. Multiple **raw** dock unplugs (no pre-disable): **no freeze, no hang, no crash.** The upstream mango teardown-order fix (commit `8169bfc`, released 0.16.0) resolves the item_005 hang on this hardware. No shell/script change was required; the planned pre-undock `wlr-randr --off` safe-undock fallback was **not** needed and not built. Verification protocol below retained for the record / future regressions.

**Symptoms:** Unplugging the dock (removing external outputs) hangs MangoWC — historically even the built-in keyboard/trackpad went dead. Distribution-blocking for laptop+dock users. (Tracked as logics `item_005`.)

**Investigation (2026-09-04, mango 0.16.2 + wlroots 0.20.2 + scenefx 0.5, Intel Iris Xe):**
- The documented mango output-teardown **crash** family — issues [#1208](https://github.com/mangowm/mango/issues/1208) (live DisplayPort link drop → `wlr_output_finish` assertion at `output.c:401`), [#1230](https://github.com/mangowm/mango/issues/1230) (crash after suspend), [#1149](https://github.com/mangowm/mango/issues/1149) (NULL `selmon` deref on key event during output re-enumeration, only with `ov_tab_mode`) — was **fixed in mango 0.16.0** by commit `8169bfc` *"destroy output scene before remove output in layout"*. Release notes: *"Fixed a crash after system suspend on certain monitors."* We run **0.16.2**, so this family is already patched.
- **wlroots 0.20.x point releases contain no output-teardown/hotplug fix** — the `wlr_output_finish` assertions are unchanged in 0.20.2. The real fix was mango-side teardown ordering, not a wlroots update. (So the original task premise "verify the wlroots 0.20.2 update resolves it" is moot — the mango version is what matters, and it's current.)
- Repo moved `DreamMaoMao/mangowc` → **`mangowm/mango`**; issue search on the old URL returns nothing.

**Open caveat — crash vs. hang:** all documented cases are *crashes* (session drops to SDDM). item_005 describes a *hang* (input fully dead, no crash). That is a **different signature**, not documented upstream — if it persists it may be a **kernel i915/DRM atomic-modeset stall** during connector teardown, below wlroots.

**Verification protocol (run at the dock; safe):**
1. First try the **safe-undock path**: disable external outputs *before* physically unplugging — `wlr-randr --output HDMI-A-1 --off` (and `--output DP-3 --off`), then unplug. This sidesteps the "live link drop mid-frame" path #1208 crashed on.
2. If it still freezes, capture the failure mode — at freeze time try, in order: **VT-switch** `Ctrl+Alt+F3`, **SSH** in from your phone, **Magic SysRq**. Any responding ⇒ mango/wlroots-level (recoverable); *nothing* responding ⇒ suspect kernel i915/DRM.
3. Collect evidence: `journalctl -b -1` around the freeze, `coredumpctl info mango` (distinguishes abort-vs-hang), `dmesg | grep -iE 'i915|drm|link'`, exact mango/wlroots/kernel versions.
4. If it's a genuine *hang with no crash*, it is **unreported** — file at `github.com/mangowm/mango/issues` referencing #1230 + wlroots work item !4096, attaching the above.

**Mitigation levers (Intel Iris Xe):** `wlr-randr --off` before undock (above); `WLR_DRM_NO_MODIFIERS=1` for hotplug black-screen/bandwidth quirks; `chvt` VT-switch to unstick an output-only freeze.

### XF86 Media Keys Don't Work (Volume, Brightness, Media)

**Symptoms:**
- Volume up/down keys do nothing in MangoWC
- Media play/pause/next/prev have no effect
- Brightness keys unresponsive

**Cause:**
- MangoWC requires `NONE` as explicit modifier for XF86 keys — empty modifier doesn't work

**Solution:**
```conf
# Wrong:
bind=,XF86AudioRaiseVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+

# Correct:
bind=NONE,XF86AudioRaiseVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
```

Apply to all XF86 keys: volume, mic mute, brightness, media playback, print screen.

---

### Touchpad Two-Finger Scroll Not Working

**Symptoms:**
- Trackpad scroll does nothing or behaves erratically

**Cause:**
- Wrong parameter names — MangoWC uses different names than Hyprland

**Solution:**
```conf
# Wrong:
natural_scrolling=1
scroll_method=2fg

# Correct:
trackpad_natural_scrolling=1
scroll_method=1   # 1=two-finger, 2=edge, 4=button
```

---

### Wallpaper logos render with no color (uniform grey/black)

**Symptoms:**
- After running `wallpaper-set.sh --warm-all` or applying an unseen wallpaper, the logo overlay renders without its adaptive tint.
- Affects wallpapers that don't have a cached thumbnail under `~/.cache/wallpaper/thumbs/`.

**Cause:**
A bug in `get_wallpaper_color` used `${thumb:-$img}` — bash's `${var:-default}` checks whether the *variable* is empty, not whether the *file* exists. The variable is always set (it's a constructed path), so magick always tried to read the thumb. If the thumb didn't exist, magick failed silently and the function returned an empty color string, which got substituted into the SVG as `fill=""`.

**Solution:**
Fixed in `scripts/wallpaper-set.sh` — now explicitly checks file existence:
```bash
local src="$img"
[ -f "$thumb" ] && src="$thumb"
```
If you have a cache that pre-dates the fix, clear it and re-warm:
```bash
rm -rf ~/.cache/wallpaper/composed
~/.local/bin/wallpaper-set.sh --warm-all
```

---

### Script Keybind Silently Fails (swww socket, $HOME not found)

**Symptoms:**
- Keybind runs but script does nothing
- Script works fine from terminal, not from MangoWC keybind

**Cause:**
- `spawn` runs without a shell environment — no `$HOME`, no `$XDG_RUNTIME_DIR`, swww socket unreachable

**Solution:**
Use `spawn_shell` instead of `spawn` for any script that uses environment variables:
```conf
bind=SUPER,W,spawn_shell,~/.local/bin/wallpaper-picker.sh
```

---

### mmsg reload Doesn't Apply Monitor Rules

**Symptoms:**
- `mmsg reload` runs but monitor layout changes don't take effect

**Cause:**
- Known MangoWC limitation: `mmsg reload` does not reliably reapply `monitorrule`

**Solution:**
Log out and log back in (via SDDM) for monitor config changes to apply.

---

### Screen Sharing Doesn't Work in Teams/Zoom/Discord

**Symptoms:**
- Can't share screen in video call apps
- Screen share option grayed out or black screen

**Cause:**
- Missing xdg-desktop-portal-wlr (MangoWC is wlroots-based, needs wlr backend — not `-hyprland`)

**Solution:**
```bash
sudo pacman -S xdg-desktop-portal xdg-desktop-portal-wlr
```

Config at `~/.config/xdg-desktop-portal/mangowc-portals.conf`:
```ini
[preferred]
default=wlr;gtk
org.freedesktop.impl.portal.ScreenCast=wlr
org.freedesktop.impl.portal.Screenshot=wlr
org.freedesktop.impl.portal.FileChooser=gtk
org.freedesktop.impl.portal.Notification=gtk
```

Portals autostart on login. To restart manually:
```bash
killall xdg-desktop-portal-wlr xdg-desktop-portal
/usr/lib/xdg-desktop-portal-wlr &
/usr/lib/xdg-desktop-portal &
```

---

### swaync Panel Has Compositor Blur/Shadow Bleeding

**Symptoms:**
- MangoWC blur or shadow effect bleeds through the swaync notification panel
- Panel looks wrong / has extra visual artifacts

**Cause:**
- `layerrule=noblur/noshadow` for layer-shell surfaces doesn't work in MangoWC

**Solution:**
Disable globally in mango config:
```conf
blur_layer=0
layer_shadows=0
```

---

### Zen browser transparency — washed out / grey / can't get clean glass (Sprint 25)

**Symptoms:**
- Zen chrome looks washed-out / lighter than kitty/VSCode/Obsidian/Spotify at the same transparency.
- Or: Zen is fully opaque despite the transparency toggle.
- Or: a flat grey layer regardless of wallpaper (even over a black wallpaper).

**Causes & what we found (long investigation — don't re-chase from scratch):**
1. **App-level alpha is GPU-blocked.** The *clean* look (Zen rendering its own premultiplied ARGB glass like kitty/VSCode/Obsidian/Spotify) needs the **WebRender native compositor**, which is **blocklisted on this Intel Xe / Mesa** GPU. Force-enabling `gfx.webrender.compositor.force-enabled=true` produces clean glass BUT throws **diamond/star rendering artifacts** + a near-white sidebar. Not viable until a Mesa update lifts the blocklist (check `about:support` → `WEBRENDER_COMPOSITOR`).
2. **Opaque despite the toggle** = Zen on the **XWayland** backend (`DISPLAY` set, no `MOZ_ENABLE_WAYLAND`). The `zen.widget.linux.transparency` pref is Wayland-only. Fixed by `config/.config/environment.d/firefox-wayland.conf` (`MOZ_ENABLE_WAYLAND=1`).
3. **Flat grey independent of wallpaper** = MangoWC **blur** on a translucent window renders the blur as a grey layer. firefox/chromium were `noblur`'d; `zen`'s appid wasn't. Fixed by `windowrule=noblur:1,appid:zen`.
4. **Residual washout** = inherent to **compositor opacity** (MangoWC dimming an opaque window) vs app-level premultiplied alpha. Not config-fixable; it's the cost of using approach (b) instead of (a).
5. **Pref won't turn off** — removing a `user_pref` line from `user.js` does NOT reset it; `prefs.js` retains the last value. Must set it explicitly `false`.

**Current solution (the artifact-free ceiling on this hardware):**
- Zen renders **opaque internally** (`user.js`: `zen.widget.linux.transparency=false`, mod `light_tint=0`, `transparent_sidebar/glance=false`, `acrylic-elements=false`, `gfx.webrender.compositor.force-enabled=false`).
- MangoWC provides the see-through: `windowrule=focused_opacity:0.88,unfocused_opacity:0.75,appid:zen` + `windowrule=noblur:1,appid:zen`.
- `scripts/zen-opacity-toggle.sh` (`SUPER+SHIFT+O`) flips glass ↔ opaque (opaque for screen-share/presenting).
- Note: Zen profile `user.js`/prefs are runtime state, NOT in the dotfiles repo (only the mango rules, env.d file, and toggle script are tracked).

---

## Quickshell / QML Issues

> **Before solving a Quickshell problem:** Check the reference projects first — they've solved most common issues.
> - MangoWC-specific: https://github.com/noctalia-dev/noctalia-shell
> - Animations/state: https://github.com/end-4/dots-hyprland
> - Component patterns: https://github.com/caelestia-dots/shell
> See `DECISIONS.md` source-checking rule and `ANALYSIS.md §2` for the full reference catalog.

---

### Glass Panel Shows Halo / White Glow Artifact (SceneFX)

**Symptoms:**
- Glass panel (ControlCenter, bar popup) has a white or colored halo around it
- Artifact appears only when MangoWC blur (`blur_layer=1`) is enabled

**Cause:**
- SceneFX blur interacts with translucent QML panels — the compositor samples pixels behind the panel's edges, creating a bleed effect

**Confirmed solution (current):**
- Set `blur_layer=0` in `mango/config.conf` — disables blur on layer-shell surfaces
- Raise panel opacity slightly to compensate (glass color alpha ~0.96 in `Appearance.qml`)

**Potential better solution (check Noctalia):**
- Noctalia Shell has MangoWC support and glass panels without this issue
- Their approach may use a specific `WlrLayershell.exclusionZone` or compositor hint
- Check: https://github.com/noctalia-dev/noctalia-shell — look at how they set up glass panels under MangoWC

---

### Quickshell Bar Popup Shows as Grey Block

**Symptoms:**
- Hover popup from bar icon appears as a solid grey rectangle instead of a glass card

**Cause:**
- Using a standard `Item` or `Rectangle` in the same `PanelWindow` as the bar — it gets compositor-composited wrong

**Solution:**
- Popup must be a **separate Wayland surface** — use `Quickshell.Wayland.PopupWindow` as a child of the bar's `PanelWindow`
- The popup `parentWindow` must reference the bar's window, not the root
- This is why we use a `Loader`-created `PopupWindow` — avoids the artifact entirely

---

### ControlCenter State Desyncs With External Changes

**Symptoms:**
- User changes power profile in terminal (`powerprofilesctl set performance`) — ControlCenter still shows "Balanced"
- DND state in ControlCenter doesn't match actual swaync state

**Cause:**
- ControlCenter reads state once in `Component.onCompleted` and never again

**Current solution:**
- State re-reads on `onVisibleChanged` for power profile and night light
- DND: resolved — swaync replaced by native Quickshell notifications (Sprint 6), DND is now a direct QML property
- Remaining: power profile and night light still use `onVisibleChanged` re-read; a 2s poll timer while CC is visible would be cleaner but isn't critical

---

### Quickshell Process Dies Silently

**Symptoms:**
- Bar disappears
- No visible error

**Diagnosis:**
```bash
journalctl --user -u quickshell -n 50
# or run directly to see stderr:
quickshell 2>&1 | head -50
```

**Common causes:**
- QML syntax error after editing (check the file you last touched)
- Service singleton crash (Audio/Network most common — check if pactl/nmcli is available)
- Wrong property binding (undefined reference to a singleton property)

---

### mmsg Watch Mode Stops Updating Bar Tags

**Symptoms:**
- Bar tag dots stop responding to workspace switches
- Happened after system suspend/resume or compositor reload

**Cause:**
- The `mmsg -w` process in `MangoWC.qml` exited and wasn't restarted

**Solution:**
- `MangoWC.qml` should have an `onExited` handler that restarts the process
- Check that `Process { onExited: start() }` is present in the mmsg `Process` component
- Workaround: `pkill quickshell && quickshell &`

---

### QML Component Not Updating When Property Changes

**Symptoms:**
- A binding should update but doesn't
- Property change in a service singleton isn't reflected in the UI

**Cause:**
- QML reactivity requires properties to be declared as `property type name` — plain JS assignments don't trigger bindings
- Or: value is assigned to a plain object property (not a QML property), so Qt's signal system doesn't fire

**Solution:**
- Ensure all reactive state uses `property` declaration, not `var`
- For objects (like the `outputs` map in MangoWC.qml): force reactivity by reassigning the whole object (`outputs = Object.assign({}, outputs)`) — expensive but works
- Better pattern (from end-4): use a `ListModel` for collections instead of plain JS objects

---

### System-tray / SNI icons render as a magenta-and-black checkerboard (missing texture)

**Symptoms:**
- Tray icons show a magenta/black checkerboard (placeholder texture) instead of the app's icon.

**Cause:**
The app sends a themed `IconName` (e.g. `user-busy`) and Qt has no icon theme configured (bare wlroots, no platform-theme plugin), so `QIcon::fromTheme` returns a placeholder. Note: Quickshell reports that placeholder Image as `status: Ready`, so an `Image.status`-based fallback in QML will NOT catch it.

**Fix:**
Install qt6ct, set `QT_QPA_PLATFORMTHEME=qt6ct` and `icon_theme=Papirus` (base Papirus has the `user-*` status icons; Papirus-Dark does not). Verify with a probe:
```bash
QT_QPA_PLATFORMTHEME=qt6ct qs -p  # a QML with Image { source: "image://icon/user-busy" }
```
and check the log has no `Could not load icon` warning.

---

### Tray right-click menu does nothing; log: "Cannot call QsMenuAnchor.open() ... not started in QApplication mode"

**Symptoms:**
- Right-clicking a tray icon does nothing; log shows `Cannot call QsMenuAnchor.open() ... not started in QApplication mode`.

**Fix:**
Add `//@ pragma UseQApplication` as the very first line of the root `shell.qml`, then restart qs. QsMenuAnchor (platform menus) needs QApplication (QtWidgets) mode.

---

### Reading the running shell's live log

`/run/user/1000/quickshell/by-id/<id>/log.log` is the TEXT log (the sibling `.qslog` is binary). `grep -a TRAYDBG .../log.log`. Great for capturing `console.log` diagnostics (hover/click) from the LIVE shell without restarting it.

### Config writes before config.json loads (settings reset risk) — fixed 2026-09-28
**Symptom:** a setting occasionally reverted, or config.json lost keys after a restart; `Config.ready` consumers read defaults.
**Cause:** `Services/Persistence/Config.qml` set `ready = true` on the FileView's first `textChanged`, which fires with empty text before the file is read. `ColorScheme._bootResolve` (gated on `ready`) then wrote `colorScheme.family` into empty data and the 50 ms save debounce raced the real load.
**Fix:** `ready` flips on `FileView.loaded()` / `loadFailed()` only (archeotech-shell 45a3cc7). Probe after the fix: 0 `Config.set` calls before load.

### Headless renders signalled the live kitty — fixed 2026-09-28
**Symptom:** none visible (kitty just re-read its unchanged config), but a live-session touch.
**Cause:** the nested shell in `shot.sh` ran the real theme-switch script at boot whenever `--theme/--pack` made it re-apply; theme-switch runs `pkill -USR1 -x kitty`, which matches by process name, fake HOME or not.
**Fix:** `shot.sh` builds the fake `~/.local/bin` as an allowlist and stubs live-session scripts (theme-switch, lock/logout, reload scripts), logging calls to `log/stubs.log` (f34fbb2). Never run theme-switch yourself; the guard hook blocks executing it.

---

## Hyprland Issues

### Hyprland Won't Start / Crashes on Launch

**Symptoms:**
- SDDM login succeeds but screen goes black
- Returns to SDDM or TTY
- journalctl shows Hyprland errors

**Cause:**
- Syntax error in hyprland.conf
- Missing dependencies
- Graphics driver issue

**Solution:**
```bash
# Check logs
journalctl -xeu display-manager

# Try running Hyprland from TTY (Ctrl+Alt+F2)
Hyprland

# Check config for errors
hyprctl reload 2>&1 | grep -i error

# Verify dependencies
pacman -Q xdg-desktop-portal-hyprland qt5-wayland qt6-wayland
```

---

### Animations Laggy / Performance Issues

**Symptoms:**
- Window animations stutter
- System feels slow despite good hardware

**Cause:**
- Too many animation passes
- Blur settings too high

**Solution:**
Edit `~/.config/hypr/hyprland.conf`:

```conf
decoration {
    blur {
        passes = 1  # Reduce from 2-3
        size = 3    # Reduce from 5-7
    }
}

animations {
    # Reduce animation speed
    animation = windows, 1, 5, default  # Reduce from 7
}
```

---

## Waybar Issues

> **Note:** Waybar is used only with Hyprland (fallback compositor). Primary shell is Quickshell. These entries apply only when running Hyprland.

### Waybar Not Showing / Crashes on Launch

**Symptoms:**
- No status bar visible
- `pkill waybar && waybar &` shows errors

**Cause:**
- Syntax error in config or style.css
- Missing modules
- Bluetooth/network modules failing

**Solution:**
```bash
# Run waybar in foreground to see errors
waybar

# Check config syntax
cat ~/.config/waybar/config | jq .  # If JSON

# Common issues:
# - Missing comma in JSON
# - Wrong module name
# - Bluetooth not enabled
```

---

### Waybar Module Not Showing

**Symptoms:**
- Specific module (bluetooth, keyboard-state) doesn't appear
- Other modules work fine

**Cause:**
- Service not running (bluetooth)
- Module not supported in waybar version
- Incorrect module configuration

**Solution:**
```bash
# For bluetooth module:
sudo systemctl enable bluetooth
sudo systemctl start bluetooth

# For keyboard-state module:
# Some versions don't support capslock indicator
# Try different waybar version or remove module

# Check waybar version
waybar --version
```

---

### Waybar Colors Wrong After Theme Change

**Symptoms:**
- Waybar shows old colors
- Theme variables not applied

**Cause:**
- Waybar not reloaded after config change
- CSS @import path incorrect

**Solution:**
```bash
# Kill and restart waybar
pkill waybar
waybar &

# Verify @import path
cat ~/.config/waybar/style.css | grep @import
# Should be: @import "catppuccin-macchiato.css";

# Check file exists
ls ~/.config/waybar/catppuccin-macchiato.css
```

---

## wlogout Issues

### wlogout Layout Ignored / Wrong Buttons Shown

**Symptoms:**
- 6 default buttons appear instead of custom layout
- Custom icons not showing

**Cause:**
- Flag collision: `-l` (layout) and `-L` (margin-left) — short flags silently conflict

**Solution:**
Always use long-form flags: `--layout`, `--css`, `--margin-left` etc. Never `-l` or `-L`.

### wlogout Icons Black / Not Showing

**Symptoms:**
- Icons are black or invisible
- `background-image: none` in a `*` selector overrides all icon URLs

**Solution:**
- Never put `background-image: none` in a `*` selector — it silently overrides `#lock`, `#logout` etc.
- SVGs need explicit `fill` attribute — copy system icons and inject `fill="#cad3f5"` via sed.

### wlogout Button Shapes Inconsistent Across Monitors

**Symptoms:**
- Buttons are square on one monitor, tall rectangles on another

**Cause:**
- GTK stretches buttons to fill available height — a wlogout/GTK3 limitation.
- `max-height` in CSS also breaks transparency.

**Workaround:**
- Use `--margin-top` / `--margin-bottom` computed from the focused monitor height to constrain vertical space. See `scripts/wlogout-launch.sh`.
- Button shapes will still vary slightly — no clean fix without switching to a different tool.

---

## Network Issues

### WiFi Not Connecting on Boot

**Symptoms:**
- No internet connection after boot
- Must manually connect each time

**Cause:**
- NetworkManager not enabled
- Auto-connect disabled for network

**Solution:**
```bash
# Enable NetworkManager
sudo systemctl enable NetworkManager
sudo systemctl start NetworkManager

# Enable auto-connect for network
nmcli connection modify "SSID" connection.autoconnect yes
```

---

### Can't Connect to Hidden WiFi Network

**Symptoms:**
- Network not showing in `nmcli device wifi list`
- Connection fails

**Solution:**
```bash
# Connect to hidden network
nmcli device wifi connect "SSID" password "PASSWORD" hidden yes
```

---

## Package Management Issues

### Dashboard "Pending updates" stuck at 0

**Symptoms:**
- Dashboard SystemNotes row shows `0 packages` / `up to date` even though `paru -Syu` finds updates.
- Count only refreshes after a real sync.

**Cause:**
`pacman -Qu` reads the *local cached* sync DB at `/var/lib/pacman/sync/`. That DB only gets refreshed when something runs `pacman -Sy` (with root). Between syncs the count is correct but useless.

**Solution:**
Install `pacman-contrib` and use `checkupdates`, which syncs to a private temp DB without touching the real one:
```bash
sudo pacman -S pacman-contrib
```
`SystemNotes.qml` auto-detects `checkupdates` and falls back to `pacman -Qu` if not installed. Also queries `paru -Qua` for AUR updates (no sync needed — paru hits the AUR RPC directly). Display formats: `up to date`, `N packages`, `N AUR`, `N + M AUR`.

---

### AUR Package Build Fails

**Symptoms:**
- `paru -S package` fails to build
- Compilation errors

**Cause:**
- Missing build dependencies
- Outdated package PKGBUILD

**Solution:**
```bash
# Check build dependencies
paru -Si package-name

# Install base-devel if not already
sudo pacman -S base-devel

# Try cleaning build cache
paru -Scc

# Manual build to see full error
cd ~/.cache/paru/clone/package-name
makepkg -si
```

---

### "Package Not Found" for Known Package

**Symptoms:**
- `pacman -S package` says "target not found"
- Package exists on Arch website

**Cause:**
- Package database not synced
- Package might be in AUR, not official repos

**Solution:**
```bash
# Sync package database
sudo pacman -Sy

# If still not found, try AUR
paru -Ss package-name

# Or search explicitly in AUR
paru -S package-name
```

---

## Clipboard / Waybar / Window Rules

### Clipboard History Empty

**Symptoms:**
- `Super+V` shows no clipboard history
- cliphist returns nothing

**Cause:**
- cliphist daemon not running

**Solution:**
Add to Hyprland or MangoWC autostart:
```conf
exec-once = wl-paste --type text --watch cliphist store
exec-once = wl-paste --type image --watch cliphist store
```

---

### Bluetooth Icon Not Showing in Waybar

**Symptoms:**
- Waybar bluetooth module missing or blank

**Cause:**
- Bluetooth service not enabled

**Solution:**
```bash
sudo systemctl enable --now bluetooth
pkill waybar && waybar &
```

---

### Window Doesn't Float (pavucontrol, file dialogs, etc.)

**Symptoms:**
- Expected floating window opens tiled

**Cause:**
- Missing window rule in compositor config

**Solution (Hyprland):**
```conf
windowrulev2 = float, class:^(pavucontrol)$
windowrulev2 = center, class:^(pavucontrol)$
windowrulev2 = size 800 600, class:^(pavucontrol)$
```

**Solution (MangoWC):**
```conf
windowrule=app_id:pavucontrol,float
windowrule=app_id:pavucontrol,center
```

---

## Battery Alert Service

### battery-alert.service Inactive (Dead) — Never Starts

**Symptoms:**
- `systemctl --user status battery-alert.service` shows `inactive (dead)`
- Logs show `ConditionResult=no`
- No battery notifications at any charge level

**Cause:**
- Service was `WantedBy=graphical-session.target` — MangoWC never activates this target, so the service never starts

**Solution:**
Change the service to use `default.target` instead:
```ini
[Unit]
Description=Battery low alert notifications

[Service]
Type=simple
ExecStart=%h/.local/bin/battery-alert.sh
Restart=on-failure
RestartSec=10
ExecStartPre=/bin/sleep 5

[Install]
WantedBy=default.target
```

The 5s `ExecStartPre` sleep ensures D-Bus is ready for `notify-send` at startup.

```bash
systemctl --user daemon-reload
systemctl --user enable --now battery-alert.service
```

---

## General Troubleshooting Steps

### Autostart/GUI apps can't find `~/.local/bin` binaries (e.g. `cdx`: "No such file or directory")

**Symptoms:**
- An autostarted app (or a terminal it spawns) fails to find a binary in `~/.local/bin` (e.g. `cdx`: `No such file or directory`), though it runs fine from an interactive shell.

**Cause:**
`~/.local/bin` was added to PATH only in `config.fish`, so the systemd session env (which autostart apps inherit) lacked it.

**Fix:**
`config/.config/environment.d/path.conf` with `PATH=$HOME/.local/bin:$PATH` (login-time). For the current session without relogin:
```bash
systemctl --user set-environment PATH="$PATH"  # from a fish shell
```

---

### Debugging Checklist

When something doesn't work:

1. **Check if it's running:**
   ```bash
   pgrep -a program-name
   ps aux | grep program-name
   ```

2. **Check logs:**
   ```bash
   journalctl -xeu service-name
   journalctl -b  # Boot logs
   dmesg | tail -50
   ```

3. **Check config syntax:**
   ```bash
   # For Hyprland
   hyprctl reload 2>&1 | grep -i error
   
   # For JSON files
   cat file.json | jq .
   ```

4. **Test in isolation:**
   - Disable other components
   - Run program manually in foreground
   - Check with minimal config

5. **Verify dependencies:**
   ```bash
   pacman -Qi package-name  # Shows dependencies
   ldd /usr/bin/program     # Shows library dependencies
   ```

6. **Check permissions:**
   ```bash
   ls -la ~/.config/program/
   # Configs should be owned by your user
   # Scripts should be executable (chmod +x)
   ```

---

### Getting Help

**Before asking for help, gather info:**

```bash
# System info
uname -a
cat /etc/os-release

# Package versions
pacman -Q | grep relevant-package

# Config file
cat ~/.config/program/config

# Error messages
journalctl -xeu service-name | tail -50
```

**Where to ask:**
- Hyprland Discord (real-time help)
- r/hyprland (Reddit)
- r/archlinux (for Arch-specific issues)
- Arch Wiki (comprehensive documentation)

---

## Issue Template

When documenting new issues, use this format:

```markdown
### Issue Name

**Symptoms:**
- What you observed
- Error messages

**Cause:**
- Root cause if identified
- Or theories about cause

**Solution:**
\`\`\`bash
# Commands that fixed it
\`\`\`

**Verification:**
- How to confirm it's fixed

**Prevention:**
- How to avoid in future
```

---

---

## Quickshell Issues

### BarPopup not appearing / "Cannot assign to non-existent property leftMargin"

**Symptom:** Bar loads but no hover popups appear. Console shows `Cannot assign to non-existent property "leftMargin"`.

**Cause:** `WlrLayershell` does not have `leftMargin`/`topMargin` properties. Only `namespace`, `layer`, `keyboardFocus` exist on `WlrLayershell`.

**Fix:** Use `PopupWindow` from `Quickshell._Window` instead of `PanelWindow` for floating popups. Set `anchor.item` to the hovered QML item, `anchor.edges: Edges.Bottom`, `anchor.gravity: Edges.Bottom`. The popup positions itself automatically relative to the item.

---

### PopupWindow deprecation warnings (parentWindow / relativeX / relativeY)

**Symptom:** Console shows `PopupWindow.parentWindow is deprecated. Use PopupWindow.anchor.window.`

**Cause:** The old `parentWindow`/`relativeX`/`relativeY` API was replaced by the `anchor` group object (`PopupAnchor`) in a newer Quickshell version.

**Fix:** Use `anchor.item` (anchors to a QML Item directly), `anchor.window` (anchors to a window), `anchor.rect` (Box with x/y/w/h), `anchor.edges`, `anchor.gravity`. The `anchor` property is read-only (non-creatable `PopupAnchor` type) — set its sub-properties directly.

---

### Quickshell bar disappears / stale QML cache after file changes

**Symptom:** Changes to QML files don't take effect, or old warnings persist after fixing them.

**Cause:** Quickshell caches compiled `.qmlc` files. Hot-reload may serve the cached version.

**Fix:** `find ~/.cache -name "*.qmlc" -delete && pkill -f qs` then restart. Also check `/run/user/1000/quickshell/by-id/<latest>/log.log` for actual errors — the log file is always fresh.

---

### Network.qml "Cannot assign to non-existent property" after refactor

**Symptom:** `@services/Network.qml: Error: Cannot assign to non-existent property "ipAddress"` in logs.

**Cause:** Property was renamed/removed from the singleton but the running instance had it cached. The stdout parser was assigning to the old property name.

**Fix:** Clear QML cache (see above) and do a full restart. Hot-reload doesn't always pick up singleton property removals.

---

**Last Updated:** 2026-04-29
- Added Quickshell section (PopupWindow, BarPopup positioning, QML cache, singleton property changes)

---

## Quickshell Issues

### OSD appears on wrong screen / all screens

**Symptom:** Volume/brightness OSD shows on laptop screen instead of the focused monitor, or on all screens.

**Cause 1:** `MangoWC.qml` selmon parser was broken — set `entry.focused = (parts[2] !== undefined)` which is always true, so every output overwrote `focusedOutput`.
**Fix 1:** Parse correctly: `entry.focused = parts[2] === "1"`.

**Cause 2:** `osdVariants.instances` iteration to find focused screen didn't work reliably.
**Fix 2:** Put the filter in `Osd.qml` itself: `visible: shown && screen.name === Services.MangoWC.focusedOutput`. Call `show()` on all instances — only the one matching focused output becomes visible.

---

### White halo / pixelated border around bar, popups, OSD

**Symptom:** Bright white fringe around rounded-corner panels on landscape/laptop monitors. Portrait monitor unaffected.

**Cause:** SceneFX `blur_layer=1` blurs the full rectangular surface bounding box. Rounded-corner rectangles clip their content but the blurred pixels outside the corners remain visible as a white fringe. Layerrule `noblur` per-surface is unreliable.

**Fix:** Set `blur_layer=0` in mango.conf. Compensate by raising `glassBg` opacity (0.96) and `glassBgLight` (0.93) so panels are readable without blur-behind.

---

### Bar disappears after mango-reload.sh

**Symptom:** Running `mango-reload.sh` (Super+Shift+R) kills the bar and it never comes back.

**Cause:** `mango-reload.sh` kills quickshell before reloading MangoWC (to avoid duplicate instances on exec-once). But `exec-once` doesn't re-run on config reload, so quickshell was never relaunched.

**Fix:** Added relaunch at end of `mango-reload.sh`: `sleep 0.3 && env QT_WAYLAND_DECORATION=none quickshell -p ~/.config/quickshell &`

---

### Qt 6.11.0 → 6.11.1 system update breaks Quickshell: "Type X unavailable" cascade

**Symptom (2026-06-02, mid-Sprint 19):** After `pacman -Syu` brought Qt to 6.11.1, Quickshell logs:

```
WARN: Quickshell was built against Qt 6.11.0 but the system has updated to Qt 6.11.1 without rebuilding the package.
ERROR: Failed to load configuration
ERROR:   caused by @shell.qml[167:5]: Type Shell.ShellSurface unavailable
ERROR:   caused by @Modules/Shell/ShellSurface.qml[97:9]: Type Sides.SideLoader unavailable
ERROR:   caused by @Modules/Shell/Sides/SideLoader.qml[35:9]: Type Strip unavailable
ERROR:   caused by @Modules/Shell/Sides/Strip.qml[282:1]: Expected token `}'
```

Bar comes back after fixing Strip.qml's brace, but strip popups stay empty:

```
WARN scene: @Widgets/Strip/CcIcon.qml[4:1]: StripIconBase is not a type
WARN scene: @Modules/Shell/Sides/BarWidgetLoader.qml[26:5]: Required property widgetId was not initialized
```

**Cause:** Qt 6.11.1 became stricter on two latent issues that 6.11.0 silently tolerated:
1. `Strip.qml` was missing the closing `}` for its `Shape { id: card }` block — never caught by the older parser.
2. ListModel role auto-binding no longer fills *inherited* required properties on a delegate. Bar.qml's pattern `delegate: BarWidgetLoader { required property string widgetId }` (re-declaring the inherited `widgetId`) used to work in 6.11.0; in 6.11.1 the re-declared property shadows the inherited one and only the inherited slot ends up set, so `widgetId` reads empty.
3. Files loaded dynamically via `Loader.setSource()` (StripWidgetLoader does this for the strip icons) no longer auto-import their own directory. Sprint 18 deleted `qmldir` files relying on directory-as-module resolution, which still worked for static imports. Dynamic-load lost it.

**Fixes:**
1. Strip.qml: add the missing `}` to close `Shape { id: card }` (between iconArea's close and the outer Item's close).
2. Bar.qml: change all three Repeater delegates from `required property string widgetId` to `required property var model` + explicit `widgetId: model.widgetId`. Now the inherited slot is set directly via binding.
3. Restore `Widgets/Strip/qmldir` with `StripIconBase 1.0 StripIconBase.qml` so dynamically-loaded sibling types resolve.
4. **Also recommended:** `paru -S quickshell` to rebuild the package against current Qt — eliminates the version-mismatch warning at the top of the log.

**Generalised lesson:** Qt point releases (e.g. 6.x.0 → 6.x.1) can tighten QML parsing rules. When you see a cascade of "Type X unavailable" errors, the root cause is usually the *last* line in the cascade — a parse error in a leaf file. Always also rebuild Quickshell against the new Qt version (`paru -S quickshell`); the explicit "must be rebuilt" warning is real.

---

### Strips all render the same length regardless of icon count

**Symptom:** left/right/bottom strips (in the live frame, not edit mode) no longer size to their icon count — every strip is the same, over-long, and its icons sit too far apart.

**Cause:** `Strip.qml` floored its along-axis body at `_expanded` (`_bodyAxis = max(_expanded, _iconsLen + 2*padLong)`), and `ShellConfig.setSideType` wrote `expanded: 240` on every strip/holder flip. Once a side had been flipped to strip via the builder's type switch, `240` dominated `_iconsLen`, pinning the body to 240px (and spreading icons across it). `_defaults` used `expanded: 44`, so the bug only surfaced after a type-flip. `sideExpanded`/`expanded` is used *nowhere else* — it was effectively a vestigial length floor.

**Fix (commit `5e07889`):** decouple `_bodyAxis` from `_expanded` — floor at one icon (`max(_iconSize + 2*_padLong, _iconsLen + 2*_padLong)`) so strips always size to their icons; this repairs already-written `expanded:240` configs without a rewrite. Also changed `setSideType`'s seed from `240` → `44` for consistency with `_defaults`.

---

### "Windows suddenly have huge margins to the frame" after builder/testing

**Symptom:** tiled windows gain large gaps to the shell frame and each other, seemingly after shell edits.

**Cause:** **not a shell bug** — it's runtime MangoWC gaps. `SUPER + =` is bound to `incgaps 5` (and `SUPER + -` to `-5`); a stray press grows live inner gaps. `incgaps` is runtime-only, never persisted, so `config.conf` still shows `gappih/gappiv=8`, `gappoh/gappov=0`, and the shell exclusion (`sideSize + outerGap`, in `ShellExclusions.qml`) is unchanged.

**Fix:** `SUPER + SHIFT + R` (full reload) re-sources `config.conf` and resets live gaps; or tap `SUPER + -` to wind them back down. Rule of thumb: window-to-frame spacing is compositor gaps + shell exclusion — neither is touched by strip/bar/builder QML edits, so check runtime gaps first.

---

### A panel's rows float mid-card instead of sitting under the title

**Symptom:** a card showing fewer rows than usual (System Notes with 2 stats selected) centres them vertically; `Layout.alignment: Qt.AlignTop` on the grid does nothing.

**Cause:** a child *layout* (GridLayout/ColumnLayout/RowLayout) inside a layout defaults to `Layout.fillWidth` **and** `Layout.fillHeight: true`, so it stretches to the whole cell and spreads its own rows; the alignment applies to an item that already fills the cell.

**Fix (`cef5002`):** `Layout.fillHeight: false` on the inner layout, then `Layout.alignment: Qt.AlignTop`.

---

### Every `Config.get()` binding re-evaluates on any settings change

**Symptom:** a binding like `Logic.selection(Persistence.Config.get("dashboard.notes"))` hands out a new array whenever *any* key is written (theme, frame radius, …); Repeaters over it rebuild their delegates. Probe: 3 unrelated `Config.set()` → 5 change events.

**Cause:** `Config.get()` walks the single `property var _data`, and `Config.set()` deep-clones and reassigns `_data` for every key — there is no per-key change signal.

**Fix:** compare by value where it matters: bind a `JSON.stringify(...)` string, and assign the real property from `on<Key>Changed` (SystemNotes `_selKey`). A per-key signal in Config is the proper fix (follow-up).

---

### `qmltestrunner` can't load a service that imports `Quickshell.*`

**Symptom:** a test importing `Services/...Foo.qml` fails on `import Quickshell.Io` (module plugin not found).

**Cause:** Quickshell's QML types are compiled into the `qs` binary; `/usr/lib/qt6/qml/Quickshell/*/qmldir` marks the plugins optional with `prefer :/qt/qml/...` resources only `qs` has.

**Fix:** put testable logic in a plain `.pragma library` JS file next to the service (`ShellConfigLogic.js`, `SystemNotesLogic.js`), have the service delegate to it, and import the JS from `tests/qml/tst_*.qml`. Run with `tests/run.sh`.

---

### MangoService "exponential backoff" never backs off (fixed 2026-09-29, `4a4d6e0`)

**Symptom:** when `mmsg` can't reach Mango, the three `mmsg watch` streams retried every ~1 s forever.

**Cause:** `_scheduleRestart` doubled `timer.interval`, but each restart Timer's `onTriggered` reset `interval = 500` first, so every retry waited 1 s (`Services/Compositor/MangoService.qml`).

**Fix:** per-Process `_startedAt`; the interval resets to 500 ms only after a stream stayed up 10 s+ (the `Network.qml` nmcli pattern), else doubles to an 8 s cap (item_131). Note: a missing binary never loops at all: Quickshell 0.3.1 logs "Process failed to start" and emits no `exited`. A generic compositor backend is still open.

---

### Quickshell FileView `watchChanges` does not reload by itself (fixed for Config 2026-09-29, `bd39a70`)

**Symptom:** hand edits to `~/.config/archeotech/config.json` never reached the running shell, although `Config.qml` said it "picks up external edits (watchChanges)".

**Cause:** `watchChanges: true` only emits `fileChanged()`; the handler must call `reload()`. `Commons/Appearance.qml` works around the same thing by resetting the path.

**Fix:** `onFileChanged: reload()` in `Services/Persistence/Config.qml`, with `_parse()` guarded: invalid text keeps the current config (never `{}`: the next `set()` would save that), our own last writes and unchanged content are skipped, and once loaded a pending save wins (item_132). Any other FileView relying on `watchChanges` alone has the same gap.

---

### Volume stuck in the shell while keys still work (Bluetooth headset) (fixed 2026-09-30, `31e9e7e`)

**Symptom:** OSD pill and bar volume frozen (e.g. 40%) on a Bluetooth headset; scrolling the bar changes the number but not what you hear, while the keyboard/rotary encoder (`wpctl set-volume @DEFAULT_AUDIO_SINK@`) changes the real volume.

**Cause:** `Services/Media/Audio.qml` used one `PwObjectTracker` for `[sink, source]`. A headset switching profile adds/removes its mic node, rewriting that list; the sink could end up unbound, and an unbound `PwNode.audio` neither updates nor accepts writes. A fresh Quickshell saw the right node and volume (read-only probe `qs -p` with only `Pipewire.defaultAudioSink`), so the API itself was fine.

**Fix:** one tracker per device. Workaround before the fix: SUPER+SHIFT+R. Diagnose: `wpctl get-volume @DEFAULT_AUDIO_SINK@` vs the shell's value; `pw-metadata 0 | grep default` (configured vs actual default can differ: here Headphones vs Jabra). Also fixed alongside: OSD `visible` binding loop (`7541d31`). Confirmed by the owner 2026-09-30: after a Jabra reconnect the OSD and bar follow the encoder and bar scroll changes the headset volume. Note: `archeotech-live.sh promote` only hot-reloads QML; PipeWire node state lives in the qs process, so a node already stuck unbound needs SUPER+SHIFT+R once.

---

### logics: `flow repair links` / `repair ac-traceability` edit docs outside the chain

**Symptom:** after `flow repair links <task>`, `prod_001` was rewritten (Status → Settled, its 60-item backlog list cut to one item); `flow repair ac-traceability req_005_…` appends placeholder AC lines to every closed task of the request.

**Fix:** `git status logics` after either command and `git checkout --` any already-committed doc it touched outside the chain you are working on (recorded in the shell-item skill).

Same family: `flow progress task task_031_… --progress 30%` (an orchestrator) rewrote `> Progress` on all 39 linked backlog items, *lowering* item_103 from 80% to 65%. Restore `logics/backlog` from HEAD after it, or leave orchestrator progress alone.

---

**Last Updated:** 2026-09-29

## Opacity preset: open windows keep their old transparency (2026-09-30)
- **Symptom:** Settings → Appearance → Opacity → Solid, but a window that was already open stays see-through.
- **Cause:** two layers. kitty's SIGUSR1 reload never re-applies `background_opacity` to open OS windows (fixed: socket-only remote control in `kitty.conf` + `kitty @ set-background-opacity --all` from theme-switch.py). mango 0.17.4 assigns `focused_opacity`/`unfocused_opacity` to a window only when it maps (`src/mango.c:3848`); `reload_config` and `setoption` affect new windows only.
- **Fix/workaround:** kitty is exempt from mango opacity (windowrule `appid:kitty` 1.0/1.0), so it follows the preset live; other apps: reopen the window. kitty windows started before the `listen_on` line / the rule need one restart.

## Super+number binds wrong on AZERTY after a mango update (2026-10-06)
- **Symptom:** after updating to mangowm 0.17.5, Super+7 opened the scratchpad terminal and Super+5 did nothing; other tags worked. Happened on the external QWERTY keyboard too: the binds are resolved through the CONFIGURED layouts (fr first), not the keyboard in use, and both keyboards send the same keycodes. Owner confirmed fixed 2026-10-06.
- **Cause:** a plain `bind=` keysym is resolved to a physical key through the FIRST xkb layout (`xkb_rules_layout=fr,us` → fr) at every shift level. On AZERTY `grave` is AltGr+7 and `bracketleft` is AltGr+5, so the scratchpad and group-tab binds (defined earlier in the file) claimed those keys before the `view` binds. `minus` (6) and `backslash` (8) collide too but are defined after the tag binds, so the tag still won. (Older mango resolved through a fixed `us` fallback keymap.)
- **Fix:** number-row, scratchpad, group-tab and gap binds use `code:` (physical keycodes: 10-19 number row, 49 TLDE, 34/35 AD11/12, 20/21 AE11/12). `binds=` lines match the symbol and are unaffected. Check a new config with `mango -p -c <file>`; reload with SUPER+SHIFT+R.

## Display profiles (item_135, 2026-10-06)
- Profiles live in `~/.config/archeotech/displays.json`, managed by archeotech-shell `scripts/display-profile.py` (Settings → Display → Profiles; `display-profile.py status` in a terminal). The hotplug daemon (`monitor-hotplug.sh` → `monitor-apply.sh`) runs `display-profile.py apply` first; the legacy hard-coded layouts in `monitor-apply.sh` only run when NO profiles exist (exit 5) or the tool is missing.
- **A re-enabled output lands at the wrong place:** mango places an output it has just turned back on to the right of the others and ignores the requested position; `apply` verifies the read-back and re-applies once (the output exists then, the position sticks).
- **Notifications:** "Display profile: X" / "New display setup" (profiles exist but none covers the connected monitors) are shown when the SET of monitors changes, i.e. on dock/undock, even when mango's own monitor rules already restored the layout; a reload with the same monitors stays silent (`$XDG_RUNTIME_DIR/display-profile.last-set`). Before 24aa789 a re-dock that mango had already arranged was silent (owner, 2026-10-07).
- **Profiles vanished:** a corrupt `displays.json` is kept as `displays.json.bad` and read as empty; restore it from there.
- Monitors with no (or a placeholder) EDID serial are identified by connector, so moving one to another port makes its profile not match.

## Per-keyboard layouts (Settings → Input, item_136, 2026-10-07)
- **Rules never applied, not even after a re-login (2026-10-12): the include path.** mango 0.17.5 resolves `source`/`source-optional` paths: `./x` relative to the config dir, `~/x` from HOME, anything else **as given, i.e. relative to mango's working directory**. `source-optional=archeotech-input.conf` therefore loaded nothing, and `source-optional` is silent when a file is missing. Fixed: `source-optional=~/.config/mango/archeotech-input.conf` (dotfiles 716f157). Test includes with `shot.sh --mango-include <file>` (sources it through `~` in the fake home; a bogus rule must show up in `<run>/log/mango.log`).
- **Keyboards list:** only devices with letter keys (KEY_A/Q/Z in `/proc/bus/input/devices`) are shown, so media-key devices (Bluetooth headphones AVRCP) disappear; a Logitech mouse receiver advertises a full keyboard and has to be hidden by hand ("Not a keyboard", archeotech-shell 1f37cc0).
- mango 0.17.5 `devicerule=name:<vendor:product:name>,kb_layout:..` gives that keyboard its own keymap (identifiers from `mmsg get all-devices`; `matched: true` once a rule applies). One layout per rule: `kb_layout:us,fr` is rejected ("Invalid device rule format: fr", the comma splits the rule), so a keyboard with a rule has no Alt+Shift switch; QWERTY + French accents = `kb_variant:altgr-intl`. The docs spell it `device_rule`; the 0.17.5 binary only knows `devicerule`.
- **Rules apply only when a device appears** (mango 0.17.5 source: `keyboard_create()`; `reload_config` re-applies pointer/touchpad settings via `reapply_pointer` but never device rules). After changing a keyboard's layout: replug it, or log in again for the built-in keyboard. **Fixed upstream** (mango main `src/config/reapply.c` `reapply_keyboard()` re-applies device rules to existing keyboards on reload), not in a release as of 2026-10-07; once mango > 0.17.5 is installed, drop the replug/relog wording in `InputPane.qml` `_status()`. Matching is exact on the device name or the `vendor:product:name` identifier.
- The shell writes `~/.config/mango/archeotech-input.conf` (only changed keys + rules), sourced at the end of the input section of `config.conf`, then reloads mango keeping the active layout. Status "Not applied" = mango rejected the rule; check its log. Test rule syntax safely with `shot.sh --mango-line '<line>'` and read `<run>/log/mango.log`; `mango -p` does NOT validate rules.

## Keyboard panel (Super+K / Super+Shift+K, items 144/145, 2026-10-12)
- **Data:** archeotech-shell `scripts/keymap-data.py` prints the keyboards (Settings → Input + global layouts), each layout's keys, character combos and per-keycode labels. Run it by hand (`HOME=/home/corvus python3 scripts/keymap-data.py | jq .errors`) when the panel says "Skipped: …" or "Could not read the keyboard layouts" (needs `xkbcli`, from libxkbcommon).
- **A shortcut shows the wrong key:** `code:N` binds are physical keys and are labelled with the SELECTED keyboard's key (Super+1 on the US Ajazz = Super+& on the AZERTY); pick the keyboard you are using in the diagram's dropdown. Keysym binds (`SUPER,q`) show the keysym.
- **A character combo is missing:** only dead-key sequences from the system Compose table (`/usr/share/X11/locale/<locale>/Compose`) are listed; a personal `~/.XCompose` is not read.
- **Quickshell IpcHandler: every function inside it is parsed as an IPC call**; an untyped argument is refused at load ("Type of argument 1 (t: QVariant) cannot be used across IPC") and the handler's other functions are not affected but the helper is dead. Keep helpers outside the handler (`shell._keyboardTab`) and type IPC arguments (`function toggle(id: string)`).
- **shot.sh probes for panels:** tie the probe Timer to the panel being open and its data loaded (`running: root._panelOpen && root._data !== null`) with a short interval (~150 ms); a 1 s+ timer fires after the capture and the render shows the untouched state.


### mango 0.18 renamed config keys (2026-10-20)
- 0.18.1 only accepts the snake_case names (`monitor_rule`, `window_rule`, `border_px`, `gap_inner_horizontal`, `shadows_color`, `focus_color`, `exec_once`, `source_optional`, …); old ones log `Unknown keyword`. Converted in `config/.config/mango/config.conf` (895795b, 0b890aa). Older entries above keep the 0.17 names on purpose.
- Headless check: strip comments and `bind*`/`exec*`/`source*` lines from the config, pass the rest to `archeotech-shell/scripts/shot.sh --fresh --keep --mango-include <file> out.png`, then grep `<run>/log/mango.log` for `Unknown keyword` (a deliberate `borderpx=2` in the file shows up, so the check is live). Result: no errors. Binds/exec_once are not covered by this check.
- Not done here (other repo): `archeotech-shell` still writes `devicerule=` (Services/Hardware/Input.qml) and `shot.sh` uses `source-optional`, `bordercolor|focuscolor|urgentcolor|shadowscolor`, and a command-guard regex on the old names; they need the same rename.

### arch-update tray icon missing (item_173, 2026-11-09)
- `arch-update-tray` registers once with `org.kde.StatusNotifierWatcher` (quickshell owns it) and exits with `ServiceUnknown` if the watcher is not up yet; it never retries. A fixed `sleep 3` in `exec_once` can lose that race at login.
- Fix: the mango `exec_once` line loops on `busctl --user status org.kde.StatusNotifierWatcher` before `arch-update --tray` (27a9468).
- `exec_once` only runs at mango start; SUPER+SHIFT+R does not start the applet. Start it by hand with `systemd-run --user --unit=arch-update-tray /usr/lib/arch-update/arch-update-tray` (clean user-manager env). Never from a Claude Code `!` shell: the applet and every kitty it opens inherit the sandbox `HOME` (kitty loses its theme) and the Claude session variables (2026-11-09). Check registration: `busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems`.

### update-dev-tools fails right after resume (item_172, 2026-11-16)
- The timer is `Persistent=true`, so a run missed during suspend fires the second the laptop resumes, before Wi-Fi is back; `network-online.target` does not cover a resume. 2026-11-16 08:57:05: `cdx update` failed on DNS, `logics-manager update` hit its 60 s npm timeout.
- Fix: `scripts/update-dev-tools.sh` waits until `getent hosts github.com registry.npmjs.org` resolves (up to 30 min, then tries anyway; raised from 5 min since Wi-Fi on a train can take a while) and retries each tool up to 3 times, 60 s apart. Script and units are now tracked (`scripts/`, `config/.config/systemd/user/update-dev-tools.{service,timer}`) and linked by `install.sh`. Logs: `journalctl --user -u update-dev-tools.service`.

### Dark theme leaves GTK3 apps (Thunar) white (2026-11-24)
- GTK3 ships no built-in `Adwaita-dark` (it comes from gnome-themes-extra), so `gtk-theme-name=Adwaita-dark` fell back to light Adwaita. The non-Catppuccin dark themes also lacked `mode`, so the shell treated them as light.
- Fix (shell dcdb715): theme.json `"mode": "dark"`; `theme-switch.py apply_gtk` writes `gtk-application-prefer-dark-theme` and gsettings `color-scheme` from the mode, with `gtk.theme` plain `Adwaita`. Running GTK apps keep the old look until restarted (`thunar -q`).

## `stow -R config` aborts: "existing target is not owned by stow" (fixed 2026-11-24)
Stow only replaces links it created itself (relative ones into the repo). Fourteen
absolute links (`ln -s /home/corvus/Projects/...`) blocked every run, so stow had
silently stopped deploying anything since about February: environment.d/*.conf,
swaync, waypaper and wlogout made by hand, plus systemd/user units that
`install.sh enable_user_services` re-created with its own `ln -sf` loop on every run.
Fix: removed the loop (stow links unit files into an existing systemd/user folder),
deleted the 14 links after checking each pointed at its repo file, ran `stow -R`.
**Never `ln -s` a file that lives under `config/`; add it to the repo and restow.**
Check: `stow -n -v -t ~ config` prints nothing but the simulation warning.

## Presentation mode leaves open windows glass (fixed 2026-12-03)
Before mango 0.19, a window's opacity was fixed when it opened: setoption and
reload_config only reached windows opened later, and mango's own auto-reload
(any config.conf write, e.g. theme-switch) silently undid the setoption values.
Fix (3d9cc2b): the mode is a config include (`source_optional=~/.config/mango/archeotech-present.conf`,
last line of config.conf, symlinked into $XDG_RUNTIME_DIR) plus `reload_config`;
0.19's reload re-applies opacity to every open window.
**After a mango upgrade the OLD binary keeps running until logout** (Super+Shift+R
does not restart it): the fix did nothing on 0.19.6-installed / 0.18.6-running.
Check `mmsg get version` (the running one), not `mango -v` (the installed one).
The script now warns when the running mango predates 0.19 (db2b64b).

## GTK apps hang on open: gvfsd-metadata wedged (item_186, 2026-12-15)
Symptom: Thunar (Super+D), LibreOffice and other GTK apps stop opening, all at
once. gdb on the stuck app shows the main thread in `g_dbus_proxy_call_sync`
from `libgvfsdbus.so`, called by `gdk_pixbuf_loader_close`. `gvfsd-metadata`
sits at hundreds of MB to GB RSS with minutes of CPU (1.3 GB, 78 min on 2026-11-24).
**Fix: `pkill -x gvfsd-metadata`.** It restarts on demand at about 9 MB; every
app recovers at once.
Cause (reproduced in a private D-Bus session): `gio trash --empty` deletes
through gvfsd-trash, and gvfsd-metadata gets one call per file. 100k files took
it from 6 MB to 200 MB in 10 s; 200k files to 222 MB in 20 s and 9 min of CPU
before it was killed. `gio trash <tree>` itself leaves it flat (one rename).
Emptying with `rm -rf ~/.local/share/Trash/{files,info,expunged}` leaves it at 6 MB.
Guards: `disk-report.sh` prints the rm command for the Trash and flags
gvfsd-metadata above `GVFS_META_MAX_MB` (200); `disk-alert.sh` (hourly) sends a
"File metadata service stuck" notice with the fix. Glycin, bwrap, fontconfig and
environment.d were ruled out.
