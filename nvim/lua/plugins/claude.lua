-- KWK Neovim: Claude Code inside Neovim (coder/claudecode.nvim).
-- Same IDE protocol as the VS Code / JetBrains extensions: Claude sees your open file & selection,
-- and proposes edits as side-by-side diffs you accept or reject.
--   <Space>c  toggle Claude Code (right-hand panel)
--   <Space>a… more Claude actions (send selection, add file, accept/deny diff, resume …)
local claude_cmd = vim.fn.executable("headroom") == 1 and "headroom wrap claude" or "claude"

return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = { "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel", "ClaudeCodeAdd", "ClaudeCodeSend",
            "ClaudeCodeTreeAdd", "ClaudeCodeStatus", "ClaudeCodeStart", "ClaudeCodeStop", "ClaudeCodeOpen",
            "ClaudeCodeClose", "ClaudeCodeDiffAccept", "ClaudeCodeDiffDeny", "ClaudeCodeCloseAllDiffs" },
    opts = {
      terminal_cmd = claude_cmd,            -- same as the `claude` alias in zsh
      focus_after_send = true,
      terminal = { split_side = "right", split_width_percentage = 0.38, provider = "snacks" },
      diff_opts = { layout = "vertical", open_in_new_tab = false },
    },
    keys = {
      { "<leader>c", "<cmd>ClaudeCode<cr>", desc = "Claude Code (toggle)", mode = { "n" } },
      { "<leader>c", "<cmd>ClaudeCodeSend<cr>", desc = "Send selection to Claude", mode = { "x" } },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume a conversation" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue last conversation" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Choose model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add this file to context" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Send selection" },
      { "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", desc = "Add file from explorer", ft = { "snacks_picker_list" } },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept Claude's change" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Reject Claude's change" },
      { "<leader>aD", "<cmd>ClaudeCodeCloseAllDiffs<cr>", desc = "Close all Claude diffs" },
      { "<leader>a?", "<cmd>ClaudeCodeStatus<cr>", desc = "Connection status" },
    },
    init = function()
      -- In the Claude panel: Ctrl+h/j/k/l jumps out to other windows, Ctrl+q leaves terminal mode
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "claudecode",
        callback = function(ev)
          for _, k in ipairs({ "h", "j", "k", "l" }) do
            vim.keymap.set("t", "<C-" .. k .. ">", "<C-\\><C-n><C-w>" .. k, { buffer = ev.buf })
          end
          vim.keymap.set("t", "<C-q>", "<C-\\><C-n>", { buffer = ev.buf, desc = "Leave terminal mode" })
        end,
      })
    end,
  },
}
