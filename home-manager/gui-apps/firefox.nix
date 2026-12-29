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

  # Same for every profile
  commonSettings = {
    # New tab / home page: only search and weather
    "browser.newtabpage.activity-stream.feeds.topsites" = false;               # Shortcuts
    "browser.newtabpage.activity-stream.feeds.section.topstories" = false;     # Stories
    "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;        # Support Firefox
    "browser.newtabpage.activity-stream.showSponsored" = false;                # Support Firefox
    "browser.newtabpage.activity-stream.feeds.section.highlights" = false;     # Recent Activity
    "browser.newtabpage.activity-stream.widgets.lists.enabled" = false;        # Lists widget
    "browser.newtabpage.activity-stream.widgets.focusTimer.enabled" = false;   # Timer widget
    "browser.newtabpage.activity-stream.showWeather" = true;                   # Weather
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

    # Profiles: switch with 'firefox -P Personal' or about:profiles
    profiles.work = {
      id = 0;
      name = "Work";
      isDefault = true;   # opens when you just run firefox
      settings = commonSettings;
    };

    profiles.personal = {
      id = 1;
      name = "Personal";
      settings = commonSettings;
    };
  };

  # Default browser: links from other apps open in Firefox (Work profile)
  xdg.mimeApps = {
    enable = true;
    defaultApplications = builtins.listToAttrs (map
      (type: { name = type; value = "firefox.desktop"; })
      [
        "text/html"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ]);
  };
}
