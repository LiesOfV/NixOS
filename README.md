# NixOS
Personal NixOS config and stuff \ (•◡•) /

Notes:
Upload the main configuration.nix
---
cd /etc/nixos

curl -fsSL https://raw.githubusercontent.com/LiesOfV/NixOS/main/configuration.nix | sudo tee configuration.nix > /dev/null

sudo nixos-rebuild boot && reboot

Run the set up script
---
curl -fsSL https://raw.githubusercontent.com/LiesOfV/NixOS/main/post-install.sh | bash
