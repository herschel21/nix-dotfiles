# Docs: https://ghostty.org/docs/config
# After hms, reload in Ghostty: ctrl+shift+,
{ lib, pkgs, ... }:

{
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs.ghostty = {
    enable = true;
    settings = {
      # Theme
      theme = "TokyoNight";

      # Font
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      font-feature = [
        "calt"
        "liga"
      ];
      adjust-cell-height = "10%";

      # Window
      window-padding-x = 10;
      window-padding-y = 8;
      window-padding-balance = true;
      window-theme = "ghostty";
      background-opacity = 1;
      gtk-titlebar = true;
      gtk-tabs-location = "top";

      # Cursor
      cursor-style = "block";
      cursor-style-blink = true;
      mouse-hide-while-typing = true;

      # Shell
      command = lib.getExe pkgs.zsh; # open zsh, login shell stays bash
      shell-integration = "zsh";
      shell-integration-features = "no-cursor,sudo,title,ssh-env";

      # Behaviour
      scrollback-limit = 50000000;
      copy-on-select = "clipboard";
      clipboard-paste-protection = true;
      confirm-close-surface = true;
      link-url = true;

      # Quick terminal (drop-down)
      quick-terminal-position = "top";
      quick-terminal-animation-duration = 0.15;

      keybind = [
        # Splits
        "ctrl+shift+enter=new_split:auto"
        "ctrl+shift+backslash=new_split:right"
        "ctrl+shift+minus=new_split:down"
        "ctrl+alt+left=goto_split:left"
        "ctrl+alt+right=goto_split:right"
        "ctrl+alt+up=goto_split:up"
        "ctrl+alt+down=goto_split:down"
        "ctrl+shift+z=toggle_split_zoom"
        "ctrl+shift+e=equalize_splits"

        # Tabs
        "ctrl+tab=next_tab"
        "ctrl+shift+tab=previous_tab"

        # Font size
        "ctrl+equal=increase_font_size:1"
        "ctrl+minus=decrease_font_size:1"
        "ctrl+zero=reset_font_size"

        # Misc
        "ctrl+shift+comma=reload_config"
        "shift+enter=text:\\x1b\\r"
      ];
    };
  };
}
