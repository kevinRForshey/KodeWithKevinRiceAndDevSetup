-- KWK Neovim: terminals, commands, database browser, docs comments, markdown
return {
  -- ── Terminals & shell commands (snacks.terminal) ───────────────────
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>j", function() Snacks.terminal(nil, { win = { position = "bottom", height = 0.3 } }) end,
        desc = "Terminal panel (Alt+F12)", mode = { "n", "t" } },
      { "<A-F12>", function() Snacks.terminal(nil, { win = { position = "bottom", height = 0.3 } }) end,
        desc = "Terminal panel", mode = { "n", "t" } },
      { "<leader>!", function()
          Snacks.input({ prompt = "Run command" }, function(cmd)
            if cmd and cmd ~= "" then
              Snacks.terminal(cmd, { interactive = false, auto_close = false, win = { position = "bottom", height = 0.3 } })
            end
          end)
        end, desc = "Run a shell command" },
      { "<leader>gG", function() Snacks.terminal("gh dash || gh pr status") end, desc = "GitHub (gh)" },
    },
  },

  -- ── Database tool window (Rider's Database view): SQL Server, Postgres, SQLite, MySQL ──
  {
    "kristijanhusak/vim-dadbod-ui",
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    keys = { { "<leader>D", "<cmd>DBUIToggle<cr>", desc = "Database explorer" } },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_show_database_icon = 1
      vim.g.db_ui_win_position = "left"
      vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
    end,
  },
  {
    "saghen/blink.cmp",
    opts = {
      sources = {
        per_filetype = { sql = { "dadbod", "snippets", "buffer" } },
        providers = { dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" } },
      },
    },
  },

  -- ── /// XML doc comments for methods, classes, properties ──────────
  {
    "danymat/neogen",
    cmd = "Neogen",
    keys = { { "<leader>lc", function() require("neogen").generate() end, desc = "Generate /// doc comment" } },
    opts = { snippet_engine = "nvim", languages = { cs = { template = { annotation_convention = "xmldoc" } } } },
  },

  -- ── Pretty README / docs rendering ─────────────────────────────────
  { "MeanderingProgrammer/render-markdown.nvim", ft = "markdown", opts = { code = { border = "thick" } } },
}
