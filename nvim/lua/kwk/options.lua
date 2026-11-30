-- KWK Neovim: editor options (carried over from Kevin's ~/.vimrc where it made sense)
local o = vim.opt

-- files
o.undofile = true
o.swapfile = false
o.backup = false
o.writebackup = false
o.autowrite = true
o.confirm = true

-- look
o.termguicolors = true
o.number = true
o.relativenumber = false
o.cursorline = true
o.signcolumn = "yes"
o.laststatus = 3                 -- one global statusline
o.showmode = false               -- lualine shows the mode
o.cmdheight = 0                  -- noice draws the command line
o.winborder = "rounded"          -- rounded borders on every float (0.11+)
o.pumheight = 12
o.pumblend = 0
o.list = true
o.listchars = { tab = "» ", trail = "·", extends = "›", precedes = "‹", nbsp = "␣" }
o.fillchars = { eob = " ", fold = " ", foldopen = "\u{f078}", foldclose = "\u{f054}", foldsep = " ", diff = "╱" }
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.linebreak = true
o.breakindent = true
o.smoothscroll = true
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.conceallevel = 2

-- editing
o.expandtab = true
o.tabstop = 4
o.shiftwidth = 4
o.shiftround = true
o.smartindent = true
o.clipboard = "unnamedplus"
o.mouse = "a"
o.virtualedit = "block"
o.completeopt = "menu,menuone,noselect"

-- search
o.ignorecase = true
o.smartcase = true
o.inccommand = "split"
o.grepprg = "rg --vimgrep"

-- timing
o.updatetime = 250
o.timeoutlen = 400

-- folds (treesitter, all open by default)
o.foldlevel = 99
o.foldlevelstart = 99
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""

-- diagnostics: inline messages are drawn by tiny-inline-diagnostic
vim.diagnostic.config({
  virtual_text = false,
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "\u{f057}",
      [vim.diagnostic.severity.WARN]  = "\u{f071}",
      [vim.diagnostic.severity.INFO]  = "\u{f05a}",
      [vim.diagnostic.severity.HINT]  = "\u{f0eb}",
    },
  },
})
