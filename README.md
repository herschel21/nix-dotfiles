# nix-dotfiles

Ubuntu setup managed with Nix and Home Manager.

## Fresh install

```bash
wget https://raw.githubusercontent.com/herschel21/nix-dotfiles/main/bootstrap.sh
bash bootstrap.sh
```

This installs Nix, clones this repo, `nvim-configuration` and `zellij-configuration` into
`~/dotfiles`, and applies `home-manager/home.nix`. Reboot once afterwards. It is safe to run again.

The username `harshelm` is set in `flake.nix` and `home.nix`; change it there for another user.

## Daily use

| Command | What it does |
|---------|--------------|
| `hms` | Apply changes after editing the Nix files |
| `kshell` | Open the ARM64 kernel build shell |
| `nix flake update nixpkgs home-manager --flake ~/dotfiles/nix-dotfiles/home-manager` | Update packages, then run `hms` |

The kernel shell uses its own pinned nixpkgs, so updating packages does not change its compiler.
