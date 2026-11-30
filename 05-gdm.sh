#!/usr/bin/env bash
# KWK Rice — step 5: Kode With Kevin login screen (GDM). Needs sudo.
# Takes a snapper snapshot first. Undo:  sudo kwk-gdm-theme restore   (or: kwk-rescue --gdm)
set -euo pipefail
RICE=$HOME/Projects/kwk-rice; G=$RICE/gdm; B=$G/build
FONT="JetBrainsMono Nerd Font Propo 14"

sudo -v || { echo "sudo authentication failed — nothing changed. Run this from a terminal (kitty)."; exit 1; }
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &  # keep sudo alive

[[ -f $B/kwk-login.png ]] || python3 "$G/mklogin.py" "$HOME/Pictures/KodeWithKevinLogo.png" "$B"

echo "▸ Snapshot (root) before touching GDM"
sudo snapper -c root create -t single -c important -d "pre KWK GDM login theme" || { echo "  snapshot failed — aborting (nothing changed)"; exit 1; }

echo "▸ Installing kwk-gdm-theme + assets"
sudo install -Dm755 "$G/kwk-gdm-theme" /usr/local/bin/kwk-gdm-theme
sudo install -Dm644 "$B/kwk-login.png"    /usr/local/share/kwk-gdm/kwk-login.png
sudo install -Dm644 "$B/kwk-wordmark.png" /usr/local/share/kwk-gdm/kwk-wordmark.png
sudo install -Dm644 "$G/kwk-gdm.css"      /usr/local/share/kwk-gdm/kwk-gdm.css

echo "▸ Pacman hook: re-apply after gnome-shell updates"
sudo install -Dm644 /dev/stdin /etc/pacman.d/hooks/kwk-gdm-theme.hook <<'EOF'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = gnome-shell

[Action]
Description = Re-applying KWK login screen theme...
When = PostTransaction
Exec = /usr/local/bin/kwk-gdm-theme apply
EOF

echo "▸ Greeter settings (dconf: fonts 14pt, cursor, icons, accent, wordmark)"
sudo install -Dm644 /dev/stdin /etc/dconf/profile/gdm <<'EOF'
user-db:user
system-db:gdm
file-db:/usr/share/gdm/greeter-dconf-defaults
EOF
sudo install -Dm644 /dev/stdin /etc/dconf/db/gdm.d/90-kwk <<EOF
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
accent-color='blue'
font-name='$FONT'
cursor-theme='catppuccin-mocha-blue-cursors'
cursor-size=32
icon-theme='Papirus-Dark'
clock-format='12h'
clock-show-weekday=true

[org/gnome/login-screen]
logo='/usr/local/share/kwk-gdm/kwk-wordmark.png'
EOF
sudo dconf update

echo "▸ Same monitor layout at login as on the desktop"
GCFG=/var/lib/gdm/seat0/config
if sudo test -d "$GCFG" && [[ -f $HOME/.config/monitors.xml ]]; then
  owner=$(sudo stat -c %u:%g "$GCFG")
  sudo install -m644 -o "${owner%:*}" -g "${owner#*:}" "$HOME/.config/monitors.xml" "$GCFG/monitors.xml"
else
  echo "  (skipped: $GCFG not found)"
fi

echo "▸ Patching the login theme"
sudo /usr/local/bin/kwk-gdm-theme apply

echo "▸ Account picture → KWK avatar"
install -Dm644 "$B/kwk-avatar.png" "$HOME/Projects/kwk-rice/kwk-avatar.png"
busctl call org.freedesktop.Accounts "/org/freedesktop/Accounts/User$(id -u)" \
  org.freedesktop.Accounts.User SetIconFile s "$HOME/Projects/kwk-rice/kwk-avatar.png" \
  && echo "  set" || echo "  (could not set avatar — set it in Settings → System → Users)"

echo -e "\n\e[1;38;2;137;180;250mKWK login screen installed.\e[0m  Log out (or reboot) to see it."
echo "If anything looks wrong at login: Ctrl+Alt+F3 → log in → sudo kwk-gdm-theme restore"
