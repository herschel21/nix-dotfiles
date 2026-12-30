{ config, ... }:

{
  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";                      # normal line editing, not vi mode

    shellAliases = config.programs.bash.shellAliases // {
      se = "SUDO_EDITOR=$HOME/.nix-profile/bin/nvim sudoedit";
    };

    autosuggestion.enable = true;                 # grey suggestion, accept with right arrow
    syntaxHighlighting.enable = true;             # wrong command names turn red

    history = {
      size = 100000;
      save = 100000;
      ignoreAllDups = true;
      share = true;                               # shared between open terminals
    };

    initContent = ''
      path=("$HOME/.cargo/bin/" $path)
      bindkey '^[[1;5C' forward-word              # Ctrl+Right
      bindkey '^[[1;5D' backward-word             # Ctrl+Left
      bindkey '^[[3~' delete-char                 # Delete
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
    '';
  };
}
