{ pkgs, ... }:

let
  themeId = "{7b8b9bd0-b432-4d7e-bcf2-0fed554f5ab5}";

  # Latest version from Mozilla's add-on site
  amo = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };
in
{
  programs.firefox = {
    enable = true;

    policies = {
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = amo "ublock-origin";
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = amo "bitwarden-password-manager";
        "addon@darkreader.org" = amo "darkreader";

        # Your theme, installed from the file next to this one
        ${themeId} = {
          installation_mode = "force_installed";
          install_url = "file://${./Simple_Code_Theme.xpi}";
        };
      };

      # Bitwarden handles passwords, so turn off Firefox's own manager
      PasswordManagerEnabled = false;
    };

    # Betterfox, with user_pref() rewritten to the form AutoConfig understands
    autoConfig =
      builtins.replaceStrings [ "user_pref(" ] [ "defaultPref(" ]
        (builtins.readFile ./betterfox.js)
      + ''

        // My overrides (these win over Betterfox)
        pref("extensions.activeThemeID", "${themeId}");
      '';
  };

  # Other browsers, plain packages
  nixpkgs.config.allowUnfree = true;   # Google Chrome is proprietary
  environment.systemPackages = [
    pkgs.brave-origin
    pkgs.ladybird
    pkgs.google-chrome
  ];

  # Make Firefox the default browser
  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };
}
