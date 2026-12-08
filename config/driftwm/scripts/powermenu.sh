#!/bin/sh
# Ctrl+Alt+Delete session menu (fuzzel).
pkill -x fuzzel && exit 0
choice=$(printf '%s\n' "  Lock" "󰤄  Suspend" "󰍃  Log out" "  Reboot" "  Power off" \
    | fuzzel --dmenu --prompt="session › " --lines=5 --width=22)
case "$choice" in
    *Lock)      exec ~/.config/driftwm/scripts/lock.sh ;;
    *Suspend)   exec loginctl suspend ;;
    *"Log out") exec driftwm msg action quit ;;
    *Reboot)    exec loginctl reboot ;;
    *"Power off") exec loginctl poweroff ;;
esac
