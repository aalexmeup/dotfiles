#!/usr/bin/env bash
# Idle handling for a desktop (no backlight): lock after 10 min.
# Also used by the stats widget's caffeine toggle. Needs: swayidle.
command -v swayidle >/dev/null || exit 0
LOCK=~/.config/driftwm/scripts/lock.sh
exec swayidle -w \
    timeout 600 "$LOCK" \
    before-sleep "$LOCK"
