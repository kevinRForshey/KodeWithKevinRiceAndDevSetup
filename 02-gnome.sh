#!/usr/bin/env bash
# KWK Rice — step 2: GNOME shell look (Catppuccin Mocha, blue accent). No sudo needed.
# Safe to re-run. Undo everything with:  kwk-rescue --full
set -euo pipefail
w() { dconf write "$1" "$2"; }
RICE=$HOME/Projects/kwk-rice

# ── Catppuccin Mocha as Open Bar float triples ──────────────────────────
TEXT="['0.804','0.839','0.957']"; BASE="['0.118','0.118','0.180']"
MANTLE="['0.094','0.094','0.145']"; CRUST="['0.067','0.067','0.106']"
SURF0="['0.192','0.196','0.267']"; SURF1="['0.271','0.278','0.353']"
BLUE="['0.537','0.706','0.980']"

# ── Core GNOME ──────────────────────────────────────────────────────────
I=/org/gnome/desktop/interface
w $I/color-scheme "'prefer-dark'"
w $I/accent-color "'blue'"
w $I/cursor-theme "'catppuccin-mocha-blue-cursors'"
w $I/cursor-size 32                       # bigger cursor = easier to find
w $I/icon-theme "'Papirus-Dark'"
w $I/clock-format "'12h'"
w $I/clock-show-weekday true
w /org/gnome/mutter/center-new-windows true

# ── Wallpaper: KWK "Glyphs" (regenerate set: python3 $RICE/wallpapers/mkwalls.py <logo> ~/Pictures/Wallpapers)
WP="'file://$HOME/Pictures/Wallpapers/kwk-glyphs-2560x1080.png'"
w /org/gnome/desktop/background/picture-uri-dark "$WP"
w /org/gnome/desktop/background/picture-options "'zoom'"
w /org/gnome/desktop/screensaver/picture-uri "$WP"

# ── Extensions to enable ────────────────────────────────────────────────
EXT="['dash-to-dock@micxgx.gmail.com', 'tilingshell@ferrarodomenico.com', 'Vitals@CoreCoding.com', \
'arch-update@RaphaelRochet', 'claude-quota@andrearicchi.com', 'blur-my-shell@aunetx', \
'just-perfection-desktop@just-perfection', 'rounded-window-corners@fxgn', 'openbar@neuromorph', \
'space-bar@luchrioh', 'logomenu@aryan_k', 'multi-monitors-bar@frederykabryan', \
'weatherglass@vijaybala.dev', 'burn-my-windows@schneegans.github.com', \
'compiz-windows-effect@hermes83.github.com', 'compiz-alike-magic-lamp-effect@hermes83.github.com', \
'azclock@azclock.gitlab.com']"
w /org/gnome/shell/enabled-extensions "$EXT"
w /org/gnome/shell/disable-user-extensions false

# ── Open Bar: floating "islands" top bar ────────────────────────────────
O=/org/gnome/shell/extensions/openbar
w $O/bartype "'Islands'"; w $O/position "'Top'"
w $O/height 40.0; w $O/margin 6.0; w $O/bradius 14.0
w $O/bwidth 1; w $O/bordertype "'solid'"; w $O/neon false
w $O/bgalpha 0.0; w $O/isalpha 0.88; w $O/balpha 0.40
w $O/shadow true; w $O/shalpha 0.30; w $O/halpha 0.25; w $O/heffect false
w $O/menustyle true; w $O/mbgalpha 0.96; w $O/mbalpha 0.45; w $O/mhalpha 0.25
w $O/msalpha 0.90; w $O/mshalpha 0.10; w $O/smbgoverride true; w $O/smbgalpha 0.95
w $O/menu-radius 16; w $O/notif-radius 14; w $O/qtoggle-radius 50
w $O/accent-override true; w $O/auto-bgalpha false; w $O/bg-change false
w $O/wmaxbar true; w $O/bgalpha-wmax 1.0
w $O/dashdock-style "'Custom'"; w $O/dbgalpha 0.78; w $O/dbradius 100
w $O/disize 52; w $O/dborder true; w $O/dshadow true
w $O/color-scheme "'prefer-dark'"
# never let Open Bar write GTK/flatpak theme files — keeps apps safe
w $O/apply-gtk false; w $O/apply-flatpak false
w $O/apply-menu-shell false; w $O/apply-accent-shell false; w $O/apply-all-shell false
for p in "" dark- light-; do
  w $O/${p}fgcolor "$TEXT";   w $O/${p}bgcolor "$CRUST";  w $O/${p}iscolor "$MANTLE"
  w $O/${p}bcolor "$BLUE";    w $O/${p}hcolor "$BLUE";    w $O/${p}shcolor "$CRUST"
  w $O/${p}mfgcolor "$TEXT";  w $O/${p}mbgcolor "$BASE";  w $O/${p}mbcolor "$SURF1"
  w $O/${p}mhcolor "$BLUE";   w $O/${p}mscolor "$BLUE";   w $O/${p}mshcolor "$TEXT"
  w $O/${p}smbgcolor "$SURF0"; w $O/${p}accent-color "$BLUE"
  w $O/${p}boxcolor "$BASE";  w $O/${p}dbgcolor "$BASE";  w $O/${p}bgcolor-wmax "$CRUST"
done

# ── Space Bar: Catppuccin workspace pills ───────────────────────────────
S=/org/gnome/shell/extensions/space-bar
w $S/behavior/position "'left'"; w $S/behavior/position-index 1
w $S/behavior/show-empty-workspaces true; w $S/behavior/toggle-overview false
A=$S/appearance
w $A/workspace-margin 3
w $A/active-workspace-background-color "'rgba(137,180,250,1)'"
w $A/active-workspace-text-color "'rgba(17,17,27,1)'"
w $A/active-workspace-border-radius 10; w $A/active-workspace-padding-h 12
w $A/inactive-workspace-background-color "'rgba(69,71,90,0.55)'"
w $A/inactive-workspace-text-color "'rgba(205,214,244,1)'"
w $A/inactive-workspace-border-radius 10; w $A/inactive-workspace-border-radius-active true
w $A/empty-workspace-background-color "'rgba(0,0,0,0)'"
w $A/empty-workspace-text-color "'rgba(166,173,200,0.55)'"
w $A/empty-workspace-border-radius 10; w $A/empty-workspace-border-radius-active true

# ── Logo Menu: KWK logo in place of "Activities" ────────────────────────
L=/org/gnome/shell/extensions/Logo-menu
w $L/use-custom-icon true
w $L/custom-icon-path "'$RICE/kwk-icon.png'"
w $L/menu-button-icon-size 28; w $L/symbolic-icon false
w $L/menu-button-terminal "'kitty'"; w $L/show-power-options true
w $L/show-activities-button true

# ── Just Perfection: tidy-ups ───────────────────────────────────────────
J=/org/gnome/shell/extensions/just-perfection
w $J/activities-button false        # Logo Menu replaces it
w $J/startup-status 0               # boot to desktop, not overview
w $J/workspace-wrap-around true
w $J/workspace-popup false          # Space Bar already shows workspaces
w $J/window-demands-attention-focus true

# ── Blur my Shell ───────────────────────────────────────────────────────
B=/org/gnome/shell/extensions/blur-my-shell
w $B/panel/blur false               # Open Bar islands handle the bar
w $B/overview/blur true
w $B/appfolder/blur true
w $B/dash-to-dock/blur true
w $B/lockscreen/blur true
w $B/applications/blur false        # off: keeps windows sharp + fast

# ── Rounded corners (non-libadwaita apps, e.g. kitty) ──────────────────
R=/org/gnome/shell/extensions/rounded-window-corners-reborn
w $R/skip-libadwaita-app true
w $R/tweak-kitty-terminal true
w $R/global-rounded-corner-settings "{'padding': <{'left': <uint32 1>, 'right': <uint32 1>, 'top': <uint32 1>, 'bottom': <uint32 1>}>, 'keepRoundedCorners': <{'maximized': <false>, 'fullscreen': <false>}>, 'borderRadius': <uint32 12>, 'smoothing': <0>, 'borderColor': <[0.537, 0.706, 0.980, 1.0]>, 'enabled': <true>}"

# ── Tiling Shell: gaps + blue focus border ──────────────────────────────
T=/org/gnome/shell/extensions/tilingshell
w $T/inner-gaps 10; w $T/outer-gaps 10
w $T/enable-window-border false   # off: a separate border layer can't wobble with the window
w $T/window-use-custom-border-color true
w $T/window-border-color "'#89b4fa'"; w $T/window-border-width 2
w $T/enable-blur-snap-assistant true

# ── Dash to Dock: behaviour (Open Bar styles it) ────────────────────────
D=/org/gnome/shell/extensions/dash-to-dock
w $D/dash-max-icon-size 52
w $D/running-indicator-style "'DOTS'"
w $D/custom-theme-customize-running-dots true
w $D/custom-theme-running-dots-color "'#89b4fa'"
w $D/custom-theme-running-dots-border-color "'#89b4fa'"
w $D/show-trash false; w $D/show-mounts false
w $D/intellihide true; w $D/autohide true; w $D/dock-fixed false

# ── Multi Monitor Bar: top bar on the second monitor too ────────────────
M=/org/gnome/shell/extensions/multi-monitors-bar
w $M/show-panel true; w $M/show-indicator false
w $M/show-activities true; w $M/show-date-time true; w $M/date-time-position "'center'"
w $M/show-app-indicators true; w $M/force-workspaces-on-all-displays true
w $M/show-dock-on-extended-monitors false    # Dash to Dock already handles both screens
w $M/enable-blur-my-shell false               # Open Bar styles it like the main bar

# ── Nudge Open Bar to repaint if it's running ───────────────────────────
cur=$(dconf read $O/trigger-reload || echo false)
[[ "$cur" == "true" ]] && w $O/trigger-reload false || w $O/trigger-reload true

echo "GNOME rice settings applied. Log out and back in to load new extensions."
