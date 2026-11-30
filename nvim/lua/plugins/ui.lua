-- KWK Neovim: the look — Catppuccin Mocha, KWK dashboard, statusline, tabs, breadcrumbs, notifications
local KWK_HEADER = [[
██╗  ██╗██╗    ██╗██╗  ██╗
██║ ██╔╝██║    ██║██║ ██╔╝
█████╔╝ ██║ █╗ ██║█████╔╝
██╔═██╗ ██║███╗██║██╔═██╗
██║  ██╗╚███╔███╔╝██║  ██╗
╚═╝  ╚═╝ ╚══╝╚══╝ ╚═╝  ╚═╝
   k o d e   w i t h   k e v i n
        .NET  ·  Neovim  ·  Catppuccin]]

-- one Catppuccin colour per header line: blue → sapphire → teal → lavender → mauve → pink
local GRADIENT = { "#89b4fa", "#74c7ec", "#89dceb", "#94e2d5", "#b4befe", "#cba6f7", "#cba6f7", "#f5c2e7" }
local function kwk_header()
  local items = {}
  local lines = vim.split(KWK_HEADER, "\n")
  for i, line in ipairs(lines) do
    items[#items + 1] = { text = { { line, hl = "KwkGrad" .. math.min(i, #GRADIENT) } }, align = "center" }
  end
  items[#items].padding = 1
  return items
end

return {
  -- ── Colorscheme ────────────────────────────────────────────────────
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      background = { dark = "mocha", light = "latte" },
      transparent_background = false,   -- solid like Rider; easier to read
      term_colors = true,
      dim_inactive = { enabled = true, percentage = 0.12 },
      styles = { comments = { "italic" }, keywords = { "italic" }, conditionals = { "italic" } },
      custom_highlights = function(c)
        return {
          -- Rider-ish: subtle current line, bold blue cursor line number
          CursorLineNr = { fg = c.blue, style = { "bold" } },
          LspInlayHint = { fg = c.overlay1, bg = c.mantle, style = { "italic" } },
          LspCodeLens = { fg = c.overlay1, style = { "italic" } },
          WinSeparator = { fg = c.surface1 },
          FloatBorder = { fg = c.blue },
          FloatTitle = { fg = c.base, bg = c.blue, style = { "bold" } },
          SnacksDashboardHeader = { fg = c.blue },
          SnacksDashboardFooter = { fg = c.mauve, style = { "italic" } },
          ["@lsp.type.excludedCode"] = { fg = c.overlay0 },
          -- KWK touches
          KwkGrad1 = { fg = GRADIENT[1], style = { "bold" } }, KwkGrad2 = { fg = GRADIENT[2], style = { "bold" } },
          KwkGrad3 = { fg = GRADIENT[3], style = { "bold" } }, KwkGrad4 = { fg = GRADIENT[4], style = { "bold" } },
          KwkGrad5 = { fg = GRADIENT[5], style = { "bold" } }, KwkGrad6 = { fg = GRADIENT[6], style = { "bold" } },
          KwkGrad7 = { fg = c.subtext0, style = { "italic" } }, KwkGrad8 = { fg = c.overlay1 },
          SnacksIndentScope = { fg = c.lavender },
          SnacksPickerTitle = { fg = c.base, bg = c.mauve, style = { "bold" } },
          SnacksPickerPreviewTitle = { fg = c.base, bg = c.green, style = { "bold" } },
          SnacksPickerInputBorder = { fg = c.mauve },
          ClaudeCodeInlineDiffAdd = { bg = "#2b3b34" }, ClaudeCodeInlineDiffDelete = { bg = "#3c2a33" },
        }
      end,
      integrations = {
        blink_cmp = { style = "bordered" },
        snacks = { enabled = true, indent_scope_color = "lavender" },
        noice = true, notify = true, which_key = true, gitsigns = true, diffview = true,
        dropbar = { enabled = true, color_mode = true },
        aerial = true, mason = true, flash = true, lsp_trouble = true,
        dap = true, dap_ui = true, treesitter = true, treesitter_context = true,
        mini = { enabled = true }, todo_comments = true, render_markdown = true,
        native_lsp = {
          enabled = true,
          underlines = { errors = { "undercurl" }, warnings = { "undercurl" }, hints = { "underdotted" }, information = { "underdotted" } },
          inlay_hints = { background = true },
        },
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  -- ── Snacks: dashboard, pickers, explorer, notifier, indent guides, terminal, lazygit, zen ──
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 900,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      input = { enabled = true },
      notifier = { enabled = true, style = "fancy", timeout = 3000 },
      indent = { enabled = true, animate = { enabled = true } },
      scope = { enabled = true },
      scroll = { enabled = true },
      words = { enabled = true },               -- highlight other uses of the symbol under cursor
      statuscolumn = { enabled = true },
      image = { enabled = true },               -- kitty graphics in markdown/explorer previews
      explorer = { enabled = true, replace_netrw = true },
      picker = {
        enabled = true,
        layout = { preset = "telescope" },
        sources = {
          explorer = {
            hidden = true,
            win = { list = { keys = {
              ["A"] = "explorer_add_dotnet",
              ["t"] = "kwk_vsplit",      -- open file in a new window side by side
              ["h"] = "kwk_split",       -- open file in a new window below (on a folder: collapse it, as before)
            } } },
            actions = {
              kwk_vsplit = function(picker, item)
                if item and item.dir then return picker:action("confirm") end
                picker:action("edit_vsplit")
              end,
              kwk_split = function(picker, item)
                if item and item.dir then return picker:action("explorer_close") end
                picker:action("edit_split")
              end,
              -- "A" in the explorer: new C# class / interface / record etc. (easy-dotnet templates)
              explorer_add_dotnet = function(picker)
                require("easy-dotnet").create_item(picker:dir())
              end,
            },
          },
        },
      },
      lazygit = { enabled = true, configure = true },
      terminal = { enabled = true, win = { style = "float", border = "rounded" } },
      zen = { enabled = true },
      dashboard = {
        enabled = true,
        width = 64,
        preset = {
          header = KWK_HEADER,
          keys = {
            { icon = "\u{f002} ", key = "f", desc = "Find file", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = "\u{f0c5} ", key = "s", desc = "Open solution (.sln/.slnx)", action = ":lua Snacks.picker.files({ ft = { 'sln', 'slnx' }, cmd = 'fd', args = { '-e', 'sln', '-e', 'slnx' } })" },
            { icon = "\u{f067} ", key = "n", desc = "New .NET project", action = ":Dotnet new" },
            { icon = "\u{f1da} ", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = "\u{f021} ", key = "l", desc = "Restore last session", section = "session" },
            { icon = "\u{f1d3} ", key = "g", desc = "Lazygit", action = ":lua Snacks.lazygit()" },
            { icon = "\u{f013} ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = "\u{f11c} ", key = "?", desc = "KWK keys cheat sheet", action = ":KwkKeys" },
            { icon = "\u{f0e7} ", key = "L", desc = "Lazy (plugins)", action = ":Lazy" },
            { icon = "\u{f426} ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          kwk_header(),
          { section = "keys", gap = 1, padding = 1 },
          { icon = "\u{f07c} ", title = "Recent projects", section = "projects", indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
    },
    keys = {
      -- "Search everywhere" (Rider: Shift Shift)
      { "<leader><leader>", function() Snacks.picker.smart() end, desc = "Search everywhere" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find file (Ctrl+Shift+N)" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files (Ctrl+E)" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Open tabs" },
      { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Neovim config" },
      { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
      { "<leader>/", function() Snacks.picker.grep() end, desc = "Find in files (Ctrl+Shift+F)" },
      { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Find word in files", mode = { "n", "x" } },
      { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "File structure symbols" },
      { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Go to symbol (Ctrl+Alt+Shift+N)" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>sh", function() Snacks.picker.help() end, desc = "Help pages" },
      { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo history" },
      { "<leader>sn", function() Snacks.notifier.show_history() end, desc = "Notification history" },
      { "<leader>e", function() Snacks.explorer() end, desc = "Explorer (Alt+1)" },
      { "<A-1>", function() Snacks.explorer() end, desc = "Explorer" },
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gl", function() Snacks.lazygit.log_file() end, desc = "Git log (this file)" },
      { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Open in browser", mode = { "n", "x" } },
      { "<C-/>", function() Snacks.terminal() end, desc = "Terminal", mode = { "n", "t" } },
      { "<C-_>", function() Snacks.terminal() end, desc = "which_key_ignore", mode = { "n", "t" } },
      { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Close tab" },
      { "<leader>bo", function() Snacks.bufdelete.other() end, desc = "Close other tabs" },
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference" },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Previous reference" },
      -- LSP navigation through the picker (previews!)
      { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Go to definition" },
      { "<F12>", function() Snacks.picker.lsp_definitions() end, desc = "Go to definition" },
      { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Go to declaration" },
      { "gr", function() Snacks.picker.lsp_references() end, nowait = true, desc = "Find usages (Alt+F7)" },
      { "<S-F12>", function() Snacks.picker.lsp_references() end, desc = "Find usages" },
      { "gI", function() Snacks.picker.lsp_implementations() end, desc = "Go to implementation" },
      { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Go to type definition" },
    },
  },

  -- ── Statusline ─────────────────────────────────────────────────────
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-mini/mini.icons" },
    opts = function()
      local function dotnet(component)
        return function()
          local ok, d = pcall(require, "easy-dotnet")
          if not ok or not d.lualine or not d.lualine[component] then return "" end
          local f = d.lualine[component]
          return type(f) == "function" and f() or ""
        end
      end
      local function lsp_names()
        local names = {}
        for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do names[#names + 1] = c.name end
        return #names > 0 and ("\u{f085} " .. table.concat(names, " ")) or ""
      end
      return {
        options = {
          theme = "catppuccin-nvim",   -- follows the active flavour
          globalstatus = true,
          component_separators = "",
          section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { { "mode", separator = { left = "\u{e0b6}" }, right_padding = 2,
                          fmt = function(m) return "\u{e77f} " .. m end } },   -- .NET mark
          lualine_b = { "branch", "diff" },
          lualine_c = {
            { "diagnostics" },
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            { "filename", path = 1, symbols = { modified = " \u{f111}", readonly = " \u{f023}" } },
          },
          lualine_x = {
            { dotnet("jobs") },
            (function()   -- ▶ Project: left-click runs, right-click debugs; green while running, orange while debugging
              local ok, d = pcall(require, "easy-dotnet")
              if not ok then return {} end
              return { d.lualine.run_status, color = d.lualine.run_status_color, on_click = d.lualine.run_status_click }
            end)(),
            { dotnet("active_project"), color = { fg = "#cba6f7" } },
            { lsp_names, color = { fg = "#a6adc8" } },
            { function() return require("noice").api.status.mode.get() end,
              cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
              color = { fg = "#fab387" } },
          },
          lualine_y = { "encoding", "progress" },
          lualine_z = { { "location", separator = { right = "\u{e0b4}" }, left_padding = 2 } },
        },
        extensions = { "lazy", "mason", "trouble", "nvim-dap-ui", "quickfix", "aerial" },
      }
    end,
  },

  -- ── Tabs (buffers) like Rider's editor tabs ────────────────────────
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-mini/mini.icons" },
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin tab" },
      { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Close tabs to the left" },
      { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Close tabs to the right" },
      { "<A-,>", "<cmd>BufferLineMovePrev<cr>", desc = "Move tab left" },
      { "<A-.>", "<cmd>BufferLineMoveNext<cr>", desc = "Move tab right" },
    },
    config = function()
      require("bufferline").setup({
        highlights = require("catppuccin.special.bufferline").get_theme(),
        options = {
          separator_style = "slant",
          always_show_bufferline = true,
          diagnostics = "nvim_lsp",
          close_command = function(n) Snacks.bufdelete(n) end,
          offsets = {
            { filetype = "snacks_layout_box", text = "Explorer", highlight = "Directory", separator = true },
            { filetype = "aerial", text = "Structure", highlight = "Directory", separator = true },
          },
        },
      })
    end,
  },

  -- ── Breadcrumbs (Rider's navigation bar) ───────────────────────────
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    keys = { { "<leader>;", function() require("dropbar.api").pick() end, desc = "Breadcrumb picker" } },
  },

  -- ── Command line, messages, LSP progress in floating popups ────────
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        progress = { enabled = true },
        signature = { enabled = false },   -- blink.cmp shows signatures
      },
      presets = {
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
      routes = { { filter = { event = "msg_show", kind = "", find = "written" }, opts = { skip = true } } },
    },
  },

  -- ── Key hints ──────────────────────────────────────────────────────
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      win = { border = "rounded" },
      spec = {
        { "<leader>b", group = "tabs" },
        { "<leader>a", group = "Claude Code", icon = { icon = "\u{f069}", color = "orange" } },
        { "<leader>l", group = "code / LSP" },
        { "<leader>d", group = "debug" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>n", group = ".NET", icon = { icon = "\u{e77f}", color = "purple" } },
        { "<leader>q", group = "quit/session" },
        { "<leader>r", group = "http (REST)" },
        { "<leader>s", group = "search" },
        { "<leader>t", group = "tests" },
        { "<leader>u", group = "toggles" },
        { "<leader>x", group = "problems" },
      },
    },
  },

  { "nvim-mini/mini.icons", lazy = true, opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end },
}
