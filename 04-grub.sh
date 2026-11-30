#!/usr/bin/env bash
# KWK Rice — step 4: install the Kode With Kevin GRUB theme (needs sudo).
# Undo: sudo cp /etc/default/grub.bak-kwk /etc/default/grub && sudo grub-mkconfig -o /boot/grub/grub.cfg
set -euo pipefail
SRC="$HOME/Projects/kwk-rice/grub-theme/kwk"
sudo install -d /boot/grub/themes/kwk
sudo cp -r "$SRC"/. /boot/grub/themes/kwk/
[[ -f /etc/default/grub.bak-kwk ]] || sudo cp /etc/default/grub /etc/default/grub.bak-kwk
set_key() {  # set_key KEY VALUE  (replace or append in /etc/default/grub)
  if sudo grep -qE "^#?$1=" /etc/default/grub; then
    sudo sed -i -E "s|^#?$1=.*|$1=$2|" /etc/default/grub
  else echo "$1=$2" | sudo tee -a /etc/default/grub >/dev/null; fi
}
set_key GRUB_THEME '"/boot/grub/themes/kwk/theme.txt"'
set_key GRUB_GFXMODE '"2560x1080,1920x1080,auto"'
sudo sed -i -E 's|^GRUB_BACKGROUND=|#GRUB_BACKGROUND=|' /etc/default/grub
sudo grub-mkconfig -o /boot/grub/grub.cfg
grep -q 'themes/kwk/theme.txt' /boot/grub/grub.cfg && echo -e "\n\e[1;38;2;137;180;250mKWK GRUB theme installed — reboot to see it.\e[0m"
