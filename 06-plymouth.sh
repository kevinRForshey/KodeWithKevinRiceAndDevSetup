#!/usr/bin/env bash
# KWK Rice — step 6: KWK Plymouth boot splash (needs sudo). Rerunnable.
# Undo: kwk-rescue --plymouth   (drops "splash" from the kernel line; boot goes back to plain text)
set -euo pipefail
R="$HOME/Projects/kwk-rice"
THEME="$R/plymouth/build/kwk"
[[ -f "$THEME/kwk.script" ]] || python3 "$R/plymouth/mkplymouth.py" "$HOME/Pictures/KodeWithKevinLogo.png" "$THEME"

sudo snapper -c root create -d "pre KWK plymouth" || true
sudo pacman -S --needed --noconfirm plymouth

sudo install -d /usr/share/plymouth/themes/kwk
sudo rm -f /usr/share/plymouth/themes/kwk/*
sudo cp "$THEME"/* /usr/share/plymouth/themes/kwk/
sudo install -d /etc/plymouth
sudo tee /etc/plymouth/plymouthd.conf >/dev/null <<'CONF'
[Daemon]
Theme=kwk
ShowDelay=0
DeviceTimeout=8
CONF

echo 'add_dracutmodules+=" plymouth "' | sudo tee /etc/dracut.conf.d/kwk-plymouth.conf >/dev/null

[[ -f /etc/default/grub.bak-kwk-plymouth ]] || sudo cp /etc/default/grub /etc/default/grub.bak-kwk-plymouth
if ! grep -qE "^GRUB_CMDLINE_LINUX_DEFAULT=.*\bsplash\b" /etc/default/grub; then
  sudo sed -i -E "s/^(GRUB_CMDLINE_LINUX_DEFAULT=['\"])(.*)(['\"])$/\1\2 quiet splash\3/" /etc/default/grub
fi
grep ^GRUB_CMDLINE_LINUX_DEFAULT /etc/default/grub

sudo dracut-rebuild
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo lsinitrd /boot/initramfs-linux-lts.img 2>/dev/null | grep -q 'plymouth/themes/kwk/kwk.script' \
  && echo -e "\n\e[1;38;2;137;180;250mKWK boot splash installed — reboot to see it (or test now: kwk-splash-test on a text console).\e[0m" \
  || echo -e "\n\e[1;38;2;243;139;168mWarning: theme not found in initramfs — check dracut output above.\e[0m"
