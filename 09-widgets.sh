#!/usr/bin/env bash
# KWK rice — desktop widgets: big glowing clock + typed C# line + now-playing (left),
# glass system card with CPU/RAM/GPU/SSD meters (right). Uses 'Desktop Widgets' (azclock).
# Rerunnable. Layout: widgets/kwk-widgets.py  ·  feed: widgets/kwk-widget-stats
set -euo pipefail
K=~/Projects/kwk-rice; U=azclock@azclock.gitlab.com
if [[ ! -d ~/.local/share/gnome-shell/extensions/$U ]]; then
  V=$(gnome-shell --version | grep -o '[0-9]*' | head -1); TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
  url=$(curl -fsS "https://extensions.gnome.org/extension-info/?uuid=$U&shell_version=$V" |
        python3 -c 'import json,sys;print(json.load(sys.stdin)["download_url"])')
  curl -fsSL -o "$TMP/w.zip" "https://extensions.gnome.org$url" && gnome-extensions install --force "$TMP/w.zip"
fi
mkdir -p ~/.local/bin && ln -sf "$K/widgets/kwk-widget-stats" ~/.local/bin/kwk-widget-stats
python3 -I "$K/widgets/kwk-widgets.py"
python3 - "$U" <<'PY'
import subprocess,sys,ast
k="/org/gnome/shell/enabled-extensions"
l=ast.literal_eval((subprocess.run(["dconf","read",k],capture_output=True,text=True).stdout.strip() or "[]").replace("@as ",""))
if sys.argv[1] not in l: l.append(sys.argv[1]); subprocess.run(["dconf","write",k,str(l)])
PY
echo "Widgets configured. Log out/in if the extension was just installed."
