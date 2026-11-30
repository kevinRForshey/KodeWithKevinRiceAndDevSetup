#!/usr/bin/env bash
# Copy the live user configs into dotfiles/ (run before committing). Restore with: kwk-sync.sh --restore
set -euo pipefail
K=~/Projects/kwk-rice; D=$K/dotfiles
FILES=(.zshrc .config/starship.toml .config/kitty/kitty.conf .config/kitty/catppuccin-mocha.conf
  .config/fastfetch/config.jsonc .config/fastfetch/kwk-logo.png .config/btop/btop.conf
  .config/btop/themes/catppuccin_mocha.theme .config/cava/config .config/bat/config
  ".config/bat/themes/Catppuccin Mocha.tmTheme" .config/lsd/config.yaml .config/lsd/colors.yaml
  .config/gtk-3.0/gtk.css .config/gtk-4.0/gtk.css .config/lazygit/config.yml
  .config/environment.d/50-dotnet.conf)
if [[ ${1:-} == --restore ]]; then
  BK=$K/backups/dotfiles-$(date +%Y%m%d-%H%M%S)
  for f in "${FILES[@]}"; do
    [[ -e "$D/$f" ]] || continue
    if [[ -e ~/"$f" ]] && ! cmp -s "$D/$f" ~/"$f"; then mkdir -p "$BK/$(dirname "$f")"; cp -a ~/"$f" "$BK/$f"; fi
    mkdir -p ~/"$(dirname "$f")"; cp "$D/$f" ~/"$f"; echo "restored ~/$f"
  done
  [[ -d $BK ]] && echo "Previous versions saved in $BK"
  exit
fi
for f in "${FILES[@]}"; do [[ -e ~/"$f" ]] && { mkdir -p "$D/$(dirname "$f")"; cp ~/"$f" "$D/$f"; }; done
# newest screenshot(s) from GNOME's screenshot tool
ls -t ~/Pictures/Screenshots/*.png 2>/dev/null | head -3 | while read -r s; do cp -n "$s" "$K/screenshots/"; done || true
echo "Synced ${#FILES[@]} config files into $D"
