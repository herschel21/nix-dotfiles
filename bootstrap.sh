#!/usr/bin/env bash
# Fresh Ubuntu setup. Safe to run again.
# Ubuntu gets only what Nix needs to install. All tools come from home.nix.
set -eo pipefail

GITHUB=https://github.com/herschel21
DOTFILES=~/dotfiles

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

# 3. Configs from GitHub, all inside ~/dotfiles
clone() {  # clone <repo> <branch>
  [ -d "$DOTFILES/$1" ] || git clone -b "$2" "$GITHUB/$1.git" "$DOTFILES/$1"
}
mkdir -p "$DOTFILES"
clone nix-dotfiles main
clone nvim-configuration release-1.1
clone zellij-configuration main

# 4. Everything in home.nix
HM_FLAKE="$DOTFILES/nix-dotfiles/home-manager"
nix run "$HM_FLAKE#home-manager" -- switch --flake "$HM_FLAKE" -b "backup-$(date +%s)"

# 5. Hardware access: only Ubuntu itself can grant this (needs one reboot)
sudo usermod -aG dialout,plugdev "$USER"
sudo cp -L ~/.nix-profile/etc/udev/rules.d/60-openocd.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules

# 6. Firefox from Nix: graphics drivers and sandbox
GPU_SETUP=~/.nix-profile/bin/non-nixos-gpu-setup
if [ -x "$GPU_SETUP" ]; then
  sudo "$GPU_SETUP"
fi
if [ -e /etc/apparmor.d/abi/4.0 ]; then   # Ubuntu 24.04 and newer
  sudo tee /etc/apparmor.d/nix-firefox >/dev/null <<'EOF'
abi <abi/4.0>,
include <tunables/global>

profile nix-firefox /nix/store/*-firefox-*/{bin,lib/firefox}/{,.}firefox* flags=(unconfined) {
  userns,
}
EOF
  sudo apparmor_parser -r /etc/apparmor.d/nix-firefox
fi

# Remove Ubuntu's Firefox, only if Nix one works and old one was never used
if [ -x ~/.nix-profile/bin/firefox ] && [ ! -d ~/snap/firefox ] &&
   snap list firefox >/dev/null 2>&1; then
  sudo snap remove firefox
fi

echo "Done. Reboot once."
