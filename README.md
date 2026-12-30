# Dotfiles

This is `$HOME` itself, tracked as a git repo. Only the files below are
tracked — everything else (secrets, caches, downloads, project checkouts) is
denied by `.gitignore` and never gets added by accident.

## Tracked

| Path | What |
|---|---|
| `.bashrc`, `.bash_profile`, `.bash_logout` | Bash config |
| `.bash-powerline.sh` | Bash prompt |
| `bash_scripts/` | Aliases and helper scripts sourced by `.bashrc` |
| `.gitconfig`, `.config/git/ignore` | Git identity/settings, global ignore |
| `.tmux.conf` | tmux config (prefix `C-s`, mouse, vim-style panes, Catppuccin) |
| `.config/nvim/` | Neovim config (AstroNvim-based) |
| `.config/ruff/` | Ruff (Python linter) config |
| `system/wsl.conf` | Copy of `/etc/wsl.conf` (systemd, default user) |
| `system/pacman-packages.txt`, `system/aur-packages.txt` | Explicitly installed Arch packages |

## Deliberately NOT tracked

- Secrets/credentials: `.ssh/`, `.gnupg/`, `.aws/`, `.npm/`, `.docker/`,
  `.claude/.credentials.json`, `.config/github-copilot/auth.db`
- `.bashrc.local`: secrets and work-only settings, sourced by `.bashrc` if
  present. **This repo is public**, so tokens and internal hostnames go in
  `.bashrc.local`, never in a tracked file.
- Caches/state: `.cache/`, `.local/`, `.bash_history`
- Installers/binaries: `nvim-linux-x86_64.tar.gz`, `session-manager-plugin.*`,
  `n/`, `yay/`
- Plugin managers' own clones (reinstalled, see below): `.tmux/plugins/tpm`,
  `.config/tmux/plugins/catppuccin`
- `projects/` — separate project checkouts, not environment config

## Bootstrapping a new machine

```sh
# 0. Arch Linux on WSL, as your normal user, with git installed.

# 1. Check this repo out over $HOME. This OVERWRITES existing dotfiles of the
#    same name (.bashrc, .gitconfig, ...).
cd ~
git init -b master
git remote add origin https://github.com/NDKhoa1307/random-stuffs-at-work--p.git
git fetch origin
git checkout -f -B master origin/master

# 1a. System config and packages. Edit `default=` in wsl.conf first if your
#     username differs, then run `wsl --shutdown` from Windows to apply it.
sudo cp system/wsl.conf /etc/wsl.conf
sudo pacman -Syu --needed - < system/pacman-packages.txt
#     Install yay (https://github.com/Jguer/yay), then:
yay -S --needed - < system/aur-packages.txt
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"

# 1b. Recreate ~/.bashrc.local (chmod 600) by hand: SONAR_TOKEN, work aliases.

# 2. Neovim: install the binary (nvim >= 0.10), then just launch it —
#    lazy.nvim will bootstrap itself and install all plugins from lazy-lock.json.
nvim

# 3. tmux: install tmux, then the plugin manager (TPM) and theme, matching
#    the paths .tmux.conf expects:
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
git clone https://github.com/catppuccin/tmux ~/.config/tmux/plugins/catppuccin
# start tmux, then press: prefix + I   (installs tmux-yank/cpu/battery)

# 4. Shell: .bashrc expects `keychain` (ssh-agent wrapper) and `lazygit` on
#    PATH, and sources ~/n/... via n-install for Node version management -
#    install those separately if you use them.
```
