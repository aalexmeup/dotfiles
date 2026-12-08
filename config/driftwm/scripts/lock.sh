#!/bin/sh
# Rose Pine (dark) swaylock. Needs: swaylock (pacman -S swaylock).
if ! command -v swaylock >/dev/null; then
    notify-send -u critical "Lock" "swaylock not installed — pacman -S swaylock"
    exit 1
fi
exec swaylock -f -F -k -l \
    --color 191724 \
    --inside-color 1f1d2e --inside-clear-color 1f1d2e --inside-ver-color 1f1d2e --inside-wrong-color 1f1d2e \
    --ring-color 26233a --ring-clear-color f6c177 --ring-ver-color 9ccfd8 --ring-wrong-color eb6f92 \
    --key-hl-color 9ccfd8 --bs-hl-color eb6f92 \
    --line-color 00000000 --line-clear-color 00000000 --line-ver-color 00000000 --line-wrong-color 00000000 \
    --separator-color 00000000 \
    --text-color e0def4 --text-clear-color e0def4 --text-ver-color e0def4 --text-wrong-color eb6f92 \
    --layout-bg-color 26233a --layout-text-color e0def4 --layout-border-color 00000000 \
    --indicator-radius 90 --indicator-thickness 8 \
    --font "JetBrainsMono Nerd Font"
