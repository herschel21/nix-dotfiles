{ ... }:

let
  # Extension from addons.mozilla.org, by its ID
  addon = id: {
    name = id;
    value = {
      installation_mode = "normal_installed";   # auto-install, you can still disable it
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";
    };
  };
in
{
  targets.genericLinux.enable = true;   # Nix GUI apps on Ubuntu: graphics, app menu

  programs.firefox = {
    enable = true;

    # Same extensions in every profile
    policies.ExtensionSettings = builtins.listToAttrs (map addon [
      "{d7742d87-e61d-4b78-b8a1-b469842139fa}" # vimium
    ]);

    profiles.personal = {
      id = 0;             # each profile needs its own number
      isDefault = false;
      settings = {
        "browser.startup.page" = 3;              # reopen last tabs
        "browser.aboutConfig.showWarning" = false;
      };
    };

    profiles.work = {
      id = 1;
      isDefault = true;
      settings = {
        "browser.startup.page" = 3;
        "browser.aboutConfig.showWarning" = false;
      };
    };
  };
}
