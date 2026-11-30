-- KWK Neovim: autocommands
local au = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("kwk", { clear = true })

-- flash the yanked text
au("TextYankPost", { group = group, callback = function() vim.hl.on_yank({ timeout = 180 }) end })

-- return to last cursor position when reopening a file
au("BufReadPost", {
  group = group,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- per-language indentation & rulers (same as the old vimrc)
au("FileType", { group = group, pattern = { "cs", "razor" }, callback = function()
  vim.opt_local.colorcolumn = "120"
end })
au("FileType", { group = group,
  pattern = { "javascript", "typescript", "typescriptreact", "javascriptreact", "html", "css", "scss",
              "json", "jsonc", "json5", "yaml", "xml", "lua" },
  callback = function() vim.opt_local.shiftwidth = 2; vim.opt_local.tabstop = 2 end })

-- LSP niceties on attach: inlay hints on by default, codelens (references / run test) for C#
au("LspAttach", {
  group = group,
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then return end
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
    if client:supports_method("textDocument/codeLens") then
      vim.lsp.codelens.enable(true, { bufnr = ev.buf })
    end
  end,
})

-- close helper windows with q
au("FileType", { group = group,
  pattern = { "help", "qf", "lspinfo", "checkhealth", "notify", "dap-float", "grug-far" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end })

-- keep splits even when the terminal resizes
au("VimResized", { group = group, command = "tabdo wincmd =" })
