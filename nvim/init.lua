-- ╔══════════════════════════════════════════════════════════════╗
-- ║  KWK Neovim — Catppuccin Mocha .NET IDE (Kode With Kevin)     ║
-- ║  Roslyn LSP · Razor · netcoredbg · Rider-style test runner    ║
-- ╚══════════════════════════════════════════════════════════════╝
-- Lives in ~/Projects/kwk-rice/nvim (symlinked to ~/.config/nvim).
-- Keys: <Space> is leader. Press <Space> and wait for the which-key menu.
--       :KwkKeys shows the Rider-style cheat sheet.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("kwk.options")

-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  install = { colorscheme = { "catppuccin" } },
  checker = { enabled = true, notify = false },   -- check for plugin updates quietly
  change_detection = { notify = false },
  ui = { border = "rounded", backdrop = 100 },
  performance = {
    rtp = { disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin", "netrwPlugin" } },
  },
})

require("kwk.keymaps")
require("kwk.autocmds")
