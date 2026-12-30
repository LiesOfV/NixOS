# gnome.nix - everything GNOME (NixOS 26.11)
#
# Settings here are DEFAULTS. Anything you later change in Settings wins
# over this file for your user.
{ lib, ... }:

let
  username = "CHANGE-ME"; # your login name
in
{
  # ---- Desktop -------------------------------------------------------
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.autoSuspend = false; # no sleep at the login screen

  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };

  # ---- Packages ------------------------------------------------------
  programs.gpaste.enable = true;               # clipboard manager + extension

  # ---- GNOME settings ------------------------------------------------
  programs.dconf.profiles.user.databases = [
    {
      settings = with lib.gvariant; {
        # Hotkeys: volume
        "org/gnome/settings-daemon/plugins/media-keys" = {
          volume-up = [ "Page_Up" ];
          volume-down = [ "Page_Down" ];
          volume-mute = [ "End" ];
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gpaste-ui/"
          ];
        };

        # Ctrl+] opens GPaste
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gpaste-ui" = {
          name = "GPaste UI";
          command = "gpaste-client ui";
          binding = "<Control>bracketright";
        };

        # Super+A toggles maximize
        "org/gnome/shell/keybindings".toggle-application-view = mkEmptyArray type.string;
        "org/gnome/desktop/wm/keybindings".toggle-maximized = [ "<Super>a" ];

        # Appearance
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "green";
        };

        # Do Not Disturb
        "org/gnome/desktop/notifications".show-banners = false;

        # Night light, always on
        "org/gnome/settings-daemon/plugins/color" = {
          night-light-enabled = true;
          night-light-schedule-automatic = false;
          night-light-schedule-from = 0.0;
          night-light-schedule-to = 24.0;
          night-light-temperature = mkUint32 3700;
        };

        # Extensions
        "org/gnome/shell" = {
          enabled-extensions = [
            "GPaste@gnome-shell-extensions.gnome.org"
          ];
          # Pinned to the dock
          favorite-apps = [
            "firefox.desktop"
            "steam.desktop"
            "vesktop.desktop"
            "org.gnome.Nautilus.desktop"
          ];
        };

        # Screen off after 10 minutes, never sleep
        "org/gnome/desktop/session".idle-delay = mkUint32 600;
        "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";

        # No mouse acceleration
        "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
        
        # Don't lock when the screen turns off
        "org/gnome/desktop/screensaver".lock-enabled = false;

        "org/gnome/GPaste" = {
          images-support = true;
          images-preview = true;
          images-preview-size = mkUint64 200;
          max-history-size = mkUint64 200;
          launch-ui = "";      # disable GPaste's own shortcuts
          show-history = "";
        };
      };
    }
  ];
  

  # ---- Autostart -----------------------------------------------------
  environment.etc."xdg/autostart/steam.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Steam
    Exec=steam
  '';

  environment.etc."xdg/autostart/vesktop.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Vesktop
    Exec=vesktop
  '';
}
