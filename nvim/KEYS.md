# KWK Neovim — key cheat sheet

`<Space>` is the leader. Press it and wait: **which-key** pops up every menu below.
Rider/Visual Studio equivalents are in brackets.

## The big ones

| Key | Does |
|---|---|
| `<Space>c` | **Claude Code** panel (toggle). In visual mode: send the selection to Claude |
| `<Space>e` / `Alt+1` | **Explorer** open/close (`A` in the explorer = new C# class/interface/record) |
| `t` / `h` (in explorer) | Open the file in a new window side by side / below (`h` on a folder still collapses it) |
| `F5` | **Debug**: start the startup project, or continue if paused |
| `<Space>5` / `Ctrl+F5` | **Run without debugging** |
| `<Space>6` | Build the startup project |
| `<Space>7` | Test the startup project |
| `<Space><Space>` | Search everywhere [Shift Shift] |
| `Alt+Enter` | Quick fixes & refactorings [Alt+Enter] |
| `F2` | Rename symbol [Shift+F6] — renames the file too when it's a class |
| `F12` / `gd` | Go to definition [Ctrl+B] |
| `Shift+F12` / `gr` | Find usages [Alt+F7] |
| `K` | Quick documentation [Ctrl+Q] |
| `<Space>?` | This cheat sheet |

## Debugging (netcoredbg)

| Key | Does |
|---|---|
| `F5` | Start / continue |
| `Shift+F5` | Stop |
| `<Space>dR` | Restart |
| `F9` / `<Space>db` | Toggle breakpoint |
| `<Space>dB` | Conditional breakpoint |
| `<Space>dl` | Logpoint (print without stopping) |
| `F10` / `F11` / `Shift+F11` | Step over / into / out |
| `<Space>dc` | Run to cursor |
| `<Space>de` | Evaluate expression (works on a selection) |
| `<Space>du` | Show/hide debugger windows (variables, watches, stack, console, CPU/RAM) |
| `<Space>dr` | Debug console (REPL) — `x = 5` changes a variable live |
| `<Space>dX` | Clear all breakpoints |

## .NET  (`<Space>n…`)

| Key | Does |
|---|---|
| `<Space>nb` / `nB` | Build project / build solution → Problems list |
| `<Space>nr` / `nR` | Run / run with a launchSettings profile |
| `<Space>nw` | Hot reload (`dotnet watch`) |
| `<Space>nd` | Debug (pick project) |
| `<Space>nt` | **Unit test explorer** (Rider-style tree) |
| `<Space>nT` | Run every test in the solution |
| `<Space>na` / `nA` | Add / remove NuGet package |
| `<Space>no` | Outdated packages (shown inline in the .csproj) |
| `<Space>ns` | User secrets |
| `<Space>nn` | New project or item from a template |
| `<Space>nS` | Choose the solution |
| `<Space>ne` | Solution-wide errors & warnings |
| `<Space>nu` | Fix usings |
| `<Space>nm` / `nM` | EF Core: add migration / update database |
| `<Space>nj` | Build/run output panel |
| `<Space>nc` / `nx` | Clean / restore |
| `Ctrl+p` | Run the default launch profile |

**In a test file:** `<Space>tr` run test under cursor · `<Space>tf` run file · `<Space>td` debug test ·
`<Space>tp` peek stack trace.
**In the test explorer:** `r` run · `R` run all · `d` debug · `p` stack trace · `g` go to file ·
`o` expand · `]f` / `[f` next/previous failure · `q` close.

## Code / LSP  (`<Space>l…`)

| Key | Does |
|---|---|
| `<Space>la` | Code actions [Alt+Enter] |
| `<Space>lr` | Rename [Shift+F6] |
| `<Space>lf` | Reformat (CSharpier / Prettier) [Ctrl+Alt+L] — also runs on save; `<Space>uf` toggles |
| `<Space>lc` | Generate `///` XML doc comment |
| `<Space>ll` | Run the code lens on this line (usages, Run Test / Debug Test) |
| `<Space>ld` | Show this line's diagnostics |
| `<Space>lt` | References/definitions side panel |
| `<Space>lR` | Restart language servers |
| `gI` / `gy` / `gD` | Implementation / type definition / declaration |
| `<Space>ss` / `<Space>sS` | Symbols in file / in solution [Ctrl+F12 / Ctrl+Alt+Shift+N] |
| `<Space>o` / `Alt+7` | Structure panel |
| `<Space>;` | Breadcrumb picker |
| `]]` / `[[` | Next / previous usage of the symbol under the cursor |
| `F8` / `]e` / `[e` | Next problem / next error / previous error |
| `Ctrl+k` (insert) | Parameter info |

## Claude Code  (`<Space>c`, `<Space>a…`)

| Key | Does |
|---|---|
| `<Space>c` | Toggle the Claude panel / send selection |
| `<Space>ab` | Add the current file to Claude's context |
| `<Space>as` | Send selection (or the file under the cursor in the explorer) |
| `<Space>aa` / `<Space>ad` | Accept / reject Claude's proposed change (diff) |
| `<Space>ar` / `<Space>aC` | Resume a conversation / continue the last one |
| `<Space>am` | Choose model |
| `Ctrl+h/j/k/l` (in Claude) | Jump to another window · `Ctrl+q` leaves terminal mode |

## Find & search  (`<Space>f…`, `<Space>s…`)

| Key | Does |
|---|---|
| `<Space>ff` | Find file [Ctrl+Shift+N] |
| `<Space>fr` | Recent files [Ctrl+E] |
| `<Space>fb` | Open tabs |
| `<Space>fp` | Projects |
| `<Space>/` | Find in files [Ctrl+Shift+F] |
| `<Space>sw` | Find the word under the cursor |
| `<Space>sr` | Replace in files [Ctrl+Shift+R] |
| `<Space>sd` | Diagnostics picker |
| `<Space>xx` / `<Space>xX` | Problems: solution / this file |
| `<Space>xt` | TODO list |
| `<Space>su` | Undo history |
| `<Space>sk` | Search all keymaps |

## Terminal, git, database, HTTP

| Key | Does |
|---|---|
| `Ctrl+/` | Floating terminal |
| `<Space>j` / `Alt+F12` | Terminal panel at the bottom |
| `<Space>!` | Run a shell command and show its output |
| `<Space>gg` | Lazygit |
| `<Space>gd` / `<Space>gh` | Diff working tree / file history |
| `]h` / `[h` | Next / previous changed block |
| `<Space>gp` / `gs` / `gr` / `gb` | Preview / stage / roll back change · blame line |
| `<Space>D` | Database explorer (SQL Server, Postgres, SQLite, MySQL) |
| `<Space>rs` / `ra` / `re` | `.http` files: send request / send all / pick environment |

## Editing & windows

| Key | Does |
|---|---|
| `Ctrl+s` | Save |
| `s` / `S` | Jump anywhere on screen / select a code block |
| `gcc` / `gc` | Comment line / selection [Ctrl+/] |
| `gsa` `gsd` `gsr` | Add / delete / replace surrounding quotes, brackets, tags |
| `Alt+j` / `Alt+k` | Move line or selection down / up |
| `Shift+h` / `Shift+l` | Previous / next tab |
| `<Space>bd` / `bo` / `bp` | Close tab / close others / pin tab |
| `Ctrl+h/j/k/l` | Move between windows |
| `<Space>-` / `<Space>|` | Split below / right |
| `<Space>uh` / `uw` / `ur` / `uf` | Toggle inlay hints / wrap / relative numbers / format on save |
| `<Space>z` | Zen mode |
| `<Space>qs` / `<Space>ql` | Restore session for this folder / last session |
| `<Space>qq` | Quit all |

## Commands worth knowing

`:Dotnet` (every .NET command) · `:Lazy` (plugins) · `:Mason` (language servers/tools) ·
`:checkhealth easy-dotnet` · `:Dotnet _server restart` (restart the .NET server) · `:DBUI` · `:KwkKeys`
