#!/bin/sh
# Clipboard history (cliphist + fuzzel). `-d` deletes the picked entry instead.
pkill -x fuzzel && exit 0
if [ "$1" = "-d" ]; then
    cliphist list | fuzzel --dmenu --prompt="delete › " --width=60 | cliphist delete
else
    sel=$(cliphist list | fuzzel --dmenu --prompt="clip › " --width=60) || exit 0
    printf '%s' "$sel" | cliphist decode | wl-copy
fi
