#!/usr/bin/env bash
# KWK rice — app theming: Firefox (Catppuccin theme + userChrome + startpage), Rider (Catppuccin Islands, 14pt), lsd.
# Rerunnable. Existing files are backed up to backups/apps-<timestamp>/ before first overwrite.
set -euo pipefail
K=~/Projects/kwk-rice; A=$K/apps; BK=$K/backups/apps-$(date +%Y%m%d-%H%M%S)
put() { # put <src> <dst> : copy, backing up a differing original
  local s=$1 d=$2; mkdir -p "$(dirname "$d")"
  if [[ -e $d ]] && ! cmp -s "$s" "$d"; then mkdir -p "$BK"; cp -a "$d" "$BK/$(echo "$d" | tr / _)"; fi
  cp "$s" "$d"
}

# ---- Firefox ----------------------------------------------------------------
FFROOT=~/.config/mozilla/firefox
P=$FFROOT/$(awk -F= '/^\[Install/{f=1} f&&/^Default=/{print $2; exit}' "$FFROOT/profiles.ini")
if pgrep -x firefox >/dev/null; then echo "!! Close Firefox first, then re-run."; exit 1; fi
cp "$K/kwk-icon.png" "$A/firefox/startpage/logo.png"
cp ~/Pictures/Wallpapers/kwk-glyphs-2560x1080.png "$A/firefox/startpage/bg.png"
put "$A/firefox/user.js"        "$P/user.js"
put "$A/firefox/userChrome.css" "$P/chrome/userChrome.css"
echo "Firefox: prefs + userChrome + startpage -> $P"

# ---- Rider ------------------------------------------------------------------
RC=$(ls -d ~/.config/JetBrains/Rider20* 2>/dev/null | sort -V | tail -1)
if [[ -n $RC ]]; then
  if pgrep -f 'rider' | xargs -r ps -o comm= -p | grep -q java; then echo "!! Close Rider first, then re-run."; exit 1; fi
  RIDER=~/.local/share/JetBrains/Toolbox/scripts/rider
  RP=~/.local/share/JetBrains/$(basename "$RC")
  [[ -d "$RP/Catppuccin Theme" && -d "$RP/Catppuccin Icons" ]] || \
    "$RIDER" installPlugins com.github.catppuccin.jetbrains com.github.catppuccin.jetbrains_icons >/dev/null 2>&1
  for f in laf.xml colors.scheme.xml editor-font.xml console-font.xml ui.lnf.xml; do put "$A/rider/$f" "$RC/options/$f"; done
  echo "Rider: Catppuccin Mocha Islands + JetBrains Mono 14 -> $RC"
fi

# ---- lsd --------------------------------------------------------------------
put "$A/lsd/config.yaml" ~/.config/lsd/config.yaml
put "$A/lsd/colors.yaml" ~/.config/lsd/colors.yaml
echo "lsd: Catppuccin colors"

[[ -d $BK ]] && echo "Backups of replaced files: $BK"
# Firefox theme must come from addons.mozilla.org (signed); one click to add it:
if ! grep -q '2adf0361-e6d8-4b74-b3bc-3f450e8ebb69' "$P/extensions.json" 2>/dev/null; then
  echo "Opening Firefox: click 'Add' on the Catppuccin Mocha Blue theme."
  setsid -f firefox "https://addons.mozilla.org/firefox/downloads/file/3989617/catppuccin_mocha_blue_git-2.0.xpi" >/dev/null 2>&1
fi
