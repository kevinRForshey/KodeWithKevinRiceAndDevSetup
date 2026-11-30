-- KWK Neovim: editing — treesitter, completion, formatting, git, structure view, problems, navigation
return {
  -- ── Treesitter (main branch, Neovim 0.12 API) ──────────────────────
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local parsers = require("kwk.parsers")
      require("nvim-treesitter").install(parsers)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kwk_ts", { clear = true }),
        callback = function(ev)
          -- C#/Razor keep Vim's cindent + Roslyn formatting: treesitter indent is unreliable there
          if pcall(vim.treesitter.start, ev.buf) and not vim.tbl_contains({ "cs", "razor" }, ev.match) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  { "nvim-treesitter/nvim-treesitter-context", event = "BufReadPost",
    opts = { max_lines = 3, multiline_threshold = 1 } },   -- sticky class/method header
  { "windwp/nvim-ts-autotag", event = "InsertEnter", opts = {} },

  -- ── Completion ─────────────────────────────────────────────────────
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "default",              -- <C-space> open, <C-y> accept, <C-n>/<C-p> move
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
        menu = {
          border = "rounded",
          draw = { treesitter = { "lsp" }, columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } } },
        },
        documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
        ghost_text = { enabled = true },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
  },
  { "folke/lazydev.nvim", ft = "lua",
    opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } }, "snacks.nvim" } } },

  -- ── Formatting (CSharpier for C#, prettierd for web) ───────────────
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = { { "<leader>lf", function() require("conform").format({ async = true }) end, mode = { "n", "x" }, desc = "Reformat code (Ctrl+Alt+L)" } },
    opts = {
      formatters_by_ft = {
        cs = { "csharpier" },
        lua = { "stylua" },
        javascript = { "prettierd" }, typescript = { "prettierd" },
        javascriptreact = { "prettierd" }, typescriptreact = { "prettierd" },
        css = { "prettierd" }, scss = { "prettierd" }, html = { "prettierd" },
        json = { "prettierd" }, jsonc = { "prettierd" }, yaml = { "prettierd" }, markdown = { "prettierd" },
      },
      default_format_opts = { lsp_format = "fallback" },   -- razor etc. fall back to Roslyn's formatter
      format_on_save = function(buf)
        if vim.g.kwk_autoformat == false or vim.b[buf].kwk_autoformat == false then return end
        return { timeout_ms = 3000 }
      end,
    },
    init = function()
      vim.keymap.set("n", "<leader>uf", function()
        vim.g.kwk_autoformat = vim.g.kwk_autoformat == false
        vim.notify("Format on save: " .. (vim.g.kwk_autoformat == false and "off" or "on"))
      end, { desc = "Toggle format on save" })
    end,
  },

  -- ── Inline diagnostics (pretty, Rider-like error bubbles) ──────────
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    opts = { preset = "powerline", options = { show_source = { enabled = true, if_many = true }, multilines = { enabled = true } } },
  },

  -- ── Problems tool window ───────────────────────────────────────────
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = { focus = true },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Problems (whole solution)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Problems (this file)" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
      { "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "TODOs" },
      { "<leader>lt", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP refs/defs panel" },
    },
  },
  { "folke/todo-comments.nvim", event = "BufReadPost", opts = {} },

  -- ── Structure tool window (Rider Alt+7) ────────────────────────────
  {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle", "AerialNavToggle" },
    keys = {
      { "<leader>o", "<cmd>AerialToggle right<cr>", desc = "Structure (Alt+7)" },
      { "<A-7>", "<cmd>AerialToggle right<cr>", desc = "Structure" },
    },
    opts = { backends = { "lsp", "treesitter" }, layout = { min_width = 32 }, show_guides = true, filter_kind = false },
  },

  -- ── Git ────────────────────────────────────────────────────────────
  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 600 },
      on_attach = function(buf)
        local gs, map = require("gitsigns"), function(l, f, d) vim.keymap.set("n", l, f, { buffer = buf, desc = d }) end
        map("]h", function() gs.nav_hunk("next") end, "Next change")
        map("[h", function() gs.nav_hunk("prev") end, "Previous change")
        map("<leader>gp", gs.preview_hunk_inline, "Preview change")
        map("<leader>gr", gs.reset_hunk, "Rollback change")
        map("<leader>gs", gs.stage_hunk, "Stage change")
        map("<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
      end,
    },
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diff working tree" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
    },
  },

  -- ── Movement & text objects ────────────────────────────────────────
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = { modes = { search = { enabled = false } } },
    keys = {
      { "s", function() require("flash").jump() end, mode = { "n", "x", "o" }, desc = "Jump anywhere" },
      { "S", function() require("flash").treesitter() end, mode = { "n", "x", "o" }, desc = "Select code block" },
    },
  },
  { "nvim-mini/mini.ai", event = "VeryLazy", opts = { n_lines = 500 } },
  -- gsa / gsd / gsr = add / delete / replace surrounding quotes, brackets, tags ("s" alone is flash)
  { "nvim-mini/mini.surround", event = "VeryLazy",
    opts = { mappings = { add = "gsa", delete = "gsd", find = "gsf", find_left = "gsF", highlight = "gsh",
                          replace = "gsr", update_n_lines = "gsn" } } },
  { "nvim-mini/mini.pairs", event = "InsertEnter", opts = { modes = { insert = true, command = false } } },
  -- commenting is built in: gcc (line) / gc (selection) — Rider's Ctrl+/

  -- ── Sessions (reopen a solution where you left it) ─────────────────
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore session (this folder)" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
    },
  },

  -- ── Search & replace across the solution ───────────────────────────
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = { { "<leader>sr", function() require("grug-far").open() end, mode = { "n", "x" }, desc = "Replace in files (Ctrl+Shift+R)" } },
    opts = { headerMaxWidth = 80 },
  },
}
