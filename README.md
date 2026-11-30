# KWK Rice — Kode With Kevin

A Catppuccin Mocha GNOME rice for EndeavourOS, themed end to end:
**GRUB → Plymouth → GDM → desktop → apps**, with JetBrains Mono Nerd Font at 14pt everywhere.

![KWK desktop](screenshots/hero.png)

| | |
|---|---|
| **OS / DE** | EndeavourOS · GNOME 51 (Wayland) |
| **Theme** | Catppuccin Mocha, blue accent ("safe recolor" gtk.css, no full GTK theme) |
| **Font** | JetBrainsMono Nerd Font (Propo for UI, Mono for code), 14pt |
| **Terminal** | kitty + zsh + starship · fastfetch (KWK logo) · btop · cava · bat · lsd |
| **Top bar** | Open Bar "islands" · Space Bar · Logo Menu (KWK) · Multi Monitor Bar |
| **Windows** | Tiling Shell gaps · rounded corners · Blur my Shell · floating dock |
| **Motion** | Burn My Windows (Matrix open / Hexagon close) · wobbly windows · magic lamp |
| **Widgets** | Desktop Widgets: glowing clock + typed C# line + now playing · glass system card |
| **Apps** | Firefox (Catppuccin theme, userChrome, KWK startpage) · Rider (Catppuccin Mocha Islands) |
| **Editor** | **KWK Neovim** — a Catppuccin .NET IDE: Roslyn (C#/Razor), netcoredbg, test explorer, Claude Code ([guide](docs/KWK-Neovim-Guide.pdf)) |
| **.NET** | SDK 11 + 10 (with ASP.NET Core) in `~/.dotnet` via `dotnet-install.sh` |

## Layout

```
01-install.sh    safety net (snapper, snap-pac, grub-btrfs) + packages        [sudo]
02-gnome.sh      all GNOME/extension settings via dconf — rerunnable
03-system.sh     system bits                                                  [sudo]
04-grub.sh       KWK GRUB theme       (grub-theme/mkgrub.py)                  [sudo]
05-gdm.sh        KWK login screen     (gdm/mklogin.py, gdm/kwk-gdm-theme)     [sudo]
06-plymouth.sh   KWK boot splash      (plymouth/mkplymouth.py)                [sudo]
07-apps.sh       Firefox, Rider, lsd  (apps/)
08-motion.sh     window effects       (motion/*.conf)
09-widgets.sh    desktop widgets      (widgets/kwk-widgets.py, widgets/kwk-widget-stats)
11-nvim.sh       KWK Neovim .NET IDE + .NET 11/10 SDKs (nvim/ -> ~/.config/nvim)          [sudo]
nvim/            Neovim config (lazy.nvim, easy-dotnet, Claude Code) · KEYS.md cheat sheet
docs/            KWK-Neovim-Guide.pdf (built by docs/mkguide.py from nvim/KEYS.md)
kwk-sync.sh      copy live dotfiles into dotfiles/  (--restore to put them back)
showcase/        kwk-showcase: stages the screenshot layout (kitty: fastfetch | btop / cava)
wallpapers/      mkwalls.py — procedural KWK wallpapers (aurora, circuit, synthwave, glyphs)
bin/             kwk-rescue, kwk-splash-test, kwk-gdm-theme
```

Everything visual is **generated** from the KWK logo by the Python scripts, so the
build outputs (`*/build/`, `grub-theme/kwk/`) are not committed.

## Install (fresh machine)

```sh
git clone <this repo> ~/Projects/kwk-rice && cd ~/Projects/kwk-rice
./01-install.sh && ./02-gnome.sh && ./03-system.sh
./04-grub.sh && ./05-gdm.sh && ./06-plymouth.sh
./07-apps.sh && ./08-motion.sh && ./09-widgets.sh && ./11-nvim.sh
./kwk-sync.sh --restore      # kitty, zsh, starship, fastfetch, btop, cava, bat, lsd, gtk.css
install -m755 bin/kwk-rescue bin/kwk-splash-test ~/.local/bin/
```
Log out and back in afterwards (Wayland loads new extensions only at login).

## KWK Neovim

`nvim` inside a solution folder. `<Space>` then wait for the menu, `<Space>?` for every key.
`F5` debug · `<Space>5` run · `<Space>e` explorer · `<Space>c` Claude Code · `<Space>nt` tests.
Full guide: [docs/KWK-Neovim-Guide.pdf](docs/KWK-Neovim-Guide.pdf). Your old `vim` + `~/.vimrc` are untouched.

## Safety net

Snapshots are taken before every round (`snapper -c home list`, `btrfs-assistant`).
If something breaks, switch to a text console (Ctrl+Alt+F3), log in, and run:

| Command | Undoes |
|---|---|
| `kwk-rescue` | disables all extensions + gtk.css overrides |
| `kwk-rescue --full` | also restores every GNOME setting from before the rice |
| `kwk-rescue --apps` | Firefox userChrome/user.js, Rider theme |
| `kwk-rescue --gdm` | stock login screen |
| `kwk-rescue --plymouth` | plain-text boot (or press `e` in GRUB and delete `splash`) |

## Screenshot recipe

1. Start some music (feeds cava and the now-playing widget).
2. `kwk-showcase`
3. PrtSc → Screen, then `./kwk-sync.sh` copies it to `screenshots/` (rename the best one to `hero.png`).
