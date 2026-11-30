#!/usr/bin/env bash
# KWK Rice — step 3: GTK3 theme + Catppuccin folder icons (needs sudo).
set -euo pipefail
sudo pacman -S --needed --noconfirm adw-gtk-theme
sudo papirus-folders -C cat-mocha-blue --theme Papirus-Dark
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
echo "Done — folders are Catppuccin blue, GTK3 apps follow the Catppuccin colors."
