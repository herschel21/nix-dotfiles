#!/usr/bin/env bash
# Fresh Ubuntu setup. Safe to run again.
# Ubuntu gets only what Nix needs to install. All tools come from home.nix.
set -eo pipefail

# 1. Bare minimum on Ubuntu
sudo apt-get update
sudo apt-get install -y curl xz-utils

# 2. Nix
if [ ! -d /nix/store ]; then
  curl -fL https://nixos.org/nix/install | sh -s -- --daemon --yes
fi
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
mkdir -p ~/.config/nix
grep -qs flakes ~/.config/nix/nix.conf ||
  echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf

# Git from Nix, only for this script
PATH="$(nix build --no-link --print-out-paths 'nixpkgs#git^out')/bin:$PATH"

# 3. Configs from GitHub
GITHUB=https://github.com/herschel21
[ -d ~/nix-dotfiles ] || git clone "$GITHUB/nix-dotfiles.git" ~/nix-dotfiles
[ -d ~/dotfiles/nvim-configuration ] ||
  git clone "$GITHUB/nvim-configuration.git" ~/dotfiles/nvim-configuration &&
  git checkout release-1.1
[ -d ~/dotfiles/zellij-configuration ] || git clone "$GITHUB/zellij-configuration.git" ~/dotfiles/zellij-configuration

# 4. Everything in home.nix
nix run home-manager/master -- switch --flake ~/nix-dotfiles/home-manager -b "backup-$(date +%s)"

# 5. Hardware access: only Ubuntu itself can grant this (needs one reboot)
sudo usermod -aG dialout,plugdev "$USER"
sudo cp -L ~/.nix-profile/etc/udev/rules.d/60-openocd.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules

echo "Done. Reboot once."
