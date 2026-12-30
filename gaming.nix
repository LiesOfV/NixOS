{ config, pkgs, ... }:

{

  nixpkgs.config.allowUnfree = true;      # Steam is proprietary

  # --- Drivers and firmware ---
  # AMD drivers (amdgpu + Mesa/Vulkan, including video decoding).
  # enable32Bit is needed for many older games and launchers.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # --- Audio ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;             # Sound in 32-bit games
    pulse.enable = true;
  };

  # --- Gaming ---
  programs.steam = {
    enable = true;                        # Also sets up controller support
    extraCompatPackages = with pkgs; [
      proton-ge-bin                       # GE-Proton
      proton-cachyos-bin                  # CachyOS Proton
    ];
  };
  programs.gamescope.enable = true;

  # --- Apps ---
  environment.systemPackages = with pkgs; [
    faugus-launcher
    vesktop
    ffmpeg
  ];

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
}
