{ config, pkgs, ... }:

{
  home.username = "shanks";
  home.homeDirectory = "/home/shanks";
  home.stateVersion = "26.11"; # Don't change, even after updates.

  home.packages = with pkgs; [
    # CLI
    ripgrep
    fd
    htop
    tmux
    jq
    unzip
    zellij

    # Neovim and what its plugins need
    neovim
    gcc
    gnumake
    nodejs
    python3
    xsel                      # clipboard on X11
    wl-clipboard              # clipboard on Wayland
    nerd-fonts.martian-mono   # icons

    # Embedded tools
    cmake
    ninja
    gdb
    openocd                   # flash and debug boards
    picocom                   # serial console
    dtc                       # device tree compiler
    bear                      # compile_commands.json for clangd
  ];

  fonts.fontconfig.enable = true;

  # Neovim config lives in its own repo, cloned by bootstrap.sh
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/dotfiles/nvim-configuration/nvim";

  programs.git = {
    enable = true;
    settings.user = {
      name = "harshelm";
      email = "harshelm@vayavyalabs.com";
    };
  };

  programs.bash = {
    enable = true;
    historySize = 10000;
    shellAliases = {
      ll = "ls -alF --color=auto";
      gst = "git status";
      glg = "git log --stat";
      hms = "home-manager switch --flake ~/nix-dotfiles/home-manager";
    };
    initExtra = ''
      PS1='\[\e[32m\]\u@\h\[\e[0m\]:\[\e[34m\]\w\[\e[0m\]\$ '
    '';
  };

  programs.fzf.enable = true;       # Ctrl+R = fuzzy history search

  programs.direnv = {               # auto-load per-project tools
    enable = true;
    nix-direnv.enable = true;
  };

  programs.home-manager.enable = true;
}
