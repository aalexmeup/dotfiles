#!/usr/bin/env bash
# Copy the live configs from $HOME into this repo and refresh package lists.
# Run this whenever you've changed something, then commit.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

CONFIGS=(
  driftwm hypr caelestia kitty foot waybar fuzzel swaync swayosd rofi
  fish starship.toml fastfetch btop cava micro htop nvtop
  gtk-3.0 gtk-4.0 qt5ct qt6ct fontconfig xsettingsd
  dinit.d uwsm autostart picom flameshot wal zed mimeapps.list
)
HOME_FILES=(.bashrc .bash_profile .xinitrc .gtkrc-2.0)
ICONS=(elementary-pastel)

EXCLUDES=(
  --exclude='.venv/' --exclude='__pycache__/' --exclude='.git/'
  --exclude='*.bak' --exclude='*.~[0-9]*~' --exclude='.kitty_socket-*'
  --exclude='/kitty' --exclude='/kitty-configs/'  # kitty: self-symlink + nested repo
  --exclude='fish/fish_variables'
)

mkdir -p config home icons packages
for c in "${CONFIGS[@]}"; do
  [ -e "$HOME/.config/$c" ] || { echo "skip (missing): $c"; continue; }
  if [ -d "$HOME/.config/$c" ]; then
    rsync -a --delete "${EXCLUDES[@]}" "$HOME/.config/$c/" "config/$c/"
  else
    cp -a "$HOME/.config/$c" "config/$c"
  fi
done
for f in "${HOME_FILES[@]}"; do [ -e "$HOME/$f" ] && cp -a "$HOME/$f" "home/$f"; done
for i in "${ICONS[@]}"; do rsync -a --delete "$HOME/.local/share/icons/$i/" "icons/$i/"; done

pacman -Qqen > packages/pacman.txt   # explicitly installed, from repos
pacman -Qqem > packages/aur.txt      # explicitly installed, AUR / foreign
echo "synced. review with: git status"
