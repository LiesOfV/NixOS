# drives.nix - extra drives
{ ... }:

{
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-label/extradrive";
    fsType = "ext4";
    options = [
      "nofail"          # still boot if the drive is missing
      "x-gvfs-show"     # show it in the Files app
    ];
  };
}
