-- KWK Neovim: general keymaps. Plugin keys live with their plugin (lua/plugins/*.lua).
-- Rider habits that work in a terminal: Alt+Enter (fix/actions), F2 (rename), F12 (go to definition),
-- F5/F9/F10/F11 (debug), Shift+Shift ≈ <Space><Space> (search everywhere).
local map = vim.keymap.set

-- save / quit
map({ "n", "i", "x" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })
map("n", "<Esc>", "<cmd>nohlsearch<cr><Esc>", { desc = "Clear search highlight" })

-- windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<leader>-", "<C-w>s", { desc = "Split below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split right" })
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Taller window" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Shorter window" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Narrower window" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Wider window" })

-- buffers (tabs in the bufferline)
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous tab" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next tab" })

-- editing
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

-- diagnostics
map("n", "]e", function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, float = true }) end, { desc = "Next error" })
map("n", "[e", function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR, float = true }) end, { desc = "Previous error" })
map("n", "<F8>", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next problem (Rider F2/F8)" })
map("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- toggles
map("n", "<leader>uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
map("n", "<leader>uw", "<cmd>set wrap!<cr>", { desc = "Toggle word wrap" })
map("n", "<leader>ur", "<cmd>set relativenumber!<cr>", { desc = "Toggle relative numbers" })

-- cheat sheet
vim.api.nvim_create_user_command("KwkKeys", function()
  vim.cmd.edit(vim.fn.stdpath("config") .. "/KEYS.md")
end, { desc = "KWK keymap cheat sheet" })
map("n", "<leader>?", "<cmd>KwkKeys<cr>", { desc = "KWK cheat sheet" })
