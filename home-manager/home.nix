{ config, pkgs, ... }:

{
  imports = [
    # Applications
    ./gui-apps/firefox.nix    # Browser
    ./gui-apps/ghostty.nix    # Terminal Emulator 

    # Shell
    ./zsh.nix
  ];

  home.username = "harshelm";
  home.homeDirectory = "/home/harshelm";
  home.stateVersion = "26.11"; # Don't change, even after updates.
  home.sessionVariables = {
    EDITOR="nvim";
    SUDO_EDITOR="${config.home.profileDirectory}/bin/nvim";
  };

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (pkg.pname or "") [ "claude-code" ];

  programs.claude-code.enable = true;

    home.packages = with pkgs; [
      # CLI
      ripgrep
      fd
      htop
      jq
      unzip
      zellij
      tree
      tio
      speedcrunch

      # Rust
      cargo
      rustc
      clippy
      rustfmt
      rust-analyzer

      # Neovim and what its plugins need
      neovim
      tree-sitter
      xclip
      gcc
      gnumake
      nodejs
      python3

      # Embedded tools
      cmake
      ninja
      gdb
      openocd                   # flash and debug boards
      dtc                       # device tree compiler
      bear                      # compile_commands.json for clangd

      # Documents: used by the LaTeX and PlantUML plugins in Neovim
      evince                    # PDF viewer
      plantuml
      jdk
      texliveMedium
      (writeShellApplication {  # called by tex.nvim with the .tex file
        name = "compile_latex";
        runtimeInputs = [ texliveMedium ];
        text = ''
          exec latexmk -pdf -interaction=nonstopmode -halt-on-error "$@"
        '';
      })
    ];

  fonts.fontconfig.enable = true;

  # Neovim config lives in its own repo, cloned by bootstrap.sh
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/dotfiles/nvim-configuration/nvim";

  # Zellij config lives in its own repo, cloned by bootstrap.sh
  xdg.configFile."zellij".source = config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/dotfiles/zellij-configuration/zellij";

  # Nix config lives in its own repo, cloned by bootstrap.sh
  xdg.configFile."home-manager".source = config.lib.file.mkOutOfStoreSymlink
   "${config.home.homeDirectory}/dotfiles/nix-dotfiles/home-manager";

  programs.git = {
    enable = true;
    settings.user = {
      name = "harshelm";
      email = "harshelm@vayavyalabs.com";
    };
    settings.core.editor = "nvim";
    settings.init.defaultBranch = "main";
    settings.push.autoSetupRemote = true;
    settings.pull.rebase = true;
    settings.branch.sort = "-committerdate";
  };

  programs.bash = {
    enable = true;
    historySize = 100000;
    historyControl = ["ignoredups" "erasedups"];
    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
      ll = "ls -alF --color=auto";
      se = "sudoedit";

# Git related
      gst = "git status";
      glg = "git log --stat";
      gd = "git diff";
      hms = "home-manager switch";
      kshell = "nix develop --profile ~/.local/state/nix/profiles/kernel ~/dotfiles/nix-dotfiles/home-manager#kernel -c zsh";
    };
  };

  programs.vim = {
    enable = true;
    plugins = [ pkgs.vimPlugins.vim-nix ];
    extraConfig = ''
      set nocompatible
      set encoding=utf-8

      " UI
      set number
      set ruler
      set showcmd
      set cursorline
      set showmatch
      set laststatus=2

      " Indentation
      set expandtab
      set tabstop=2
      set shiftwidth=2
      set softtabstop=2
      set autoindent
      set smartindent

      " Search
      set ignorecase
      set smartcase
      set incsearch
      set hlsearch

      " Editing
      set backspace=indent,eol,start
      set hidden
      set nowrap
      set scrolloff=5

      " Syntax highlighting
      syntax on
      filetype plugin indent on

      " Nix files
      autocmd FileType nix setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
      autocmd FileType nix setlocal commentstring=#\ %s

      " Clear search highlighting
      nnoremap <Esc><Esc> :nohlsearch<CR>

      " Save shortcut
      nnoremap <C-s> :w<CR>
      inoremap <C-s> <Esc>:w<CR>
      '';
    };

    programs.fzf.enable = true;       # Ctrl+R = fuzzy history search
    programs.bat.enable = true;       # 'bat file' = cat with colors 
    programs.delta = {                # readable git diffs
      enable = true;
      enableGitIntegration = true;
      options = {
        line-numbers = true;
        navigate = true;
      };
    };

    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        format = "$hostname$directory$git_branch$git_state$git_status$env_var$nix_shell$cmd_duration$line_break$character";
        hostname.ssh_symbol = "";

        directory = {
          truncation_length = 4;
          truncate_to_repo = false;
          style = "bold purple";
        };

        git_branch = {
          format = "[$symbol$branch]($style) ";
          style = "bold purple";
        };

        git_status = {
          style = "bold yellow";
          ahead = "⇡$count";
          behind = "⇣$count";
          diverged = "⇡$ahead_count⇣$behind_count";
        };

        nix_shell.format = "[nix]($style) ";

        # Cross-build target, shown only when ARCH is set
        env_var.ARCH = {
          format = "[$env_value]($style) ";
          style = "bold red";
        };

        cmd_duration.min_time = 5000; # show time for commands over 5s
        nodejs.disabled = true;
        python.disabled = true;
        package.disabled = true;
      };
    };

    programs.direnv = {               # auto-load per-project tools
      enable = true;
      nix-direnv.enable = true;
    };

    programs.home-manager.enable = true;
}
