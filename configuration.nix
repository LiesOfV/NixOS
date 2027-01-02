# NixOS 26.11, GNOME
# github.com/LiesOfV/NixOS

{ pkgs, lib, ... }:

  # ===============================
  # Assigning variables
  # ===============================

let
  username = "naked";

  # Firefox enhance
  betterfox = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/yokoffing/Betterfox/154.0/user.js";
    sha256 = "sha256-OKlxx7FSJZh7rybdmLiEv7EUUxtPao8uDigfsDUtUkA=";
  };

  # Firefox theme
  theme = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/LiesOfV/NixOS/a218e75a4f453f7c4b1cf3663ae88c65d4d959b4/Simple_Code_Theme.xpi";
    hash = "sha256-lMHetPZRIBiwZ/EW7jA8AMaMw6RO5o4RkKh6YiAy1GY=";
  };
  themeId = "{7b8b9bd0-b432-4d7e-bcf2-0fed554f5ab5}";

  # Startup melody
  startupSound = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/LiesOfV/NixOS/6ca2a725637c8f85580dd2a7627aded8c666025b/startup.ogg";
    hash = "sha256-G8EKCP9XoThf0AwSGgOdDQog3OtTSwTAXNHjbbJm14A=";
  };

  # Firefox add-ons
  amo = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };

in
    
  # ===============================
  # MAIN SECTION 
  # ===============================
    
{

  # Boot information
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Newest kernel: this board needs drivers missing from the default 6.18.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Packages
  environment.systemPackages = with pkgs; [
    velocitty
    micro
    wl-clipboard
    vesktop
    ffmpeg
    brave-origin
  ];


  # Imports
  imports = [ ./hardware-configuration.nix ];
  
  # Hardware
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = false;
  
  # System version ( Never change it when upgrading )
  system.stateVersion = "26.11";

  # User account
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Networking
  networking.hostName = "nixpc";
  networking.networkmanager.enable = true;

  # Time
  time.timeZone = "Africa/Johannesburg";
  i18n.defaultLocale = "en_ZA.UTF-8";

  # Terminal
  programs.fish.enable = true;
  environment.variables.EDITOR = "micro";
  environment.gnome.excludePackages = [ pkgs.gnome-console ];
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "org.x.velocitty.desktop" ];
  };
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "custom";
  };

  # Sound
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    # The fifine is only used as a mic: give it a profile list with no outputs.
    wireplumber.extraConfig."51-fifine-input-only"."monitor.alsa.rules" = [
      {
        matches = [
          { "device.name" = "~alsa_card.usb-.*[Ff][Ii][Ff][Ii][Nn][Ee].*"; }
          { "device.product.name" = "~.*[Ff]ifine.*"; }
        ];
        actions.update-props = {
          "api.alsa.use-ucm" = false;
          "device.profile-set" = "input-only.conf";
        };
      }
    ];
  };

  environment.etc."alsa-card-profile/mixer/profile-sets/input-only.conf".text = ''
    [General]
    auto-profiles = yes

    [Mapping analog-stereo]
    device-strings = front:%f
    channel-map = left,right
    paths-input = analog-input-mic analog-input
    direction = input
    priority = 15

    [Mapping stereo-fallback]
    device-strings = hw:%f
    fallback = yes
    channel-map = front-left,front-right
    paths-input = analog-input-mic analog-input
    direction = input

    [Mapping mono-fallback]
    device-strings = hw:%f
    fallback = yes
    channel-map = mono
    paths-input = analog-input-mic analog-input
    direction = input
  '';

  # Speaker fix
  systemd.services.disable-auto-mute = {
    wantedBy = [ "multi-user.target" ];
    after = [ "sound.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      for card in /proc/asound/card[0-9]*; do
        ${pkgs.alsa-utils}/bin/amixer -c "''${card##*card}" sset "Auto-Mute Mode" Disabled || true
      done
    '';
  };

  # Monitor config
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
              <serial>0x01010101</serial>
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
              <serial>0x01010101</serial>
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

  # Setting up extradrive for Steam
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-label/extradrive";
    fsType = "ext4";
    options = [ "nofail" "x-gvfs-show" ];
  };
  systemd.services.games-drive-owner = {
    wantedBy = [ "mnt-games.mount" ];
    after = [ "mnt-games.mount" ];
    serviceConfig.Type = "oneshot";
    script = "chown ${username}:users /mnt/games";
  };

  # Desktop
  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm = {
    enable = true;
    autoSuspend = false;
  };
  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };

  # Clipboard. 26.11 ships GPaste 45.5, which does not suit GNOME 51, so build
  # the newer recipe from unstable. Stops applying once 26.11 has 51 or later.
  nixpkgs.overlays = [
    (final: prev: {
      gpaste =
        if lib.versionOlder prev.gpaste.version "51" then
          final.callPackage "${
            builtins.fetchTarball {
              url = "https://github.com/NixOS/nixpkgs/archive/2b88390b657598e9995d896b097da0109dfa46a6.tar.gz";
              sha256 = "0h4akqmcm2gzg0kj45mhgn01vzf650nazk0wmxxp0r8si1hm5l0m";
            }
          }/pkgs/by-name/gp/gpaste/package.nix" { }
        else
          prev.gpaste;
    })
  ];
  programs.gpaste.enable = true;

  # Noto Font
  fonts.packages = [ pkgs.noto-fonts ];

  # Gnome setup
  programs.dconf.profiles.user.databases = [
    {
      settings = with lib.gvariant; {
        "org/gnome/desktop/input-sources".sources = [ (mkTuple [ "xkb" "za" ]) ];

        # Page Up, Page Down and End are volume keys, system-wide.
        "org/gnome/settings-daemon/plugins/media-keys" = {
          volume-up = [ "Page_Up" ];
          volume-down = [ "Page_Down" ];
          volume-mute = [ "End" ];
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gpaste-ui/"
          ];
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gpaste-ui" = {
          name = "GPaste UI";
          command = "gpaste-client ui";
          binding = "<Control>bracketright";
        };

        "org/gnome/shell/keybindings".show-screenshot-ui = [ "<Control>bracketleft" "Print" ];
        "org/gnome/shell/keybindings".toggle-application-view = mkEmptyArray type.string;
        "org/gnome/desktop/wm/keybindings".toggle-maximized = [ "<Super>a" ];

        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "green";
        };
        "org/gnome/desktop/notifications".show-banners = false;

        "org/gnome/settings-daemon/plugins/color" = {
          night-light-enabled = true;
          night-light-schedule-automatic = false;
          night-light-schedule-from = 0.0;
          night-light-schedule-to = 24.0;
          night-light-temperature = mkUint32 3700;
        };

        "org/gnome/shell" = {
          enabled-extensions = [ "GPaste@gnome-shell-extensions.gnome.org" ];
          favorite-apps = [
            "firefox.desktop"
            "steam.desktop"
            "vesktop.desktop"
            "org.gnome.Nautilus.desktop"
          ];
        };

        "org/gnome/desktop/session".idle-delay = mkUint32 600;
        "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";
        "org/gnome/desktop/screensaver".lock-enabled = false;
        "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";

        "com/github/stunkymonkey/nautilus-open-any-terminal".custom-local-command =
          "velocitty --working-directory %s";

        "org/x/velocitty" = {
          use-system-font = false;
          font = "Noto Sans 17";
        };

        "org/gnome/TextEditor" = {
          use-system-font = false;
          custom-font = "Noto Sans 23";
          highlight-current-line = true;
          show-line-numbers = true;
          show-map = false;
          show-right-margin = true;
          right-margin-position = mkUint32 80;
          style-scheme = "classic-dark";
          style-variant = "dark";
        };

        "org/gnome/GPaste" = {
          images-support = true;
          images-preview = true;
          images-preview-size = mkUint64 200;
          max-history-size = mkUint64 200;
          launch-ui = "";
          show-history = "";
        };
      };
    }
  ];


  # Steam
  nixpkgs.config.allowUnfree = true;
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
      proton-cachyos-bin
    ];
  };

  # Gamescope
  programs.gamescope.enable = true;

  # Flatpak
  services.flatpak.enable = true;

  # Firefox
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = amo "ublock-origin";
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = amo "bitwarden-password-manager";
        "addon@darkreader.org" = amo "darkreader";
        ${themeId} = {
          installation_mode = "force_installed";
          install_url = "file://${theme}";
        };
      };
      PasswordManagerEnabled = false; # Bitwarden instead
    };
    autoConfig =
      builtins.replaceStrings [ "user_pref(" ] [ "defaultPref(" ]
        (builtins.readFile betterfox)
      + ''

        pref("extensions.activeThemeID", "${themeId}");
      '';
  };
  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };

  # Autostart
  environment.etc."xdg/autostart/startup-sound.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Startup sound
    Exec=${pkgs.pipewire}/bin/pw-play ${startupSound}
  '';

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
