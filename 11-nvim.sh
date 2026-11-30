#!/usr/bin/env bash
# KWK rice — step 11: KWK Neovim, a Catppuccin .NET IDE (Roslyn, Razor, netcoredbg, test explorer, Claude Code).
#
# Rebuilds the whole setup on a fresh EndeavourOS/Arch machine:
#   1. packages (Neovim, ripgrep, fd, lazygit, Node, Nerd Font)                               [sudo]
#   1b. .NET SDK 11 + 10 (with ASP.NET Core) into ~/.dotnet via Microsoft's dotnet-install.sh
#   2. .NET global tools (EasyDotnet server, Roslyn language server, dotnet-ef)
#   3. links ~/.config/nvim -> <this repo>/nvim   (an existing config is moved to backups/ first)
#   4. installs every plugin, language server, formatter and treesitter parser headlessly
#
# Rerunnable. Flags:  --no-sudo   skip step 1 (packages already installed)
# Undo: rm ~/.config/nvim && mv <repo>/backups/nvim-<date> ~/.config/nvim ;  rm -rf ~/.local/share/nvim
set -euo pipefail
K=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
c() { printf '\n\e[1;38;2;137;180;250m==> %s\e[0m\n' "$*"; }
ok() { printf '\e[38;2;166;227;161m  ✓ %s\e[0m\n' "$*"; }
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$DOTNET_ROOT:$DOTNET_ROOT/tools:$HOME/.local/share/nvim/mason/bin:$PATH"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1

# ── 1. packages ──────────────────────────────────────────────────────────
if [[ ${1:-} != --no-sudo ]]; then
  c "Packages                                                     [sudo]"
  PKGS=(neovim git curl unzip tar gzip gcc make ripgrep fd lazygit nodejs npm
        ttf-jetbrains-mono-nerd
        imagemagick tree-sitter-cli)
  sudo pacman -S --needed --noconfirm "${PKGS[@]}"
  ok "pacman: ${PKGS[*]}"
fi

# ── 1b. .NET SDKs (Arch packages lag behind; Microsoft's script has every channel) ──
c ".NET SDK 11 + 10  ->  ~/.dotnet"
DI=$(mktemp -d)/dotnet-install.sh
curl -fsSL https://dot.net/v1/dotnet-install.sh -o "$DI"
for ch in 11.0 10.0; do bash "$DI" --channel "$ch" --install-dir "$DOTNET_ROOT" --no-path >/dev/null && ok "SDK $ch"; done
if ! grep -q 'DOTNET_ROOT=' ~/.zshrc 2>/dev/null; then
  printf '\n# .NET SDKs from dotnet-install.sh (kwk-rice 11-nvim.sh)\nexport DOTNET_ROOT="$HOME/.dotnet"\nexport PATH="$DOTNET_ROOT:$DOTNET_ROOT/tools:$PATH"\n' >> ~/.zshrc
  ok "DOTNET_ROOT + PATH added to ~/.zshrc"
fi
mkdir -p ~/.config/environment.d     # same for apps started from GNOME (Rider…), after next login
printf 'DOTNET_ROOT=${HOME}/.dotnet\nPATH=${HOME}/.dotnet:${HOME}/.dotnet/tools:${PATH}\n' > ~/.config/environment.d/50-dotnet.conf
dotnet --list-sdks | sed 's/^/    /'

# ── 2. .NET tools ────────────────────────────────────────────────────────
c ".NET global tools"
tool() { # tool <id> [extra install args]
  local id=$1; shift
  if dotnet tool list -g | awk 'NR>2{print tolower($1)}' | grep -qx "${id,,}"; then
    dotnet tool update -g "$id" "$@" >/dev/null && ok "$id (updated)"
  else
    dotnet tool install -g "$id" "$@" >/dev/null && ok "$id"
  fi
}
tool EasyDotnet                              # easy-dotnet.nvim's server: runner, tests, debugger, NuGet…
tool roslyn-language-server --prerelease     # Microsoft's C#/Razor language server (same as VS Code)
tool dotnet-ef                               # Entity Framework Core migrations (<Space>nm / nM)

# ── 3. config link ───────────────────────────────────────────────────────
c "Neovim config  ->  $K/nvim"
CFG=~/.config/nvim
if [[ -L $CFG && $(readlink -f "$CFG") == "$K/nvim" ]]; then
  ok "already linked"
else
  if [[ -e $CFG || -L $CFG ]]; then
    BK=$K/backups/nvim-$(date +%Y%m%d-%H%M%S); mkdir -p "$K/backups"; mv "$CFG" "$BK"; ok "old config moved to $BK"
  fi
  mkdir -p ~/.config; ln -s "$K/nvim" "$CFG"; ok "linked"
fi

# ── 4. plugins, tools, parsers ───────────────────────────────────────────
c "Plugins (lazy.nvim)"
nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 && ok "plugins installed"

c "Language servers & formatters (Mason) — a few minutes the first time"
nvim --headless -c "lua require('lazy').load({ plugins = { 'mason-tool-installer.nvim' } })" \
     -c "MasonToolsInstallSync" -c qa >/dev/null 2>&1 && ok "Mason tools installed"

c "Treesitter parsers (C#, Razor, TS, SQL, …)"
nvim --headless -c "lua require('nvim-treesitter').install(require('kwk.parsers')):wait(900000)" -c qa >/dev/null 2>&1
ok "$(ls ~/.local/share/nvim/site/parser/*.so 2>/dev/null | wc -l) parsers compiled"

# ── 5. checks ────────────────────────────────────────────────────────────
c "Checks"
for b in nvim rg fd lazygit node dotnet roslyn-language-server dotnet-easydotnet csharpier vscode-html-language-server; do
  command -v "$b" >/dev/null && ok "$b" || printf '\e[38;2;243;139;168m  ✗ %s missing\e[0m\n' "$b"
done
dotnet --list-runtimes | grep -q "AspNetCore.App 11" && ok "ASP.NET Core 11 runtime" || \
  printf '\e[38;2;249;226;175m  ! ASP.NET Core 11 missing (re-run step 1b)\e[0m\n'
command -v claude >/dev/null || printf '\e[38;2;249;226;175m  ! Claude Code not found (needed for <Space>c): curl -fsSL https://claude.ai/install.sh | bash\e[0m\n'

echo
echo "Done. Start with:  nvim      (inside a solution folder)"
echo "Cheat sheet: <Space>?    Health: :checkhealth easy-dotnet"
