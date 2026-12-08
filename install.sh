#!/usr/bin/env bash
# Install packages and configs on a fresh Artix/Arch machine.
#   ./install.sh            packages + configs
#   ./install.sh --configs  configs only
#   ./install.sh --packages packages only
# Existing files are moved to ~/.config/cfg_backups/pre-dotfiles-<date>/ first.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
REPO=$PWD
DO_PKGS=1 DO_CFGS=1
case "${1:-}" in
  --configs)  DO_PKGS=0 ;;
  --packages) DO_CFGS=0 ;;
  "") ;;
  *) echo "usage: $0 [--configs|--packages]"; exit 1 ;;
esac

log() { printf '\033[1;96m==>\033[0m %s\n' "$*"; }

install_packages() {
  log "Updating system and installing repo packages"
  sudo pacman -Syu --needed --noconfirm base-devel git rsync
  # skip anything not in the configured repos (e.g. Arch-only vs Artix-only names)
  mapfile -t avail < <(comm -12 <(sort packages/pacman.txt) <(pacman -Slq | sort -u))
  missing=$(comm -23 <(sort packages/pacman.txt) <(printf '%s\n' "${avail[@]}"))
  [ -n "$missing" ] && echo "not in repos, skipped: $(echo $missing)"
  sudo pacman -S --needed --noconfirm "${avail[@]}"

  local helper
  helper=$(command -v paru || command -v yay || true)
  if [ -z "$helper" ]; then
    log "Installing yay (AUR helper)"
    tmp=$(mktemp -d)
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    helper=yay
  fi
  log "Installing AUR packages with $(basename "$helper")"
  "$helper" -S --needed --noconfirm $(grep -v '^yay\(-bin\)\?$\|^paru' packages/aur.txt) || \
    echo "some AUR packages failed; re-run: $helper -S --needed - < packages/aur.txt"
}

install_configs() {
  local bak="$HOME/.config/cfg_backups/pre-dotfiles-$(date +%y%m%d_%H%M%S)"
  mkdir -p "$bak" "$HOME/.config" "$HOME/.local/share/icons"
  log "Installing configs (backups in $bak)"

  place() { # place <src> <dest>
    local src=$1 dest=$2
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$bak/$(dirname "${dest#$HOME/}")"
      mv "$dest" "$bak/${dest#$HOME/}"
    fi
    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest"
    echo "  $dest"
  }

  for p in config/* config/.[!.]*; do [ -e "$p" ] && place "$p" "$HOME/.config/${p#config/}"; done
  for p in home/.[!.]* home/*;     do [ -e "$p" ] && place "$p" "$HOME/${p#home/}"; done
  for p in icons/*;                do [ -e "$p" ] && place "$p" "$HOME/.local/share/icons/${p#icons/}"; done

  # driftwm widgets are a uv project; rebuild their venv
  if command -v uv >/dev/null && [ -f "$HOME/.config/driftwm/scripts/widgets/pyproject.toml" ]; then
    log "Setting up driftwm widget venv"
    (cd "$HOME/.config/driftwm/scripts/widgets" && uv sync) || echo "uv sync failed, run it manually later"
  fi

  chmod +x "$HOME"/.config/driftwm/scripts/*.sh "$HOME"/.config/kitty/*.sh 2>/dev/null || true

  if command -v driftwm >/dev/null; then
    driftwm --check-config && log "driftwm config OK"
  fi
}

[ "$DO_PKGS" = 1 ] && install_packages
[ "$DO_CFGS" = 1 ] && install_configs
log "Done. Log out and pick driftwm (or Hyprland) at login."
