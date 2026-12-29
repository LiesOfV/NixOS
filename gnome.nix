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
        "org/gnome/shell".enabled-extensions = [
          "GPaste@gnome-shell-extensions.gnome.org"
        ];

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

  # ---- Monitors ------------------------------------------------------
  # Both at 120Hz, HDMI on the left and primary.
  # The serials only match once the duplicate-EDID fix is in place.
  environment.etc."xdg/monitors.xml".text = ''
    <monitors version="2">
      <configuration>
        <layoutmode>logical</layoutmode>
        <logicalmonitor>
          <x>1920</x>
          <y>0</y>
          <scale>1</scale>
          <monitor>
            <monitorspec>
              <connector>DP-2</connector>
              <vendor>VIE</vendor>
              <product>WV24FHD144</product>
              <serial>0x00000001</serial>
            </monitorspec>
            <mode>
              <width>1920</width>
              <height>1080</height>
              <rate>120.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
        <logicalmonitor>
          <x>0</x>
          <y>0</y>
          <scale>1</scale>
          <primary>yes</primary>
          <monitor>
            <monitorspec>
              <connector>HDMI-1</connector>
              <vendor>VIE</vendor>
              <product>WV24FHD144</product>
              <serial>0x00000002</serial>
            </monitorspec>
            <mode>
              <width>1920</width>
              <height>1080</height>
              <rate>120.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
      </configuration>
    </monitors>
  '';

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
