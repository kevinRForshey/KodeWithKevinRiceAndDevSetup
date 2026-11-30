#!/usr/bin/env python3
"""Build docs/KWK-Neovim-Guide.pdf — the KWK Neovim .NET IDE user guide.
Shortcut tables are generated from nvim/KEYS.md (the same file <Space>? opens), so they never drift.
usage: python3 docs/mkguide.py      (needs reportlab + pillow)"""
import os, re
from reportlab.lib.pagesizes import letter
from reportlab.lib.units import inch
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_LEFT, TA_CENTER
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (BaseDocTemplate, PageTemplate, Frame, Paragraph, Spacer, Table, TableStyle,
                                Image, PageBreak, KeepTogether, NextPageTemplate, CondPageBreak)

HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
OUT = os.path.join(HERE, "KWK-Neovim-Guide.pdf")

# ── fonts: JetBrains Mono Nerd Font, like everything else in the rice ───────
T = "/usr/share/fonts/TTF/JetBrainsMonoNerdFont%s-%s.ttf"
for name, fam, w in [("Body", "Propo", "Regular"), ("Body-B", "Propo", "Bold"), ("Body-I", "Propo", "Italic"),
                     ("Body-XB", "Propo", "ExtraBold"), ("Mono", "Mono", "Regular"), ("Mono-B", "Mono", "Bold")]:
    pdfmetrics.registerFont(TTFont(name, T % (fam, w)))
pdfmetrics.registerFontFamily("Body", normal="Body", bold="Body-B", italic="Body-I", boldItalic="Body-B")

# ── Catppuccin: Mocha for chrome, Latte-ish paper for readable body pages ────
M = dict(base="#1e1e2e", mantle="#181825", crust="#11111b", text="#cdd6f4", sub="#a6adc8", s0="#313244", s1="#45475a",
         blue="#89b4fa", mauve="#cba6f7", green="#a6e3a1", peach="#fab387", yellow="#f9e2af", pink="#f5c2e7", teal="#94e2d5")
L = dict(paper="#eff1f5", card="#e6e9ef", line="#ccd0da", text="#4c4f69", sub="#6c6f85", blue="#1e66f5",
         mauve="#8839ef", green="#40a02b", peach="#fe640b", red="#d20f39", teal="#179299")
C = lambda h: colors.HexColor(h)

BODY = 11.5   # bigger than usual on purpose: easier on the eyes
st = {
    "h1": ParagraphStyle("h1", fontName="Body-XB", fontSize=24, leading=30, textColor=C(L["mauve"]), spaceBefore=4, spaceAfter=10),
    "h2": ParagraphStyle("h2", fontName="Body-B", fontSize=16, leading=21, textColor=C(L["blue"]), spaceBefore=14, spaceAfter=6),
    "h3": ParagraphStyle("h3", fontName="Body-B", fontSize=13, leading=17, textColor=C(L["text"]), spaceBefore=10, spaceAfter=4),
    "p": ParagraphStyle("p", fontName="Body", fontSize=BODY, leading=BODY * 1.5, textColor=C(L["text"]), spaceAfter=7),
    "li": ParagraphStyle("li", fontName="Body", fontSize=BODY, leading=BODY * 1.45, textColor=C(L["text"]),
                         leftIndent=16, bulletIndent=4, spaceAfter=3),
    "cell": ParagraphStyle("cell", fontName="Body", fontSize=10.5, leading=14, textColor=C(L["text"])),
    "key": ParagraphStyle("key", fontName="Mono-B", fontSize=10.5, leading=14, textColor=C(L["mauve"])),
    "code": ParagraphStyle("code", fontName="Mono", fontSize=10, leading=14, textColor=C(M["text"])),
    "cap": ParagraphStyle("cap", fontName="Body-I", fontSize=9.5, leading=13, textColor=C(L["sub"]), alignment=TA_CENTER, spaceAfter=10),
    "note": ParagraphStyle("note", fontName="Body", fontSize=10.5, leading=15, textColor=C(L["text"])),
}

def md(s):
    """tiny markdown → reportlab markup: `code`, **bold**, [Rider hints]"""
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    s = re.sub(r"`([^`]+)`", lambda m: f'<font name="Mono-B" color="{L["mauve"]}">{m.group(1)}</font>', s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", s)
    s = re.sub(r"\[([^\]]+)\]", lambda m: f'<font color="{L["sub"]}" size="9.5">[{m.group(1)}]</font>', s)
    return s

def P(t, s="p"): return Paragraph(md(t), st[s])
def bullets(items): return [Paragraph(md(i), st["li"], bulletText="•") for i in items]

def code(lines):
    t = Table([[Paragraph(l.replace("&", "&amp;").replace("<", "&lt;").replace(" ", "&nbsp;") or "&nbsp;", st["code"])] for l in lines],
              colWidths=[6.9 * inch])
    t.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), C(M["base"])),
                           ("LEFTPADDING", (0, 0), (-1, -1), 12), ("TOPPADDING", (0, 0), (-1, -1), 1),
                           ("BOTTOMPADDING", (0, 0), (-1, -1), 1),
                           ("TOPPADDING", (0, 0), (-1, 0), 9), ("BOTTOMPADDING", (0, -1), (-1, -1), 9),
                           ("LINEBEFORE", (0, 0), (0, -1), 3, C(M["blue"]))]))
    return KeepTogether([t, Spacer(1, 8)])

def note(text, color=L["blue"]):
    t = Table([[Paragraph(md(text), st["note"])]], colWidths=[6.9 * inch])
    t.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), C(L["card"])), ("LINEBEFORE", (0, 0), (0, -1), 3, C(color)),
                           ("LEFTPADDING", (0, 0), (-1, -1), 12), ("RIGHTPADDING", (0, 0), (-1, -1), 12),
                           ("TOPPADDING", (0, 0), (-1, -1), 8), ("BOTTOMPADDING", (0, 0), (-1, -1), 8)]))
    return KeepTogether([t, Spacer(1, 8)])

def table(rows, widths, head=None, keycol=True):
    data = []
    if head: data.append([Paragraph(f'<font color="{M["base"]}"><b>{h}</b></font>', st["cell"]) for h in head])
    for r in rows:
        data.append([Paragraph(md(c) if not (keycol and i == 0) else md(c), st["key"] if (keycol and i == 0) else st["cell"])
                     for i, c in enumerate(r)])
    t = Table(data, colWidths=widths, repeatRows=1 if head else 0)
    style = [("VALIGN", (0, 0), (-1, -1), "TOP"), ("LEFTPADDING", (0, 0), (-1, -1), 7), ("RIGHTPADDING", (0, 0), (-1, -1), 7),
             ("TOPPADDING", (0, 0), (-1, -1), 4.5), ("BOTTOMPADDING", (0, 0), (-1, -1), 4.5),
             ("LINEBELOW", (0, 0), (-1, -1), 0.5, C(L["line"]))]
    if head: style += [("BACKGROUND", (0, 0), (-1, 0), C(L["blue"]))]
    for i in range(1 if head else 0, len(data)):
        if (i % 2 == 0) == bool(head): style.append(("BACKGROUND", (0, i), (-1, i), C(L["card"])))
    t.setStyle(TableStyle(style))
    return t

def shot(path, caption, width=6.3 * inch):
    from PIL import Image as PI
    w, h = PI.open(path).size
    img = Image(path, width=width, height=width * h / w)
    frame = Table([[img]], colWidths=[width + 6])
    frame.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1.2, C(M["s1"])), ("BACKGROUND", (0, 0), (-1, -1), C(M["base"])),
                               ("LEFTPADDING", (0, 0), (-1, -1), 3), ("RIGHTPADDING", (0, 0), (-1, -1), 3),
                               ("TOPPADDING", (0, 0), (-1, -1), 3), ("BOTTOMPADDING", (0, 0), (-1, -1), 3)]))
    return KeepTogether([frame, Paragraph(caption, st["cap"])])

# ── page decoration ─────────────────────────────────────────────────────────
W, H = letter
def cover(c, doc):
    c.saveState()
    c.setFillColor(C(M["crust"])); c.rect(0, 0, W, H, fill=1, stroke=0)
    wp = os.path.expanduser("~/Pictures/Wallpapers/kwk-glyphs-2560x1080.png")
    if os.path.exists(wp):   # the KWK Glyphs wallpaper as a banner
        bh = W * 1080 / 2560
        c.drawImage(wp, 0, H - bh - 0.9 * inch, width=W, height=bh)
    y = H - W * 1080 / 2560 - 1.75 * inch
    c.setFillColor(C(M["blue"])); c.setFont("Body-XB", 40); c.drawString(0.8 * inch, y, "KWK Neovim")
    c.setFillColor(C(M["mauve"])); c.setFont("Body-B", 20); c.drawString(0.8 * inch, y - 0.5 * inch, "A Catppuccin .NET IDE in the terminal")
    c.setFillColor(C(M["sub"])); c.setFont("Body", 13)
    for i, line in enumerate(["How to use it · every shortcut · every plugin · how it's managed",
                              "Roslyn · Razor · netcoredbg · test explorer · Claude Code"]):
        c.drawString(0.8 * inch, y - 1.05 * inch - i * 0.3 * inch, line)
    # palette strip
    for i, k in enumerate(["blue", "mauve", "pink", "peach", "yellow", "green", "teal"]):
        c.setFillColor(C(M[k])); c.roundRect(0.8 * inch + i * 0.42 * inch, 1.35 * inch, 0.32 * inch, 0.32 * inch, 5, fill=1, stroke=0)
    c.setFillColor(C(M["sub"])); c.setFont("Body", 10)
    c.drawString(0.8 * inch, 0.9 * inch, "Kode With Kevin  ·  EndeavourOS + GNOME + kitty  ·  ~/Projects/kwk-rice/nvim")
    c.restoreState()

def page(c, doc):
    c.saveState()
    c.setFillColor(C(L["paper"])); c.rect(0, 0, W, H, fill=1, stroke=0)
    c.setFillColor(C(M["base"])); c.rect(0, H - 0.55 * inch, W, 0.55 * inch, fill=1, stroke=0)
    c.setFillColor(C(M["blue"])); c.rect(0, H - 0.58 * inch, W, 0.03 * inch, fill=1, stroke=0)
    c.setFont("Body-B", 10.5); c.setFillColor(C(M["blue"])); c.drawString(0.75 * inch, H - 0.35 * inch, "KWK Neovim")
    c.setFont("Body", 10); c.setFillColor(C(M["sub"])); c.drawString(1.75 * inch, H - 0.35 * inch, "·  .NET IDE guide")
    c.setFillColor(C(M["mauve"])); c.drawRightString(W - 0.75 * inch, H - 0.35 * inch, getattr(doc, "section", ""))
    c.setFont("Body", 9.5); c.setFillColor(C(L["sub"])); c.drawCentredString(W / 2, 0.45 * inch, str(doc.page))
    c.restoreState()

class Doc(BaseDocTemplate):
    def afterFlowable(self, f):
        if isinstance(f, Paragraph) and f.style.name == "h1":
            self.section = f.getPlainText()
            self.notify("TOCEntry", (0, self.section, self.page))

doc = Doc(OUT, pagesize=letter, title="KWK Neovim — .NET IDE Guide", author="Kode With Kevin",
          leftMargin=0.8 * inch, rightMargin=0.8 * inch, topMargin=0.9 * inch, bottomMargin=0.8 * inch)
fr = Frame(doc.leftMargin, doc.bottomMargin, doc.width, doc.height, id="f")
doc.addPageTemplates([PageTemplate("cover", [fr], onPage=cover), PageTemplate("body", [fr], onPage=page)])

# ── KEYS.md → tables ────────────────────────────────────────────────────────
def keys_sections():
    secs, cur, rows, intro = [], None, [], []
    for line in open(os.path.join(REPO, "nvim", "KEYS.md"), encoding="utf-8"):
        line = line.rstrip("\n")
        if line.startswith("## "):
            if cur: secs.append((cur, intro, rows))
            cur, rows, intro = line[3:], [], []
        elif cur and line.startswith("|") and not re.match(r"\|\s*-", line) and "| Key |" not in line:
            # split on | that are outside `code` spans (keys like `<Space>|` contain a pipe)
            cells, buf, tick = [], "", False
            for ch in line.strip().strip("|"):
                if ch == "`": tick = not tick
                if ch == "|" and not tick: cells.append(buf.strip()); buf = ""
                else: buf += ch
            cells.append(buf.strip())
            rows.append(cells[:2])
        elif cur and line.strip() and not line.startswith("|"):
            intro.append(line.strip())
    if cur: secs.append((cur, intro, rows))
    return secs

S = []
S += [NextPageTemplate("body"), PageBreak()]

# ── 1. Start here ───────────────────────────────────────────────────────────
S += [P("Start here", "h1"),
      P("KWK Neovim turns Neovim into a full .NET IDE that looks like the rest of the rice: Catppuccin Mocha, "
        "JetBrains Mono, KWK branding. It speaks the **same C# engine as Visual Studio and VS Code** (Microsoft's Roslyn "
        "language server), debugs with **netcoredbg**, has a **Rider-style unit test explorer**, and puts **Claude Code** one key away."),
      P("Open it inside a solution folder:", "h3"),
      code(["cd ~/Projects/MySolution", "nvim                 # dashboard: f find file, s open solution, n new project"]),
      P("Five keys to learn first", "h2"),
      table([["<Space>", "Leader key. Press it and **wait** — a menu (which-key) shows every command"],
             ["<Space>e", "Explorer open/close"],
             ["F5  /  <Space>5", "Debug  /  run without debugging"],
             ["<Space>c", "Claude Code panel (in visual mode: send the selection)"],
             ["<Space>?", "The full cheat sheet, inside Neovim"]], [1.6 * inch, 5.3 * inch]),
      Spacer(1, 10),
      shot(os.path.join(HERE, "img", "dashboard.png"), "The KWK dashboard (gradient KWK logo, quick actions, startup time)."),
      shot(os.path.join(HERE, "img", "whichkey.png"),
           "Press Space and wait: which-key lists every command. Above the menu: usages counts, breadcrumbs, inferred types and a Roslynator hint."),
      ]

# ── 2. From Vim ─────────────────────────────────────────────────────────────
S += [PageBreak(), P("Coming from Vim", "h1"),
      P("Everything you know still works: modes, motions, operators, text objects, registers, macros, `:s`, `:g`, `.` repeat, "
        "splits and `:w`. Neovim is a fork of Vim; the differences are underneath."),
      table([["Your Vim setup", "KWK Neovim"],
             ["~/.vimrc (Vimscript)", "~/.config/nvim → ~/Projects/kwk-rice/nvim (Lua)"],
             ["pathogen + ~/.vim/bundle", "**lazy.nvim** — installs, lazy-loads, updates and pins plugins"],
             ["leader = Space", "leader = Space (same)"],
             ["NERDTree (<Space>e)", "Snacks explorer (<Space>e) with icons, git status, preview"],
             ["FZF (<Space>ff)", "Snacks picker (<Space>ff, <Space>/, <Space><Space>) with live preview"],
             ["omnisharp-vim", "**Roslyn** via easy-dotnet — refactorings, analyzers, Razor, code lens"],
             ["ALE (lint/fix)", "Native LSP diagnostics + conform.nvim (CSharpier, Prettier) on save"],
             ["SuperTab completion", "blink.cmp: as-you-type menu, docs popup, signature help, ghost text"],
             ["vim-airline", "lualine (Catppuccin) with .NET run/debug status"],
             ["vim-fugitive / gitgutter", "gitsigns (inline blame, hunks), diffview, lazygit"],
             ["vim-commentary / surround", "built-in gc / gcc, mini.surround (gsa, gsd, gsr)"],
             ["AsyncRun dotnet build", "easy-dotnet: build/run/watch/test with output panel & problem list"]],
            [2.5 * inch, 4.4 * inch], keycol=False),
      Spacer(1, 10),
      note("Your old Vim is untouched. `vim` still starts Vim 9 with your ~/.vimrc; `nvim` starts KWK Neovim. "
           "Use whichever you like while you learn."),
      P("Things that will feel new", "h2")]
S += bullets(["**Floating windows everywhere.** Hover docs (`K`), diagnostics, pickers and menus float with rounded Catppuccin borders. "
              "`q` or `Esc` closes them.",
              "**Completion pops up as you type.** `Enter` accepts, `Tab`/`Shift+Tab` move, `Ctrl+Space` opens it on demand.",
              "**`s` is a jump key** (flash.nvim): press `s`, type two letters of where you want to go, then the label. "
              "Vim's own `s` is still available as `cl`.",
              "**Format on save** is on (CSharpier for C#). Toggle with `<Space>uf`.",
              "**Terminals are buffers.** In a terminal, `Ctrl+\\ Ctrl+n` returns to Normal mode; in the Claude panel `Ctrl+q` does it."])

# ── 3. Workflow ─────────────────────────────────────────────────────────────
S += [CondPageBreak(3 * inch), P("A day of .NET work", "h1"),
      P("1. Open the solution", "h2"),
      P("`cd` to the folder with your `.sln` / `.slnx` and run `nvim`. Roslyn starts loading the solution straight away; "
        "progress shows bottom-right and the statusline shows the active project. With several solutions, `<Space>nS` picks one."),
      P("2. Find your way around", "h2")]
S += bullets(["`<Space><Space>` search everywhere · `<Space>ff` files · `<Space>/` text in files · `<Space>sS` any symbol in the solution",
              "`F12`/`gd` definition · `gr` usages · `gI` implementations · `]]`/`[[` jump between usages in the file",
              "`<Space>o` (Alt+7) structure panel · `<Space>;` breadcrumbs · `<Space>e` explorer (`A` adds a new class)"])
S += [P("3. Write code", "h2")]
S += bullets(["Completion includes types from namespaces you haven't imported yet; picking one adds the `using`.",
              "`Alt+Enter` (or `<Space>la`): quick fixes and refactorings from Roslyn **plus 500+ Roslynator analyzers**: "
              "extract method, introduce variable, implement interface, generate constructor, and more.",
              "`F2` renames everywhere. Renaming a class also renames its file, like Rider.",
              "Inlay hints show inferred types and parameter names (`<Space>uh` to toggle). Grey \"N references\" lines are code lenses.",
              "`<Space>lc` writes a `///` XML doc comment for the method or class under the cursor."])
S += [P("4. Build and run", "h2"),
      table([["<Space>5  /  Ctrl+F5", "Run the startup project without the debugger"],
             ["<Space>6", "Build the startup project"],
             ["<Space>nB", "Build the whole solution; errors land in the Problems list (`<Space>xx`)"],
             ["<Space>nw", "`dotnet watch` hot reload"],
             ["<Space>nR", "Run with a launchSettings.json profile (ASP.NET: http/https)"],
             ["<Space>nj", "Show/hide the build & run output panel"]], [1.9 * inch, 5.0 * inch]),
      P("The statusline shows a play button with the project name: left-click runs it, right-click debugs it. "
        "It turns green while running and orange while debugging."),
      P("5. Debug", "h2"),
      P("Set a breakpoint with `F9`, press `F5`, and pick the project the first time. When it stops, the debugger windows open: "
        "variables, watches, call stack, breakpoints, console, and live CPU/memory graphs. "
        "Step with `F10`/`F11`/`Shift+F11`, hover a value or `<Space>de` to evaluate, and type in the REPL (`<Space>dr`) "
        "to run expressions or change variables (`x = 5`). `Shift+F5` stops."),
      P("6. Test", "h2"),
      P("`<Space>nt` opens the test explorer: solution → project → namespace → class → test, with pass/fail counts. "
        "In it, `r` runs, `d` debugs, `p` peeks at the stack trace, `]f` jumps to the next failure. "
        "In a test file, gutter icons show each test's result, and `<Space>tr` / `<Space>td` run or debug the test under the cursor."),
      P("7. Packages, secrets, database, HTTP", "h2")]
S += bullets(["`<Space>na` adds a NuGet package (search as you type) · `<Space>no` shows outdated packages inline · "
              "in a `.csproj`, package names and versions autocomplete.",
              "`<Space>ns` opens the project's **user secrets** JSON.",
              "`<Space>nm` / `<Space>nM` add an **EF Core** migration / update the database.",
              "`<Space>D` opens the **database explorer** (SQL Server, PostgreSQL, SQLite, MySQL) with SQL completion.",
              "In a `.http` file (Web API templates ship one), `<Space>rs` sends the request under the cursor and shows the response."])
S += [P("8. Ask Claude", "h2"),
      P("`<Space>c` opens Claude Code in a panel on the right. It sees which file you have open and what you've selected. "
        "When it proposes an edit, a side-by-side diff opens: `<Space>aa` accepts, `<Space>ad` rejects. "
        "Select code and press `<Space>c` to send it; `<Space>ab` adds the whole file. `Ctrl+h` jumps back to your code."),
      note("Claude runs through your `headroom wrap claude` alias, the same as in the terminal.", L["peach"])]

# ── 4. Shortcuts (generated) ────────────────────────────────────────────────
S += [CondPageBreak(3 * inch), P("Every shortcut", "h1"),
      P("Generated from `nvim/KEYS.md`, the same file `<Space>?` opens. Rider / Visual Studio equivalents are in brackets.")]
for title, intro, rows in keys_sections():
    if not rows and not intro: continue
    block = [P(title, "h2")]
    if rows: block.append(table(rows, [1.95 * inch, 4.95 * inch]))
    for i in intro: block.append(Spacer(1, 4)); block.append(P(i))
    S += [CondPageBreak(1.6 * inch)] + block

# ── 5. What's installed ─────────────────────────────────────────────────────
S += [PageBreak(), P("What's inside", "h1"),
      P("Each plugin is a GitHub repo that **lazy.nvim** downloads and loads when needed. Config: one file per area in "
        "`nvim/lua/plugins/`."),
      P(".NET", "h2"),
      table([["easy-dotnet.nvim", "The .NET brain: Roslyn LSP for C#/Razor/CSHTML, build/run/watch, test explorer, debugger setup, "
              "NuGet, user secrets, EF Core, templates, solution picker, project-file completion", "dotnet.lua"],
             ["roslyn-language-server", "Microsoft's C# language server (installed as a dotnet global tool)", "—"],
             ["EasyDotnet (server)", "easy-dotnet's helper process (dotnet global tool)", "—"],
             ["nvim-dap + dap-ui", "Debug adapter client + VS-style debugger windows; netcoredbg engine", "dotnet.lua"],
             ["nvim-dap-virtual-text", "Variable values shown next to the code while debugging", "dotnet.lua"],
             ["kulala.nvim", ".http / REST client (Rider's HTTP Client)", "dotnet.lua"],
             ["vim-dadbod + ui + completion", "Database explorer and SQL completion", "tools.lua"],
             ["neogen", "/// XML doc comment generator", "tools.lua"],
             ["CSharpier", "Opinionated C# formatter, runs on save (Mason)", "editor.lua"]],
            [1.85 * inch, 3.95 * inch, 1.1 * inch], head=["Plugin / tool", "What it does", "File"]),
      P("Editor & UI", "h2"),
      table([["catppuccin/nvim", "Colour scheme (Mocha), themes every plugin below", "ui.lua"],
             ["snacks.nvim", "Dashboard, pickers, explorer, notifications, terminal, lazygit, indent guides, smooth scroll, zen", "ui.lua"],
             ["lualine.nvim", "Statusline with .NET run/debug status and active project", "ui.lua"],
             ["bufferline.nvim", "Editor tabs", "ui.lua"],
             ["dropbar.nvim", "Breadcrumbs (Rider's navigation bar)", "ui.lua"],
             ["noice.nvim", "Floating command line, messages, LSP progress", "ui.lua"],
             ["which-key.nvim", "The pop-up key menu", "ui.lua"],
             ["mini.icons", "File & symbol icons", "ui.lua"],
             ["nvim-treesitter (+context)", "Syntax trees: highlighting, folding, sticky class/method header", "editor.lua"],
             ["blink.cmp", "Completion menu, signature help, snippets", "editor.lua"],
             ["conform.nvim", "Format on save (CSharpier, Prettier, StyLua)", "editor.lua"],
             ["tiny-inline-diagnostic", "Pretty inline error/warning bubbles", "editor.lua"],
             ["trouble.nvim", "Problems window", "editor.lua"],
             ["aerial.nvim", "Structure window", "editor.lua"],
             ["gitsigns / diffview", "Git gutter, blame, hunks / full diff & history views", "editor.lua"],
             ["flash.nvim", "`s` jump-anywhere", "editor.lua"],
             ["mini.ai / surround / pairs", "Better text objects, surround, auto-pairs", "editor.lua"],
             ["persistence.nvim", "Sessions per folder", "editor.lua"],
             ["grug-far.nvim", "Search & replace across files", "editor.lua"],
             ["todo-comments, render-markdown", "Highlighted TODO/FIXME; rendered Markdown", "editor, tools"],
             ["claudecode.nvim", "Claude Code IDE integration (diffs, selection, context)", "claude.lua"]],
            [1.85 * inch, 3.95 * inch, 1.1 * inch], head=["Plugin", "What it does", "File"]),
      KeepTogether([P("Other languages", "h2"),
      P("Installed by **Mason** and started by Neovim's built-in LSP client (`lsp.lua`): vtsls (TypeScript/JavaScript), html, cssls, "
        "jsonls + SchemaStore (appsettings.json, launchSettings.json, package.json… get validation and completion), yamlls, eslint, "
        "emmet, tailwindcss, lemminx (XML: .props, .targets, .resx), lua_ls, dockerls, bashls. Formatters: prettierd, stylua.")])]

# ── 6. Managing it ──────────────────────────────────────────────────────────
S += [PageBreak(), P("Managing it", "h1"),
      P("Four things get installed, each with its own manager:"),
      table([["Plugins", "lazy.nvim", ":Lazy", "U update · S sync · X clean · L log · P profile"],
             ["Language servers, formatters", "Mason", ":Mason", "U update all · i install · X uninstall"],
             ["Syntax parsers", "nvim-treesitter", ":TSUpdate", "updates every parser"],
             [".NET tools", "dotnet CLI", "shell", "dotnet tool update -g EasyDotnet  (same for roslyn-language-server, dotnet-ef)"]],
            [1.6 * inch, 1.2 * inch, 0.9 * inch, 3.2 * inch], head=["What", "Managed by", "Open", "Keys / command"], keycol=False),
      P("The files", "h2"),
      code(["~/Projects/kwk-rice/",
            "├── 11-nvim.sh              # rebuild everything on a new machine",
            "├── docs/                   # this guide (mkguide.py builds it)",
            "└── nvim/                   # = ~/.config/nvim (symlink)",
            "    ├── init.lua            # loads options, lazy.nvim, keymaps",
            "    ├── KEYS.md             # cheat sheet  (<Space>?)",
            "    ├── lazy-lock.json      # exact plugin versions (commit this!)",
            "    ├── lsp/easy_dotnet.lua # Roslyn settings: inlay hints, code lens…",
            "    └── lua/",
            "        ├── kwk/            # options, keymaps, autocmds, parser list",
            "        └── plugins/        # ui, editor, lsp, dotnet, claude, tools"]),
      P("Updating safely", "h2")]
S += bullets(["Take a snapshot first: `snapper -c home create -d \"before nvim update\"`.",
              "`:Lazy` then `U`. If something breaks, `:Lazy restore` puts every plugin back to the commits in `lazy-lock.json`.",
              "Commit `lazy-lock.json` after an update that works, so `11-nvim.sh` reproduces exactly that set.",
              "easy-dotnet suggests Roslyn updates by itself; accept, or run `dotnet-easydotnet roslyn update`."])
S += [P("Adding a plugin", "h2"),
      P("Create a file in `nvim/lua/plugins/` (or add to one) that returns a spec, then restart Neovim; lazy.nvim installs it:"),
      code(['-- nvim/lua/plugins/mine.lua',
            'return {',
            '  { "author/plugin-name.nvim",',
            '    event = "VeryLazy",            -- or ft = "cs", cmd = "Foo", keys = {...}',
            '    opts = { },                    -- passed to require("plugin-name").setup()',
            '    keys = { { "<leader>X", "<cmd>Foo<cr>", desc = "Do the thing" } },',
            '  },',
            '}']),
      P("When something's wrong", "h2"),
      table([[":checkhealth easy-dotnet", "Roslyn, server, debugger, Razor, file-watching status"],
             [":checkhealth", "Everything (Neovim, plugins, providers)"],
             [":Dotnet _server restart", "Restart the .NET server (stuck build/test/debug)"],
             ["<Space>lR", "Restart language servers (stale errors after a big git checkout)"],
             [":Lazy restore", "Back to the pinned plugin versions"],
             [":Mason", "See failed tool installs (press the log key)"],
             ["snapper -c home list", "Roll back ~/.config and ~/.local/share/nvim from a snapshot"]],
            [2.2 * inch, 4.7 * inch]),
      KeepTogether([P("Rebuild on another machine", "h2"), code(["git clone <your kwk-rice repo> ~/Projects/kwk-rice",
            "cd ~/Projects/kwk-rice && ./11-nvim.sh",
            "#  1. pacman: neovim, ripgrep, fd, lazygit, node, Nerd Font   [sudo]",
            "#     + .NET SDK 11 and 10 (with ASP.NET) into ~/.dotnet via dotnet-install.sh",
            "#  2. dotnet tools: EasyDotnet, roslyn-language-server, dotnet-ef",
            "#  3. links ~/.config/nvim -> kwk-rice/nvim (old config backed up)",
            "#  4. installs plugins, Mason tools and treesitter parsers headlessly",
            "./11-nvim.sh --no-sudo      # re-run later without the package step"])]),
      ]

doc.build(S)
print(OUT)
