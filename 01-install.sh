#!/usr/bin/env bash
# KWK Rice — step 1: safety net (snapshots) + packages. Run as your normal user.
set -euo pipefail
c() { printf '\n\e[1;38;2;137;180;250m==> %s\e[0m\n' "$*"; }

c "Installing snapshot tools (snapper, snap-pac, grub-btrfs, btrfs-assistant)"
sudo pacman -S --needed --noconfirm snapper snap-pac grub-btrfs btrfs-assistant inotify-tools

c "Configuring snapper for / and /home"
sudo snapper -c root get-config >/dev/null 2>&1 || sudo snapper -c root create-config /
sudo snapper -c home get-config >/dev/null 2>&1 || sudo snapper -c home create-config /home
sudo snapper -c root set-config TIMELINE_CREATE=no NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=5
sudo snapper -c home set-config TIMELINE_CREATE=no NUMBER_LIMIT=20 NUMBER_LIMIT_IMPORTANT=10 \
     ALLOW_USERS="$USER" SYNC_ACL=yes
sudo systemctl enable --now snapper-cleanup.timer grub-btrfsd.service

c "Taking 'pre-KWK-rice' snapshots"
sudo snapper -c root create -d "pre-KWK-rice" -c number -u important=yes
snapper -c home create -d "pre-KWK-rice" -c number -u important=yes
sudo grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1

c "Installing rice packages (snap-pac snapshots this automatically)"
sudo pacman -S --needed --noconfirm bat btop zoxide zsh-autosuggestions zsh-syntax-highlighting cava
yay -S --needed --noconfirm --answerdiff None --answerclean None --removemake \
    catppuccin-cursors-mocha papirus-folders-catppuccin-git

c "Done! Snapshots:"
sudo snapper -c root list | tail -3
snapper -c home list | tail -2
