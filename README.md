# dotfiles

My Artix Linux setup: driftwm (main), Hyprland + caelestia (previous), kitty, foot, waybar, fuzzel, swaync, fish, and more. Accent: saturated cyan `#5ef8ff`.

## Install on a new machine

```bash
git clone https://github.com/aalexmeup/dotfiles ~/Projects/dotfiles
cd ~/Projects/dotfiles
./install.sh              # packages + configs
./install.sh --configs    # configs only
./install.sh --packages   # packages only
```

- Packages: `packages/pacman.txt` (repo) and `packages/aur.txt` (AUR, via paru/yay; yay is bootstrapped if missing). Names missing from your repos are skipped.
- Configs: anything that already exists is moved to `~/.config/cfg_backups/pre-dotfiles-<date>/` before being replaced.
- The driftwm widgets venv is rebuilt with `uv sync`.

## Updating the repo

```bash
./sync.sh        # copy live configs + refresh package lists
git add -A && git commit -m "sync" && git push
```

Edit the lists at the top of `sync.sh` to track more configs.

## Layout

| Path | Installs to |
|---|---|
| `config/` | `~/.config/` |
| `home/` | `~/` (.bashrc, .bash_profile, .xinitrc, .gtkrc-2.0) |
| `icons/` | `~/.local/share/icons/` |
| `packages/` | package lists |
