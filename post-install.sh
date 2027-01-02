#!/usr/bin/env bash
# curl -fsSL https://raw.githubusercontent.com/LiesOfV/NixOS/main/post-install.sh | bash
set -euo pipefail

main() {
  if [ "$EUID" -eq 0 ]; then
    echo "Run this as your normal user, without sudo."
    exit 1
  fi

  echo "==> Adding Flathub"
  sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

  echo "==> Installing Google Chrome and Faugus Launcher"
  sudo flatpak install --system -y --or-update flathub \
    com.google.Chrome \
    io.github.Faugus.faugus-launcher \
    net.waterfox.waterfox

  echo "==> Installing Ladybird"
  if ! flatpak info org.ladybird.Ladybird >/dev/null 2>&1; then
    sudo flatpak install --system -y https://flatpak.ladybird.org/ladybird.flatpakref
  fi

  echo "==> Checking the games drive"
  if ! mountpoint -q /mnt/games; then
    echo "WARNING: /mnt/games is not mounted. Is the drive labelled extradrive?"
  elif [ "$(stat -c %U /mnt/games)" != "$USER" ]; then
    sudo chown "$USER:users" /mnt/games
  fi

  echo
  echo "Done. One manual step: Steam > Settings > Storage, then add /mnt/games."
}

main < /dev/null
