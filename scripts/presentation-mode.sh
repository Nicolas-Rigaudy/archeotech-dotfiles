#!/bin/bash
# presentation-mode.sh — Every window goes fully opaque (no wallpaper showing
# through it) while presenting / screen-sharing, then back to glass.
#
# How (mango 0.19.6+):
#   - mango: the mode is a config include. config.conf ends with
#     `source_optional=~/.config/mango/archeotech-present.conf`; ON writes
#     $XDG_RUNTIME_DIR/presentation-mode.conf (opacity 1.0 globally plus a
#     catch-all window_rule, so per-app glass rules such as Zen's lose too),
#     points that include at it and runs `mmsg dispatch reload_config`. Since
#     0.19 a reload re-applies opacity to every OPEN window (reapply_property ->
#     reset_fixed_rule_properties, drawn at the next frame), so LibreOffice,
#     Godot, games and windows already open all go opaque at once. Being in the
#     config, the mode also survives the reloads mango does by itself when
#     config.conf changes (theme-switch, Settings): the old setoption approach
#     was silently undone by those while the state file still said "on".
#     The include is a symlink into $XDG_RUNTIME_DIR, so a fresh login always
#     starts with the mode off, like the state file.
#   - kitty -> background_opacity 1 on every instance (kitty draws its own
#     transparency and switches live over its socket).
# OFF removes the runtime file (the include then loads nothing), reloads, and
# restores kitty from kitty/current-theme.conf: every window is glass again.
# Side effect: a reload re-applies the monitor_rule lines, as SUPER+SHIFT+R does.
#
# Usage:
#   presentation-mode.sh            Toggle (default)
#   presentation-mode.sh on|off     Force a state
#   presentation-mode.sh status     Print current mode
#
# Keybind: Super+Shift+O

set -u

KITTY_THEME="$HOME/.config/kitty/current-theme.conf"
STATE="${XDG_RUNTIME_DIR:-/tmp}/presentation-mode.state"
RT="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
INCLUDE="$HOME/.config/mango/archeotech-present.conf"   # sourced by config.conf
OVERRIDE="$RT/presentation-mode.conf"                    # what it points at

mango_reload() { mmsg dispatch reload_config >/dev/null 2>&1 || true; }

mango_opaque_on() {
    cat > "$OVERRIDE" <<'CONF'
# Written by presentation-mode.sh (ON). Removed when the mode turns off.
focused_opacity=1.0
unfocused_opacity=1.0
window_rule=focused_opacity:1.0,unfocused_opacity:1.0,app_id:.*
CONF
    ln -sfn "$OVERRIDE" "$INCLUDE"
    mango_reload
}

mango_opaque_off() {
    rm -f "$OVERRIDE"
    mango_reload
}

kitty_opacity() {
    local sock
    for sock in "$RT"/kitty-*; do
        [ -S "$sock" ] || continue
        timeout 3 kitty @ --to "unix:$sock" set-background-opacity --all "$1" >/dev/null 2>&1 || true
    done
}

kitty_default_opacity() {
    local v
    v=$(grep -E '^background_opacity' "$KITTY_THEME" 2>/dev/null | head -1 | awk '{print $2}')
    echo "${v:-1}"
}

notify() {
    command -v notify-send >/dev/null 2>&1 &&
        notify-send -a "Presentation" -t 2000 "$1" "$2" 2>/dev/null
    return 0
}

# The running compositor, not the installed one: after a mango upgrade the old
# binary keeps running until logout, and before 0.19 a reload never reaches
# windows already open (2026-12-03: 0.19.6 installed, 0.18.6 still running).
mango_too_old() {
    local v
    v=$(mmsg get version 2>/dev/null | sed -n 's/.*"version":"\([0-9.]*\).*/\1/p')
    [ -n "$v" ] && [ "$(printf '0.19\n%s\n' "$v" | sort -V | head -1)" != "0.19" ]
}

present_on() {
    if mango_too_old; then
        notify "󰐯 Presentation mode: log out first" \
            "Running mango is older than 0.19: open windows stay glass until you log out and back in"
    fi
    kitty_opacity 1
    mango_opaque_on
    echo "on" > "$STATE"
    notify "󰐯 Presentation mode ON" "All windows are opaque"
}

present_off() {
    kitty_opacity "$(kitty_default_opacity)"
    mango_opaque_off
    echo "off" > "$STATE"
    notify "󰐯 Presentation mode OFF" "Windows are glass again"
}

current_mode() { [ -f "$STATE" ] && cat "$STATE" || echo "off"; }

case "${1:-toggle}" in
    on)     present_on ;;
    off)    present_off ;;
    status) current_mode ;;
    toggle) if [ "$(current_mode)" = "on" ]; then present_off; else present_on; fi ;;
    *)      echo "usage: presentation-mode.sh [on|off|toggle|status]" >&2; exit 2 ;;
esac
