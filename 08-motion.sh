#!/usr/bin/env bash
# KWK rice — window motion: Burn My Windows (Matrix open / Hexagon close, Catppuccin colors),
# Compiz wobbly windows, magic-lamp minimize. Rerunnable. Takes effect after log out/in (Wayland).
# Tweak effects in the Burn My Windows prefs app; turn all off: kwk-rescue (disables extensions).
set -euo pipefail
K=~/Projects/kwk-rice
SHELLV=$(gnome-shell --version | grep -o '[0-9]*' | head -1)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
for u in burn-my-windows@schneegans.github.com compiz-windows-effect@hermes83.github.com \
         compiz-alike-magic-lamp-effect@hermes83.github.com; do
  [[ -d ~/.local/share/gnome-shell/extensions/$u ]] && continue
  url=$(curl -fsS "https://extensions.gnome.org/extension-info/?uuid=$u&shell_version=$SHELLV" |
        python3 -c 'import json,sys;print(json.load(sys.stdin)["download_url"])')
  curl -fsSL -o "$TMP/$u.zip" "https://extensions.gnome.org$url"
  gnome-extensions install --force "$TMP/$u.zip"; echo "installed $u"
done

# Burn My Windows: replace profiles with the two KWK ones
P=~/.config/burn-my-windows/profiles; mkdir -p "$P"
if ls "$P"/*.conf >/dev/null 2>&1; then mkdir -p "$K/backups/bmw"; mv "$P"/*.conf "$K/backups/bmw/"; fi
cp "$K/motion/kwk-open.conf"  "$P/1000-kwk-open.conf"
cp "$K/motion/kwk-close.conf" "$P/1001-kwk-close.conf"
dconf write /org/gnome/shell/extensions/burn-my-windows/last-extension-version 999   # skip legacy migration
dconf write /org/gnome/shell/extensions/burn-my-windows/show-support-dialog false

# Enable (02-gnome.sh carries the same list)
for u in burn-my-windows@schneegans.github.com compiz-windows-effect@hermes83.github.com \
         compiz-alike-magic-lamp-effect@hermes83.github.com; do
  gnome-extensions enable "$u" 2>/dev/null || python3 - "$u" <<'PY'
import subprocess,sys,ast
k="/org/gnome/shell/enabled-extensions"
cur=subprocess.run(["dconf","read",k],capture_output=True,text=True).stdout.strip() or "[]"
l=ast.literal_eval(cur.replace("@as ",""))
if sys.argv[1] not in l: l.append(sys.argv[1]); subprocess.run(["dconf","write",k,str(l)])
PY
done
echo "Motion extensions configured. Log out and back in to see them."
